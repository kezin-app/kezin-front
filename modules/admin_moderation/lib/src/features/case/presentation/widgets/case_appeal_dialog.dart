import 'package:admin_moderation/src/common/presentation/extensions/admin_moderation_context_x.dart';
import 'package:admin_moderation/src/features/case/domain/entities/appeal_rules.dart';
import 'package:admin_moderation/src/features/case/domain/entities/appeal_subject.dart';
import 'package:admin_moderation/src/features/case/domain/entities/case_detail.dart';
import 'package:admin_moderation/src/features/case/domain/entities/moderation_rule.dart';
import 'package:admin_moderation/src/features/case/domain/entities/reply_rules.dart';
import 'package:admin_moderation/src/features/case/domain/entities/reply_template.dart';
import 'package:admin_moderation/src/features/case/domain/usecases/decide_appeal_use_case.dart';
import 'package:admin_moderation/src/features/case/presentation/blocs/appeal_decision/appeal_decision_bloc.dart';
import 'package:admin_moderation/src/features/case/presentation/blocs/appeal_templates/appeal_templates_bloc.dart';
import 'package:admin_moderation/src/features/case/presentation/extensions/action_labels_x.dart';
import 'package:admin_moderation/src/features/case/presentation/extensions/appeal_labels_x.dart';
import 'package:admin_moderation/src/features/case/presentation/extensions/case_failure_text_x.dart';
import 'package:admin_moderation/src/features/case/presentation/extensions/case_formatter.dart';
import 'package:core/core.dart';
import 'package:design_system/design_system.dart';
import 'package:design_system/ui_desktop.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared/ui_desktop.dart';

/// The dialog in which a moderator decides an appeal or an objection to an
/// automated decision (BRQ-13 A4, A10; BRQ-11 S4, AC9): "Upheld" or
/// "Rejected", the rule and reason the revert cites, an `appeal_reply`
/// template and the reply text to edit. It stays open on a failure and shows
/// it, among them the 24-hour pause of an appeal of the moderator's own S1
/// decision with the time from the server; it closes when the appeal is
/// decided or no longer decidable. Needs the [AppealDecisionBloc] and the
/// [AppealTemplatesBloc] of an `AppealScope`.
abstract final class CaseAppealDialog {
  /// Opens the dialog for [detail]. Completes with true when the appeal was
  /// decided.
  static Future<bool> show(
    BuildContext context, {
    required CaseDetail detail,
  }) async {
    final decision = context.read<AppealDecisionBloc>()
      ..add(const AppealDecisionResetEvent());
    final templates = context.read<AppealTemplatesBloc>()
      ..add(const AppealTemplatesRequestedEvent());
    final decided = await KezinDialog.show<bool>(
      context,
      builder: (_) => MultiBlocProvider(
        providers: [
          BlocProvider.value(value: decision),
          BlocProvider.value(value: templates),
        ],
        child: CaseAppealDialogContent(detail: detail),
      ),
    );
    return decided ?? false;
  }
}

class CaseAppealDialogContent extends StatefulWidget {
  const CaseAppealDialogContent({required this.detail, super.key});

  final CaseDetail detail;

  @override
  State<CaseAppealDialogContent> createState() =>
      _CaseAppealDialogContentState();
}

class _CaseAppealDialogContentState extends State<CaseAppealDialogContent> {
  final _reason = TextEditingController();
  final _text = TextEditingController();

  AppealOutcome? _outcome;
  String? _rule;
  String? _templateId;
  bool _submitted = false;
  String? _failureMessage;
  bool _ruleRejected = false;

  @override
  void dispose() {
    _reason.dispose();
    _text.dispose();
    super.dispose();
  }

  Set<AppealFieldError> get _errors => AppealRules.validate(
    outcome: _outcome,
    ruleCode: _rule,
    reason: _reason.text,
    templateId: _templateId,
    text: _text.text,
  );

  void _chooseOutcome(AppealOutcome? outcome, List<ReplyTemplate> templates) {
    setState(() {
      _outcome = outcome;
      _failureMessage = null;
      final chosen = templates.where((t) => t.id == _templateId).firstOrNull;
      // A template written for the other outcome no longer fits; the text
      // the moderator edited stays.
      if (chosen != null && !chosen.fitsAppeal(outcome)) _templateId = null;
    });
  }

  void _chooseTemplate(String? id, List<ReplyTemplate> templates) {
    final template = templates.where((t) => t.id == id).firstOrNull;
    if (template == null) return;
    setState(() {
      _templateId = template.id;
      _outcome = template.appealOutcome ?? _outcome;
      _text.text = template.textFor(widget.detail.caseNumber);
      _failureMessage = null;
    });
  }

  void _submit() {
    final outcome = _outcome;
    if (outcome == null) return;
    setState(() {
      _submitted = true;
      _failureMessage = null;
      _ruleRejected = false;
    });
    if (_errors.isNotEmpty) return;
    context.read<AppealDecisionBloc>().add(
      AppealDecisionSubmittedEvent(
        DecideAppealParams(
          detail: widget.detail,
          outcome: outcome,
          ruleCode: _rule,
          reason: _reason.text,
          templateId: _templateId,
          text: _text.text,
        ),
      ),
    );
  }

  void _onResult(BuildContext context, AppealDecisionState state) {
    final failure = state.failure;
    if (failure == null) {
      if (state.status is SuccessStateStatus) {
        Navigator.of(context, rootNavigator: true).pop(true);
      }
      return;
    }
    if (failure.isAppealStale) {
      // The case reloads behind the dialog; the moderator reads it again.
      Navigator.of(context, rootNavigator: true).pop(false);
      return;
    }
    final l10n = context.l10n;
    final retryAt = failure.appealRetryAt;
    setState(() {
      if (failure.caseErrorCode == 'ADMIN_REPORT_RULE_REQUIRED') {
        _ruleRejected = true;
      } else {
        _failureMessage = failure.appealMessage(
          l10n,
          retryTime: retryAt == null
              ? null
              : CaseFormatter(
                  l10n: l10n,
                  now: DateTime.now(),
                ).dateTime(retryAt.toLocal()),
        );
      }
    });
  }

  bool get _isDirty =>
      _outcome != null ||
      _rule != null ||
      _templateId != null ||
      _reason.text.trim().isNotEmpty ||
      _text.text.trim().isNotEmpty;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final templatesState = context.watch<AppealTemplatesBloc>().state;
    final templates = templatesState.templates;
    final offered = [
      for (final template in templates)
        if (template.fitsAppeal(_outcome)) template,
    ];
    return BlocConsumer<AppealDecisionBloc, AppealDecisionState>(
      listenWhen: (previous, current) => previous.status != current.status,
      listener: _onResult,
      builder: (context, state) {
        final busy = state.status.isLoading;
        final availability = busy
            ? KezinFieldAvailability.disabled
            : KezinFieldAvailability.enabled;
        final errors = _submitted ? _errors : const <AppealFieldError>{};
        return AdminUnsavedGuard(
          isDirty: () => _isDirty,
          child: KezinDialog<bool>(
            onClose: () => AdminUnsavedGuard.leave(context),
            title: l10n.caseAppealDialogTitle,
            description: l10n.caseAppealDialogDescription,
            primaryAction: KezinOverlayAction<bool>(
              label: l10n.caseAppealSubmit,
              closes: false,
              enabled: _outcome != null && !busy,
              loading: busy,
              onPressed: _submit,
            ),
            secondaryAction: KezinOverlayAction<bool>(
              label: l10n.caseActionCancel,
              enabled: !busy,
              closes: false,
              onPressed: () => AdminUnsavedGuard.leave(context),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              spacing: KezinSpacing.spacing16,
              children: [
                if (_failureMessage case final message?)
                  KezinBanner(
                    tone: KezinBannerTone.error,
                    title: l10n.caseAppealErrorTitle,
                    message: message,
                  ),
                KezinRadioGroup<AppealOutcome>(
                  groupValue: _outcome,
                  semanticLabel: l10n.caseAppealOutcomeGroup,
                  onChanged: (value) {
                    if (!busy) _chooseOutcome(value, templates);
                  },
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      KezinRadio<AppealOutcome>(
                        value: AppealOutcome.upheld,
                        label: AppealOutcome.upheld.label(l10n),
                        description: l10n.caseAppealOutcomeUpheldHint,
                        availability: availability,
                      ),
                      KezinRadio<AppealOutcome>(
                        value: AppealOutcome.rejected,
                        label: AppealOutcome.rejected.label(l10n),
                        description: l10n.caseAppealOutcomeRejectedHint,
                        availability: availability,
                      ),
                    ],
                  ),
                ),
                KezinSelectField<String>(
                  label: l10n.caseActionRuleLabel,
                  placeholder: l10n.caseActionRulePlaceholder,
                  options: [
                    for (final rule in ModerationRule.all)
                      KezinSelectOption(
                        value: rule.code,
                        label: rule.optionLabel(l10n),
                      ),
                  ],
                  value: _rule,
                  required: true,
                  helperText: l10n.caseActionRuleHelper,
                  errorText:
                      errors.contains(AppealFieldError.ruleMissing) ||
                          _ruleRejected
                      ? l10n.caseActionErrorRule
                      : null,
                  onChanged: busy
                      ? null
                      : (value) => setState(() {
                          _rule = value;
                          _ruleRejected = false;
                        }),
                  availability: availability,
                ),
                KezinTextArea(
                  label: l10n.caseActionReasonLabel,
                  controller: _reason,
                  required: true,
                  helperText: l10n.caseAppealReasonHelper,
                  errorText: errors.contains(AppealFieldError.reasonMissing)
                      ? l10n.caseActionErrorReason
                      : null,
                  maxLength: AppealRules.reasonMaxLength,
                  availability: availability,
                ),
                if (templatesState.status.isLoading)
                  KezinProgress(semanticLabel: l10n.caseReplyTemplatesLoading)
                else if (templatesState.failure != null)
                  KezinBanner(
                    tone: KezinBannerTone.error,
                    title: l10n.caseReplyTemplatesError,
                    primaryActionLabel: l10n.caseReplyTemplatesRetry,
                    onPrimaryAction: () =>
                        context.read<AppealTemplatesBloc>().add(
                          const AppealTemplatesRequestedEvent(),
                        ),
                  )
                else
                  KezinSelectField<String>(
                    label: l10n.caseReplyTemplateLabel,
                    placeholder: l10n.caseReplyTemplatePlaceholder,
                    options: [
                      for (final template in offered)
                        KezinSelectOption(
                          value: template.id,
                          label: template.title,
                        ),
                    ],
                    value: offered.any((t) => t.id == _templateId)
                        ? _templateId
                        : null,
                    required: true,
                    errorText: errors.contains(AppealFieldError.templateMissing)
                        ? l10n.caseAppealErrorTemplateMissing
                        : null,
                    onChanged: busy
                        ? null
                        : (id) => _chooseTemplate(id, templates),
                    availability: availability,
                  ),
                KezinTextArea(
                  label: l10n.caseReplyTextLabel,
                  controller: _text,
                  required: true,
                  helperText: l10n.caseAppealReplyHelper,
                  errorText: errors.contains(AppealFieldError.placeholderLeft)
                      ? l10n.caseReplyErrorPlaceholder
                      : errors.contains(AppealFieldError.textTooLong)
                      ? l10n.caseReplyErrorTooLong(ReplyRules.textMaxLength)
                      : errors.contains(AppealFieldError.textMissing)
                      ? l10n.caseAppealErrorTextMissing
                      : null,
                  maxLength: ReplyRules.textMaxLength,
                  availability: availability,
                ),
              ],
            ),
          ),
        );
      },
    );
  }
}
