import 'package:admin_moderation/gen/l10n/admin_moderation_localizations.dart';
import 'package:admin_moderation/src/common/domain/entities/report_severity.dart';
import 'package:admin_moderation/src/common/domain/entities/report_target_type.dart';
import 'package:admin_moderation/src/common/presentation/extensions/admin_moderation_context_x.dart';
import 'package:admin_moderation/src/features/case/domain/entities/action_options.dart';
import 'package:admin_moderation/src/features/case/domain/entities/action_request.dart';
import 'package:admin_moderation/src/features/case/domain/entities/action_rules.dart';
import 'package:admin_moderation/src/features/case/domain/entities/automated_decision.dart';
import 'package:admin_moderation/src/features/case/domain/entities/case_detail.dart';
import 'package:admin_moderation/src/features/case/domain/entities/case_enums.dart';
import 'package:admin_moderation/src/features/case/domain/entities/case_person.dart';
import 'package:admin_moderation/src/features/case/domain/entities/case_target.dart';
import 'package:admin_moderation/src/features/case/domain/entities/event_review.dart';
import 'package:admin_moderation/src/features/case/domain/entities/moderation_rule.dart';
import 'package:admin_moderation/src/features/case/domain/usecases/apply_action_use_case.dart';
import 'package:admin_moderation/src/features/case/domain/usecases/apply_user_action_use_case.dart';
import 'package:admin_moderation/src/features/case/presentation/blocs/case_action/case_action_bloc.dart';
import 'package:admin_moderation/src/features/case/presentation/extensions/action_labels_x.dart';
import 'package:admin_moderation/src/features/case/presentation/extensions/case_failure_text_x.dart';
import 'package:admin_moderation/src/features/case/presentation/extensions/case_labels_x.dart';
import 'package:core/core.dart';
import 'package:design_system/design_system.dart';
import 'package:design_system/ui_desktop.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared/ui_desktop.dart';

/// The dialog in which a moderator applies a moderation action (BRQ-13 S2
/// steps 1-2): the types valid for the target, the rule P1 to P19 or R1 to
/// R17, the reason, the restriction kind and the duration where the type
/// needs them. It stays open on a failure and writes the server's error on
/// its field; it closes when the action is applied or when the event
/// changed meanwhile. Needs the [CaseActionBloc] of the case screen.
abstract final class CaseActionDialog {
  /// Opens the dialog for [detail]. [interim] offers only the measures of
  /// an S1 interim measure and sends `is_interim`; [restores] turns it
  /// into the restore of that earlier action. [review] is the review of the
  /// event of an `event_review` case: an action on the event then expects
  /// the state it shows, and a [decision] (approve, decline or keep
  /// published) is the only action the dialog offers and carries the review
  /// round. [lifts] is an automated decision of the user: the dialog then
  /// offers only "Lift automated decision" for it, with a rule and a reason.
  /// Without a [detail] the action is on the user [userId] and has no case
  /// yet: confirming it registers one with [caseDescription] first.
  /// Completes with true when an action was applied.
  static Future<bool> show(
    BuildContext context, {
    CaseDetail? detail,
    String? userId,
    String? caseDescription,
    bool interim = false,
    CaseAction? restores,
    EventReview? review,
    EventReviewDecision? decision,
    AutomatedDecision? lifts,
  }) async {
    final bloc = context.read<CaseActionBloc>()
      ..add(const CaseActionResetEvent());
    final applied = await KezinDialog.show<bool>(
      context,
      builder: (_) => BlocProvider.value(
        value: bloc,
        child: CaseActionDialogContent(
          detail: detail,
          userId: userId,
          caseDescription: caseDescription,
          interim: interim,
          restores: restores,
          review: review,
          decision: decision,
          lifts: lifts,
        ),
      ),
    );
    return applied ?? false;
  }
}

class CaseActionDialogContent extends StatefulWidget {
  const CaseActionDialogContent({
    this.detail,
    this.userId,
    this.caseDescription,
    this.interim = false,
    this.restores,
    this.review,
    this.decision,
    this.lifts,
    super.key,
  }) : assert(
         detail != null || (userId != null && caseDescription != null),
         'An action needs its case, or the user it is for',
       );

  final CaseDetail? detail;
  final String? userId;
  final String? caseDescription;
  final bool interim;
  final CaseAction? restores;
  final EventReview? review;
  final EventReviewDecision? decision;
  final AutomatedDecision? lifts;

  @override
  State<CaseActionDialogContent> createState() =>
      _CaseActionDialogContentState();
}

class _CaseActionDialogContentState extends State<CaseActionDialogContent> {
  final _reason = TextEditingController();
  final _days = TextEditingController();
  final _evidence = TextEditingController();
  final _authority = TextEditingController();
  final _followDays = TextEditingController();

  late final List<ActionChoice> _choices;
  ActionChoice? _choice;
  String? _rule;
  CaseRestrictionKind? _restriction;
  bool _followUp = false;
  bool _suspectedMinor = false;
  Set<ActionFieldError> _errors = {};
  bool _followDaysInvalid = false;
  bool _ruleRejected = false;
  bool _daysRejected = false;
  String? _failureMessage;

  /// What the action is for: the case's target, or the user of an action
  /// that has no case yet.
  CaseTarget get _target {
    final detail = widget.detail;
    if (detail != null) return detail.target;
    final userId = widget.userId ?? '';
    return CaseTarget(
      type: ReportTargetType.user,
      id: userId,
      owner: CasePerson(userId: userId, displayName: '', isDeleted: false),
    );
  }

  @override
  void initState() {
    super.initState();
    final restores = widget.restores;
    final decision = widget.decision;
    final lifts = widget.lifts;
    if (lifts != null) {
      _choices = [
        ActionChoice(
          type: CaseActionType.liftAutomatedDecision,
          targetType: ReportTargetType.user,
          targetId: lifts.userId,
        ),
      ];
    } else if (decision != null) {
      _choices = [
        ActionChoice(
          type: decision.actionType,
          targetType: ReportTargetType.event,
          targetId: _target.id ?? widget.review?.eventId ?? '',
        ),
      ];
    } else if (restores != null) {
      _choices = [
        ActionChoice(
          type: CaseActionType.restore,
          targetType: restores.targetType ?? ReportTargetType.user,
          targetId: restores.targetId ?? '',
        ),
      ];
    } else {
      _choices = ActionOptions.forTarget(
        _target,
        interim: widget.interim,
      );
    }
    if (_choices.length == 1) _choice = _choices.first;
  }

  @override
  void dispose() {
    _reason.dispose();
    _days.dispose();
    _evidence.dispose();
    _authority.dispose();
    _followDays.dispose();
    super.dispose();
  }

  CaseActionType? get _type => _choice?.type;

  bool get _offersFollowUp =>
      _type == CaseActionType.removeContent &&
      _rule == ActionRules.p19 &&
      _target.type == ReportTargetType.event &&
      _target.owner != null;

  ActionRequest? _request() {
    final choice = _choice;
    if (choice == null) return null;
    final detail = widget.detail;
    return ActionRequest(
      caseId: detail?.caseId,
      type: choice.type,
      targetType: choice.targetType,
      targetId: choice.targetId,
      ruleCode: _rule,
      reason: _reason.text,
      severity: detail?.severity,
      restrictionKind: _restriction,
      durationDays: int.tryParse(_days.text.trim()),
      isInterim: widget.interim,
      revertsActionId: widget.restores?.id,
      automatedDecisionId: widget.lifts?.id,
      liftReason: widget.lifts == null
          ? null
          : ActionLiftReason.moderatorLifted,
      evidenceRef: _evidence.text,
      authorityOrderRef: choice.type == CaseActionType.removeContent
          ? _authority.text
          : null,
      expectedTargetState: choice.targetType == ReportTargetType.event
          ? widget.review?.state.value ?? _target.snapshot?.details.eventState
          : null,
      reviewRound: widget.decision == null ? null : widget.review?.reviewRound,
      isSuspectedMinor:
          choice.type == CaseActionType.suspend && _suspectedMinor,
    );
  }

  ActionRequest? _followUpRequest(ActionRequest first) {
    final owner = _target.owner;
    if (!_followUp || !_offersFollowUp || owner == null) return null;
    return ActionRequest(
      caseId: first.caseId,
      type: CaseActionType.suspend,
      targetType: ReportTargetType.user,
      targetId: owner.userId,
      ruleCode: first.ruleCode,
      reason: first.reason,
      severity: first.severity,
      durationDays: int.tryParse(_followDays.text.trim()),
    );
  }

  /// A permanent ban on a case waits for a severity set at triage (BRQ-13
  /// A5); the default of the category does not count.
  bool get _needsTriage {
    final detail = widget.detail;
    return _type == CaseActionType.ban &&
        detail != null &&
        !detail.isSeverityTriaged;
  }

  void _submit() {
    final request = _request();
    if (request == null || _needsTriage) return;
    final followUp = _followUpRequest(request);
    final errors = ActionRules.validate(request);
    final followErrors = followUp == null
        ? const <ActionFieldError>{}
        : ActionRules.validate(
            followUp,
            durationOverride: ActionRules.p19SuspendDuration,
          );
    if (errors.isNotEmpty || followErrors.isNotEmpty) {
      setState(() {
        _errors = errors;
        _followDaysInvalid = followErrors.isNotEmpty;
        _failureMessage = null;
      });
      return;
    }
    setState(() {
      _errors = {};
      _followDaysInvalid = false;
      _ruleRejected = false;
      _daysRejected = false;
      _failureMessage = null;
    });
    final userId = widget.userId ?? '';
    final caseDescription = widget.caseDescription ?? '';
    context.read<CaseActionBloc>().add(
      widget.detail == null
          ? CaseActionUserSubmittedEvent(
              ApplyUserActionParams(
                userId: userId,
                request: request,
                caseDescription: caseDescription,
              ),
            )
          : CaseActionSubmittedEvent(
              ApplyActionParams(request: request, followUp: followUp),
            ),
    );
  }

  String _decisionTitle(AdminModerationLocalizations l10n) =>
      switch (widget.decision) {
        EventReviewDecision.decline => l10n.caseEventReviewDeclineTitle,
        EventReviewDecision.keepPublished => l10n.caseEventReviewKeepTitle,
        _ => l10n.caseEventReviewApproveTitle,
      };

  String _decisionDescription(AdminModerationLocalizations l10n) =>
      switch (widget.decision) {
        EventReviewDecision.decline => l10n.caseEventReviewDeclineDescription,
        EventReviewDecision.keepPublished =>
          l10n.caseEventReviewKeepDescription,
        _ => l10n.caseEventReviewApproveDescription,
      };

  String _decisionSubmit(AdminModerationLocalizations l10n) =>
      switch (widget.decision) {
        EventReviewDecision.decline => l10n.caseEventReviewDeclineSubmit,
        EventReviewDecision.keepPublished => l10n.caseEventReviewKeepSubmit,
        _ => l10n.caseEventReviewApproveSubmit,
      };

  void _onResult(BuildContext context, CaseActionState state) {
    final failure = state.failure;
    if (failure == null) {
      if (state.status is SuccessStateStatus) {
        Navigator.of(context, rootNavigator: true).pop(true);
      }
      return;
    }
    if (failure.isActionStateConflict) {
      // The case reloads behind the dialog; the moderator reads it again.
      Navigator.of(context, rootNavigator: true).pop(false);
      return;
    }
    final l10n = context.l10n;
    setState(() {
      switch (failure.caseErrorCode) {
        case 'ADMIN_REPORT_RULE_REQUIRED':
          _ruleRejected = true;
        case 'ADMIN_REPORT_DURATION_INVALID':
          _daysRejected = true;
        case 'ADMIN_REPORT_ACTION_ALREADY_REVERTED' when widget.lifts != null:
          _failureMessage = l10n.caseAutomatedErrorAlreadyLifted;
        case 'REPORT_AUTOMATED_DECISION_NOT_FOUND':
          _failureMessage = l10n.caseAutomatedErrorNotFound;
        default:
          _failureMessage = failure.actionMessage(l10n);
      }
    });
  }

  bool get _isDirty =>
      (_choices.length > 1 && _choice != null) ||
      _rule != null ||
      _restriction != null ||
      _followUp ||
      _suspectedMinor ||
      _reason.text.trim().isNotEmpty ||
      _days.text.trim().isNotEmpty ||
      _evidence.text.trim().isNotEmpty ||
      _authority.text.trim().isNotEmpty ||
      _followDays.text.trim().isNotEmpty;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final restores = widget.restores;
    final type = _type;
    final needsRule = type == null || ActionRules.needsRuleAndReason(type);
    final range = type == null
        ? null
        : ActionRules.durationOf(type, suspectedMinor: _suspectedMinor);
    return BlocConsumer<CaseActionBloc, CaseActionState>(
      listenWhen: (previous, current) => previous.status != current.status,
      listener: _onResult,
      builder: (context, state) {
        final busy = state.status.isLoading;
        final ruleError =
            _errors.contains(ActionFieldError.ruleMissing) || _ruleRejected
            ? l10n.caseActionErrorRule
            : null;
        final reasonError = _errors.contains(ActionFieldError.reasonMissing)
            ? l10n.caseActionErrorReason
            : null;
        return AdminUnsavedGuard(
          isDirty: () => _isDirty,
          child: KezinDialog<bool>(
            onClose: () => AdminUnsavedGuard.leave(context),
            title: widget.lifts != null
                ? l10n.caseAutomatedLiftTitle
                : widget.decision != null
                ? _decisionTitle(l10n)
                : restores != null
                ? l10n.caseActionRestoreDialogTitle
                : widget.interim
                ? l10n.caseActionInterimDialogTitle
                : l10n.caseActionDialogTitle,
            description: widget.lifts != null
                ? l10n.caseAutomatedLiftDescription
                : widget.decision != null
                ? _decisionDescription(l10n)
                : restores != null
                ? l10n.caseActionRestoreDialogDescription(
                    restores.type.label(l10n),
                  )
                : widget.interim
                ? l10n.caseActionInterimDialogDescription
                : l10n.caseActionDialogDescription,
            primaryAction: KezinOverlayAction<bool>(
              label: widget.lifts != null
                  ? l10n.caseAutomatedLiftSubmit
                  : widget.decision != null
                  ? _decisionSubmit(l10n)
                  : restores != null
                  ? l10n.caseActionRestoreSubmit
                  : l10n.caseActionSubmit,
              closes: false,
              enabled: _choice != null && !busy && !_needsTriage,
              loading: busy,
              onPressed: _submit,
            ),
            secondaryAction: KezinOverlayAction<bool>(
              label: l10n.caseActionCancel,
              enabled: !busy,
              closes: false,
              onPressed: () => AdminUnsavedGuard.leave(context),
            ),
            child: KezinModerationActionForm<CaseActionType>(
              typeLabel: l10n.caseActionTypeLabel,
              typePlaceholder: l10n.caseActionTypePlaceholder,
              typeOptions: [
                for (final choice in _choices)
                  KezinSelectOption(
                    value: choice.type,
                    label: choice.type.choiceLabel(l10n),
                  ),
              ],
              type: type,
              onTypeChanged: restores != null || _choices.length == 1
                  ? null
                  : (value) => setState(() {
                      _choice = _choices
                          .where((choice) => choice.type == value)
                          .firstOrNull;
                      _errors = {};
                      _followUp = false;
                      _suspectedMinor = false;
                      _followDaysInvalid = false;
                      _daysRejected = false;
                      _failureMessage = null;
                    }),
              ruleLabel: needsRule
                  ? l10n.caseActionRuleLabel
                  : l10n.caseActionRuleLabelOptional,
              rulePlaceholder: l10n.caseActionRulePlaceholder,
              ruleOptions: [
                for (final rule in ModerationRule.all)
                  KezinSelectOption(
                    value: rule.code,
                    label: rule.optionLabel(l10n),
                  ),
              ],
              rule: _rule,
              onRuleChanged: (value) => setState(() {
                _rule = value;
                _errors = {..._errors}..remove(ActionFieldError.ruleMissing);
                _ruleRejected = false;
                if (!_offersFollowUp) _followUp = false;
              }),
              ruleRequired: needsRule,
              ruleHelperText: l10n.caseActionRuleHelper,
              ruleError: ruleError,
              reasonLabel: needsRule
                  ? l10n.caseActionReasonLabel
                  : l10n.caseActionReasonLabelOptional,
              reasonController: _reason,
              reasonRequired: needsRule,
              reasonHelperText: l10n.caseActionReasonHelper,
              reasonError: reasonError,
              reasonMaxLength: ActionRules.reasonMaxLength,
              restrictionLabel: l10n.caseActionRestrictionLabel,
              restrictionOptions: type == CaseActionType.restrict
                  ? [
                      for (final kind in CaseRestrictionKind.values)
                        KezinSelectOption(
                          value: kind.name,
                          label: kind.label(l10n),
                        ),
                    ]
                  : const [],
              restriction: _restriction?.name,
              onRestrictionChanged: (value) => setState(() {
                _restriction = CaseRestrictionKind.values
                    .where((kind) => kind.name == value)
                    .firstOrNull;
                _errors = {..._errors}
                  ..remove(ActionFieldError.restrictionKindMissing);
              }),
              restrictionError:
                  _errors.contains(ActionFieldError.restrictionKindMissing)
                  ? l10n.caseActionErrorRestriction
                  : null,
              duration: range == null
                  ? null
                  : KezinActionTextInput(
                      label: l10n.caseActionDurationLabel,
                      required: true,
                      controller: _days,
                      helperText: l10n.caseActionDurationHelper(
                        range.min,
                        range.max,
                      ),
                      errorText:
                          _errors.contains(ActionFieldError.durationInvalid) ||
                              _daysRejected
                          ? l10n.caseActionErrorDuration(range.min, range.max)
                          : null,
                      digitsOnly: true,
                    ),
              evidence:
                  type == null ||
                      type == CaseActionType.restore ||
                      widget.lifts != null ||
                      widget.decision != null
                  ? null
                  : KezinActionTextInput(
                      label: l10n.caseActionEvidenceLabel,
                      controller: _evidence,
                      helperText: l10n.caseActionEvidenceHelper,
                      maxLength: ActionRules.evidenceMaxLength,
                    ),
              authorityOrder: type == CaseActionType.removeContent
                  ? KezinActionTextInput(
                      label: l10n.caseActionAuthorityLabel,
                      controller: _authority,
                      helperText: l10n.caseActionAuthorityHelper,
                      maxLength: ActionRules.evidenceMaxLength,
                    )
                  : null,
              followUp: _offersFollowUp
                  ? KezinActionFollowUp(
                      label: l10n.caseActionFollowUpLabel,
                      value: _followUp,
                      onChanged: (value) => setState(() => _followUp = value),
                      duration: KezinActionTextInput(
                        label: l10n.caseActionFollowUpDurationLabel,
                        required: true,
                        controller: _followDays,
                        helperText: l10n.caseActionDurationHelper(
                          ActionRules.p19SuspendDuration.min,
                          ActionRules.p19SuspendDuration.max,
                        ),
                        errorText: _followDaysInvalid
                            ? l10n.caseActionErrorDuration(
                                ActionRules.p19SuspendDuration.min,
                                ActionRules.p19SuspendDuration.max,
                              )
                            : null,
                        digitsOnly: true,
                      ),
                    )
                  : null,
              flag: type == CaseActionType.suspend && !widget.interim
                  ? KezinActionFlag(
                      label: l10n.caseActionSuspectedMinorLabel,
                      helperText: l10n.caseActionSuspectedMinorHelper,
                      value: _suspectedMinor,
                      onChanged: (value) => setState(() {
                        _suspectedMinor = value;
                        _errors = {..._errors}
                          ..remove(ActionFieldError.durationInvalid);
                        _daysRejected = false;
                      }),
                    )
                  : null,
              noticeTitle: switch (type) {
                CaseActionType.ban when _needsTriage =>
                  l10n.caseActionNoticeTriageTitle,
                CaseActionType.ban => l10n.caseActionNoticeBanTitle,
                CaseActionType.suspend => l10n.caseActionNoticeSuspendTitle,
                _ => null,
              },
              notice: switch (type) {
                CaseActionType.ban when _needsTriage =>
                  l10n.caseActionNoticeTriage,
                CaseActionType.ban =>
                  widget.detail?.severity == ReportSeverity.s1
                      ? l10n.caseActionNoticeBanImmediate
                      : l10n.caseActionNoticeBanCooling,
                CaseActionType.suspend => l10n.caseActionNoticeSuspend,
                _ => null,
              },
              errorTitle: _failureMessage == null
                  ? null
                  : l10n.caseActionErrorTitle,
              errorMessage: _failureMessage,
              busy: busy,
            ),
          ),
        );
      },
    );
  }
}
