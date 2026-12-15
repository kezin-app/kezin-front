import 'package:admin_moderation/src/common/domain/entities/report_case_kind.dart';
import 'package:admin_moderation/src/common/presentation/extensions/admin_moderation_context_x.dart';
import 'package:admin_moderation/src/features/case/domain/entities/case_detail.dart';
import 'package:admin_moderation/src/features/case/domain/entities/case_enums.dart';
import 'package:admin_moderation/src/features/case/domain/entities/reply_rules.dart';
import 'package:admin_moderation/src/features/case/domain/entities/reply_template.dart';
import 'package:admin_moderation/src/features/case/domain/usecases/reply_to_case_use_case.dart';
import 'package:admin_moderation/src/features/case/presentation/blocs/case_reply/case_reply_bloc.dart';
import 'package:admin_moderation/src/features/case/presentation/blocs/reply_templates/reply_templates_bloc.dart';
import 'package:admin_moderation/src/features/case/presentation/extensions/case_failure_text_x.dart';
import 'package:admin_moderation/src/features/case/presentation/extensions/case_labels_x.dart';
import 'package:core/core.dart';
import 'package:design_system/design_system.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared/ui_desktop.dart';

/// The reasoned reply to the reporter of a decided report or guest
/// complaint (BRQ-13 S1 step 5; BRQ-11 A8, R4): the outcome, a template from
/// the server, the text to edit, "Send to every reporter of this target" for
/// a case in a group and "Mark as bad-faith report". Its input lives in this
/// widget, so a refused or failed send, or a sign-in again after the session
/// ended, leaves the text where it was (NFR-08). The server's answer is
/// handled by the case page; this form shows the failure.
class CaseReplyForm extends StatefulWidget {
  const CaseReplyForm({
    required this.detail,
    this.isMainStep = true,
    super.key,
  });

  final CaseDetail detail;

  /// Whether this is the next step of the case: its button is filled.
  final bool isMainStep;

  @override
  State<CaseReplyForm> createState() => _CaseReplyFormState();
}

class _CaseReplyFormState extends State<CaseReplyForm> {
  final _text = TextEditingController();
  CaseOutcome? _outcome;
  String? _templateId;
  late bool _toGroup;
  bool _badFaith = false;
  bool _submitted = false;
  String? _failureMessage;

  /// The reply was sent; what the fields still show is not unsaved.
  bool _sent = false;

  CaseDetail get _detail => widget.detail;

  /// Whether the case is one of several reports on one target (A3).
  bool get _inTargetGroup {
    final group = _detail.group;
    return group != null &&
        group.kind == CaseGroupKind.target &&
        group.status == CaseGroupStatus.open &&
        group.memberCount > 1;
  }

  @override
  void initState() {
    super.initState();
    // Every reporter of a group gets a reply (BRQ-13 A3): ticked by default.
    _toGroup = _inTargetGroup;
    _text.addListener(_onTextChanged);
    context.read<ReplyTemplatesBloc>().add(
      ReplyTemplatesRequestedEvent(_detail.kind),
    );
  }

  @override
  void dispose() {
    _text
      ..removeListener(_onTextChanged)
      ..dispose();
    super.dispose();
  }

  void _onTextChanged() => setState(() {});

  Set<ReplyFieldError> get _errors => ReplyRules.validate(
    outcome: _outcome,
    templateId: _templateId,
    text: _text.text,
  );

  bool get _complete =>
      _outcome != null && _templateId != null && _text.text.trim().isNotEmpty;

  void _chooseOutcome(CaseOutcome? outcome, List<ReplyTemplate> templates) {
    setState(() {
      _outcome = outcome;
      _failureMessage = null;
      if (outcome != CaseOutcome.noViolationFound) _badFaith = false;
      final chosen = templates.where((t) => t.id == _templateId).firstOrNull;
      // A template written for the other outcome no longer fits; the text
      // the moderator edited stays.
      if (chosen != null && !chosen.fits(outcome)) _templateId = null;
    });
  }

  void _chooseTemplate(String? id, List<ReplyTemplate> templates) {
    final template = templates.where((t) => t.id == id).firstOrNull;
    if (template == null) return;
    setState(() {
      _templateId = template.id;
      _outcome = template.outcome ?? _outcome;
      // A group's reply keeps the placeholder: the server writes each
      // reporter's own case number into it (BRQ-13 A3; BRQ-11 R15).
      _text.text = _inTargetGroup
          ? template.body
          : template.textFor(_detail.caseNumber);
      _failureMessage = null;
    });
  }

  void _submit() {
    final outcome = _outcome;
    final templateId = _templateId;
    if (outcome == null || templateId == null) return;
    final errors = _errors;
    if (errors.contains(ReplyFieldError.placeholderLeft) ||
        errors.contains(ReplyFieldError.textTooLong)) {
      setState(() {
        _submitted = true;
        _failureMessage = null;
      });
      return;
    }
    setState(() {
      _submitted = false;
      _failureMessage = null;
    });
    context.read<CaseReplyBloc>().add(
      CaseReplySubmittedEvent(
        ReplyToCaseParams(
          detail: _detail,
          outcome: outcome,
          templateId: templateId,
          text: _text.text,
          applyToGroup: _toGroup,
          isBadFaith: _badFaith,
        ),
      ),
    );
  }

  bool get _isDirty =>
      !_sent &&
      (_outcome != null ||
          _templateId != null ||
          _text.text.trim().isNotEmpty ||
          _badFaith ||
          _toGroup != _inTargetGroup);

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final scheme = context.kezinColors;
    final text = context.kezinText;
    final templatesState = context.watch<ReplyTemplatesBloc>().state;
    final busy = context.select<CaseReplyBloc, bool>(
      (bloc) => bloc.state.status.isLoading,
    );
    final availability = busy
        ? KezinFieldAvailability.disabled
        : KezinFieldAvailability.enabled;
    final templates = templatesState.templates;
    final offered = [
      for (final template in templates)
        if (template.fits(_outcome)) template,
    ];
    final errors = _submitted ? _errors : const <ReplyFieldError>{};
    final email = _detail.reporterEmail;
    return AdminUnsavedGuard(
      isDirty: () => _isDirty,
      child: BlocListener<CaseReplyBloc, CaseReplyState>(
        listenWhen: (previous, current) => previous.status != current.status,
        listener: (context, state) {
          final failure = state.failure;
          if (state.status is SuccessStateStatus) _sent = true;
          if (failure != null) {
            setState(() => _failureMessage = failure.replyMessage(l10n));
          }
        },
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          spacing: KezinSpacing.spacing16,
          children: [
            Text(
              l10n.caseReplyIntro,
              style: text.bodyMedium?.copyWith(color: scheme.onSurfaceVariant),
            ),
            if (_detail.kind == ReportCaseKind.guestComplaint)
              KezinBanner(
                title: email == null
                    ? l10n.caseReplyEmailNoteNoAddress
                    : l10n.caseReplyEmailNote(email),
              ),
            if (_failureMessage case final message?)
              KezinBanner(
                tone: KezinBannerTone.error,
                title: l10n.caseReplyErrorTitle,
                message: message,
              ),
            KezinRadioGroup<CaseOutcome>(
              groupValue: _outcome,
              semanticLabel: l10n.caseReplyOutcomeGroup,
              onChanged: (value) {
                if (!busy) _chooseOutcome(value, templates);
              },
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  for (final outcome in CaseOutcome.values)
                    KezinRadio<CaseOutcome>(
                      value: outcome,
                      label: outcome.label(l10n),
                      description: switch (outcome) {
                        CaseOutcome.actionTaken =>
                          l10n.caseReplyOutcomeActionTakenHint,
                        CaseOutcome.noViolationFound =>
                          l10n.caseReplyOutcomeNoViolationHint,
                      },
                      availability: availability,
                    ),
                ],
              ),
            ),
            if (templatesState.status.isLoading)
              KezinProgress(semanticLabel: l10n.caseReplyTemplatesLoading)
            else if (templatesState.failure != null)
              KezinBanner(
                tone: KezinBannerTone.error,
                title: l10n.caseReplyTemplatesError,
                primaryActionLabel: l10n.caseReplyTemplatesRetry,
                onPrimaryAction: () => context.read<ReplyTemplatesBloc>().add(
                  ReplyTemplatesRequestedEvent(_detail.kind),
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
                onChanged: busy ? null : (id) => _chooseTemplate(id, templates),
                availability: availability,
              ),
            KezinTextArea(
              label: l10n.caseReplyTextLabel,
              controller: _text,
              required: true,
              helperText:
                  _text.text.contains(ReplyTemplate.caseNumberPlaceholder)
                  ? l10n.caseReplyTextNumberHelper(
                      ReplyTemplate.caseNumberPlaceholder,
                    )
                  : l10n.caseReplyTextHelper,
              errorText: errors.contains(ReplyFieldError.placeholderLeft)
                  ? l10n.caseReplyErrorPlaceholder
                  : errors.contains(ReplyFieldError.textTooLong)
                  ? l10n.caseReplyErrorTooLong(ReplyRules.textMaxLength)
                  : null,
              maxLength: ReplyRules.textMaxLength,
              availability: availability,
            ),
            if (_inTargetGroup)
              KezinCheckbox(
                label: l10n.caseReplyGroupLabel,
                description: l10n.caseReplyGroupHelper(
                  _detail.group?.memberCount ?? 0,
                ),
                selection: _toGroup
                    ? KezinCheckboxSelection.checked
                    : KezinCheckboxSelection.unchecked,
                onChanged: (value) => setState(() => _toGroup = value),
                availability: availability,
              ),
            if (_outcome == CaseOutcome.noViolationFound)
              KezinCheckbox(
                label: l10n.caseReplyBadFaithLabel,
                description: l10n.caseReplyBadFaithHelper,
                selection: _badFaith
                    ? KezinCheckboxSelection.checked
                    : KezinCheckboxSelection.unchecked,
                onChanged: (value) => setState(() => _badFaith = value),
                availability: availability,
              ),
            Text(
              l10n.caseReplyReportedUserNote,
              style: text.bodySmall?.copyWith(color: scheme.onSurfaceVariant),
            ),
            Align(
              alignment: AlignmentDirectional.centerStart,
              child: KezinButton(
                label: l10n.caseReplySubmit,
                type: widget.isMainStep
                    ? KezinButtonType.primary
                    : KezinButtonType.outlined,
                size: KezinButtonSize.small,
                expand: false,
                loading: busy,
                onPressed: busy || !_complete ? null : _submit,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
