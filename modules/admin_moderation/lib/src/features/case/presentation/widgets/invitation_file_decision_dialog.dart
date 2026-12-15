import 'package:admin_moderation/src/common/presentation/extensions/admin_moderation_context_x.dart';
import 'package:admin_moderation/src/features/case/domain/entities/invitation_file.dart';
import 'package:admin_moderation/src/features/case/domain/entities/invitation_file_rules.dart';
import 'package:admin_moderation/src/features/case/domain/entities/moderation_rule.dart';
import 'package:admin_moderation/src/features/case/domain/entities/reply_template.dart';
import 'package:admin_moderation/src/features/case/domain/usecases/resolve_invitation_file_use_case.dart';
import 'package:admin_moderation/src/features/case/presentation/blocs/invitation_file_decision/invitation_file_decision_bloc.dart';
import 'package:admin_moderation/src/features/case/presentation/blocs/invitation_file_templates/invitation_file_templates_bloc.dart';
import 'package:admin_moderation/src/features/case/presentation/extensions/action_labels_x.dart';
import 'package:admin_moderation/src/features/case/presentation/extensions/case_failure_text_x.dart';
import 'package:admin_moderation/src/features/case/presentation/extensions/invitation_file_labels_x.dart';
import 'package:core/core.dart';
import 'package:design_system/design_system.dart';
import 'package:design_system/ui_desktop.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared/ui_desktop.dart';

/// The dialog in which a moderator decides an invitation file once (BRQ-13
/// S9 steps 3 to 5, R15): "No violation", "Warning" or "Invitation cooldown"
/// with the rule, the reason for the sender's notice, the days (7 to 30) and
/// an `invitation_file_reply` template every reporter gets as it is. When the
/// automatic cooldown is already in effect the cooldown only confirms it and
/// asks for no days (A25). It stays open on a failure and shows it; it closes
/// when the file is decided or was decided meanwhile. Needs the
/// [InvitationFileDecisionBloc] and the [InvitationFileTemplatesBloc] of the
/// file screen.
abstract final class InvitationFileDecisionDialog {
  /// Opens the dialog for [file]. Completes with true when it was decided.
  static Future<bool> show(
    BuildContext context, {
    required InvitationFile file,
  }) async {
    final decision = context.read<InvitationFileDecisionBloc>()
      ..add(const InvitationFileDecisionResetEvent());
    final templates = context.read<InvitationFileTemplatesBloc>()
      ..add(const InvitationFileTemplatesRequestedEvent());
    final decided = await KezinDialog.show<bool>(
      context,
      builder: (_) => MultiBlocProvider(
        providers: [
          BlocProvider.value(value: decision),
          BlocProvider.value(value: templates),
        ],
        child: InvitationFileDecisionDialogContent(file: file),
      ),
    );
    return decided ?? false;
  }
}

class InvitationFileDecisionDialogContent extends StatefulWidget {
  const InvitationFileDecisionDialogContent({required this.file, super.key});

  final InvitationFile file;

  @override
  State<InvitationFileDecisionDialogContent> createState() =>
      _InvitationFileDecisionDialogContentState();
}

class _InvitationFileDecisionDialogContentState
    extends State<InvitationFileDecisionDialogContent> {
  final _reason = TextEditingController();
  final _days = TextEditingController();

  InvitationFileDecision? _decision;
  String? _rule;
  String? _templateId;
  bool _submitted = false;
  String? _failureMessage;
  bool _ruleRejected = false;
  bool _daysRejected = false;

  @override
  void dispose() {
    _reason.dispose();
    _days.dispose();
    super.dispose();
  }

  bool get _confirmsAutomated =>
      _decision == InvitationFileDecision.invitationCooldown &&
      widget.file.activeAutomatedCooldown != null;

  bool get _isMeasure =>
      _decision == InvitationFileDecision.warning ||
      _decision == InvitationFileDecision.invitationCooldown;

  Set<InvitationFileFieldError> get _errors => InvitationFileRules.validate(
    decision: _decision,
    ruleCode: _rule,
    reason: _reason.text,
    days: int.tryParse(_days.text.trim()),
    templateId: _templateId,
    confirmsAutomated: _confirmsAutomated,
  );

  void _chooseDecision(
    InvitationFileDecision? decision,
    List<ReplyTemplate> templates,
  ) {
    setState(() {
      _decision = decision;
      _failureMessage = null;
      final chosen = templates.where((t) => t.id == _templateId).firstOrNull;
      // A template written for the other outcome no longer fits.
      if (chosen != null &&
          decision != null &&
          !chosen.fits(InvitationFileRules.outcomeOf(decision))) {
        _templateId = null;
      }
    });
  }

  void _submit() {
    final decision = _decision;
    if (decision == null) return;
    setState(() {
      _submitted = true;
      _failureMessage = null;
      _ruleRejected = false;
      _daysRejected = false;
    });
    if (_errors.isNotEmpty) return;
    context.read<InvitationFileDecisionBloc>().add(
      InvitationFileDecisionSubmittedEvent(
        ResolveInvitationFileParams(
          file: widget.file,
          decision: decision,
          ruleCode: _rule,
          reason: _reason.text,
          days: int.tryParse(_days.text.trim()),
          templateId: _templateId,
        ),
      ),
    );
  }

  void _onResult(BuildContext context, InvitationFileDecisionState state) {
    final failure = state.failure;
    if (failure == null) {
      if (state.status is SuccessStateStatus) {
        Navigator.of(context, rootNavigator: true).pop(true);
      }
      return;
    }
    if (failure.isFileStale) {
      // The file reloads behind the dialog; the moderator reads it again.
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
        default:
          _failureMessage = failure.fileMessage(l10n);
      }
    });
  }

  bool get _isDirty =>
      _decision != null ||
      _rule != null ||
      _templateId != null ||
      _reason.text.trim().isNotEmpty ||
      _days.text.trim().isNotEmpty;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final templatesState = context.watch<InvitationFileTemplatesBloc>().state;
    final templates = templatesState.templates;
    final decision = _decision;
    final offered = [
      for (final template in templates)
        if (decision == null ||
            template.fits(InvitationFileRules.outcomeOf(decision)))
          template,
    ];
    final chosen = offered.where((t) => t.id == _templateId).firstOrNull;
    return BlocConsumer<
      InvitationFileDecisionBloc,
      InvitationFileDecisionState
    >(
      listenWhen: (previous, current) => previous.status != current.status,
      listener: _onResult,
      builder: (context, state) {
        final busy = state.status.isLoading;
        final availability = busy
            ? KezinFieldAvailability.disabled
            : KezinFieldAvailability.enabled;
        final errors = _submitted
            ? _errors
            : const <InvitationFileFieldError>{};
        return AdminUnsavedGuard(
          isDirty: () => _isDirty,
          child: KezinDialog<bool>(
            onClose: () => AdminUnsavedGuard.leave(context),
            title: l10n.inviteFileDialogTitle,
            description: l10n.inviteFileDialogDescription,
            primaryAction: KezinOverlayAction<bool>(
              label: l10n.inviteFileSubmit,
              closes: false,
              enabled: _decision != null && !busy,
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
                    title: l10n.inviteFileErrorTitle,
                    message: message,
                  ),
                KezinRadioGroup<InvitationFileDecision>(
                  groupValue: _decision,
                  semanticLabel: l10n.inviteFileDecisionGroup,
                  onChanged: (value) {
                    if (!busy) _chooseDecision(value, templates);
                  },
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      for (final option in InvitationFileDecision.values)
                        KezinRadio<InvitationFileDecision>(
                          value: option,
                          label: option.label(l10n),
                          description: option.hint(l10n),
                          availability: availability,
                        ),
                    ],
                  ),
                ),
                if (_isMeasure) ...[
                  KezinSelectField<String>(
                    label: l10n.caseActionRuleLabel,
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
                        errors.contains(InvitationFileFieldError.ruleMissing) ||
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
                    helperText: l10n.inviteFileReasonHelper,
                    errorText:
                        errors.contains(InvitationFileFieldError.reasonMissing)
                        ? l10n.caseActionErrorReason
                        : null,
                    maxLength: InvitationFileRules.reasonMaxLength,
                    availability: availability,
                  ),
                ],
                if (decision == InvitationFileDecision.invitationCooldown)
                  if (_confirmsAutomated)
                    KezinBanner(title: l10n.inviteFileConfirmAutomated)
                  else
                    KezinTextField(
                      label: l10n.inviteFileDaysLabel,
                      controller: _days,
                      required: true,
                      helperText: l10n.inviteFileDaysHelper,
                      errorText:
                          errors.contains(
                                InvitationFileFieldError.daysInvalid,
                              ) ||
                              _daysRejected
                          ? l10n.inviteFileErrorDays
                          : null,
                      keyboardType: TextInputType.number,
                      inputFormatters: [FilteringTextInputFormatter.digitsOnly],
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
                        context.read<InvitationFileTemplatesBloc>().add(
                          const InvitationFileTemplatesRequestedEvent(),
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
                    value: chosen?.id,
                    required: true,
                    helperText: l10n.inviteFileTemplateHelper,
                    errorText:
                        errors.contains(
                          InvitationFileFieldError.templateMissing,
                        )
                        ? l10n.inviteFileErrorTemplate
                        : null,
                    onChanged: busy
                        ? null
                        : (id) => setState(() {
                            _templateId = id;
                            _failureMessage = null;
                          }),
                    availability: availability,
                  ),
                if (chosen != null)
                  KezinBanner(
                    title: l10n.inviteFileTemplatePreview,
                    // Every reporter gets their own case number here.
                    message: chosen.textFor(l10n.inviteFilePreviewCaseNumber),
                  ),
              ],
            ),
          ),
        );
      },
    );
  }
}
