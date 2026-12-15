import 'package:admin_moderation/src/common/presentation/extensions/admin_moderation_context_x.dart';
import 'package:admin_moderation/src/features/case/domain/entities/action_rules.dart';
import 'package:admin_moderation/src/features/case/domain/entities/age_check_request.dart';
import 'package:admin_moderation/src/features/case/domain/entities/age_check_resolution.dart';
import 'package:admin_moderation/src/features/case/domain/entities/case_detail.dart';
import 'package:admin_moderation/src/features/case/domain/entities/moderation_rule.dart';
import 'package:admin_moderation/src/features/case/presentation/blocs/case_age_check/case_age_check_bloc.dart';
import 'package:admin_moderation/src/features/case/presentation/extensions/action_labels_x.dart';
import 'package:admin_moderation/src/features/case/presentation/extensions/case_failure_text_x.dart';
import 'package:admin_moderation/src/features/case/presentation/extensions/case_labels_x.dart';
import 'package:core/core.dart';
import 'package:design_system/design_system.dart';
import 'package:design_system/ui_desktop.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared/ui_desktop.dart';

/// The dialog in which a moderator records the outcome of the age check of a
/// suspected minor (BRQ-13 A7; BRQ-01 A15): "Refuted" or "Confirmed minor",
/// with the rule, the reason and an evidence reference. It stays open on a
/// failure and writes the server's error on its field; it closes when the
/// outcome is recorded or when the check was decided meanwhile. Needs the
/// [CaseAgeCheckBloc] of the case screen.
abstract final class CaseAgeCheckDialog {
  /// Opens the dialog for the [suspension] of [detail]. Completes with true
  /// when the outcome was recorded.
  static Future<bool> show(
    BuildContext context, {
    required CaseDetail detail,
    required CaseAction suspension,
  }) async {
    final bloc = context.read<CaseAgeCheckBloc>()
      ..add(const CaseAgeCheckResetEvent());
    final done = await KezinDialog.show<bool>(
      context,
      builder: (_) => BlocProvider.value(
        value: bloc,
        child: CaseAgeCheckDialogContent(
          caseId: detail.caseId,
          suspensionId: suspension.id,
        ),
      ),
    );
    return done ?? false;
  }
}

class CaseAgeCheckDialogContent extends StatefulWidget {
  const CaseAgeCheckDialogContent({
    required this.caseId,
    required this.suspensionId,
    super.key,
  });

  final String caseId;
  final String suspensionId;

  @override
  State<CaseAgeCheckDialogContent> createState() =>
      _CaseAgeCheckDialogContentState();
}

class _CaseAgeCheckDialogContentState extends State<CaseAgeCheckDialogContent> {
  final _reason = TextEditingController();
  final _evidence = TextEditingController();

  AgeCheckResolution? _resolution;
  String? _rule;
  bool _ruleMissing = false;
  bool _reasonMissing = false;
  String? _failureMessage;

  @override
  void dispose() {
    _reason.dispose();
    _evidence.dispose();
    super.dispose();
  }

  void _submit() {
    final resolution = _resolution;
    final ruleMissing = ModerationRule.byCode(_rule) == null;
    final reasonMissing = _reason.text.trim().isEmpty;
    if (resolution == null || ruleMissing || reasonMissing) {
      setState(() {
        _ruleMissing = ruleMissing;
        _reasonMissing = reasonMissing;
        _failureMessage = null;
      });
      return;
    }
    setState(() {
      _ruleMissing = false;
      _reasonMissing = false;
      _failureMessage = null;
    });
    context.read<CaseAgeCheckBloc>().add(
      CaseAgeCheckSubmittedEvent(
        AgeCheckRequest(
          caseId: widget.caseId,
          actionId: widget.suspensionId,
          resolution: resolution,
          ruleCode: _rule,
          reason: _reason.text,
          evidenceRef: _evidence.text,
        ),
      ),
    );
  }

  void _onResult(BuildContext context, CaseAgeCheckState state) {
    final failure = state.failure;
    if (failure == null) {
      if (state.status is SuccessStateStatus) {
        Navigator.of(context, rootNavigator: true).pop(true);
      }
      return;
    }
    if (failure.isAgeCheckStale) {
      // The case reloads behind the dialog; the moderator reads it again.
      Navigator.of(context, rootNavigator: true).pop(false);
      return;
    }
    final l10n = context.l10n;
    setState(() {
      if (failure.caseErrorCode == 'ADMIN_REPORT_RULE_REQUIRED') {
        _ruleMissing = true;
      } else {
        _failureMessage = failure.ageCheckMessage(l10n);
      }
    });
  }

  bool get _isDirty =>
      _resolution != null ||
      _rule != null ||
      _reason.text.trim().isNotEmpty ||
      _evidence.text.trim().isNotEmpty;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return BlocConsumer<CaseAgeCheckBloc, CaseAgeCheckState>(
      listenWhen: (previous, current) => previous.status != current.status,
      listener: _onResult,
      builder: (context, state) {
        final busy = state.status.isLoading;
        return AdminUnsavedGuard(
          isDirty: () => _isDirty,
          child: KezinDialog<bool>(
            onClose: () => AdminUnsavedGuard.leave(context),
            title: l10n.caseAgeCheckDialogTitle,
            description: l10n.caseAgeCheckDialogDescription,
            primaryAction: KezinOverlayAction<bool>(
              label: l10n.caseAgeCheckSubmit,
              closes: false,
              enabled: _resolution != null && !busy,
              loading: busy,
              onPressed: _submit,
            ),
            secondaryAction: KezinOverlayAction<bool>(
              label: l10n.caseActionCancel,
              enabled: !busy,
              closes: false,
              onPressed: () => AdminUnsavedGuard.leave(context),
            ),
            child: KezinModerationActionForm<AgeCheckResolution>(
              typeLabel: l10n.caseAgeCheckOutcomeLabel,
              typePlaceholder: l10n.caseAgeCheckOutcomePlaceholder,
              typeOptions: [
                for (final resolution in AgeCheckResolution.values)
                  KezinSelectOption(
                    value: resolution,
                    label: resolution.label(l10n),
                  ),
              ],
              type: _resolution,
              onTypeChanged: (value) => setState(() {
                _resolution = value;
                _failureMessage = null;
              }),
              ruleLabel: l10n.caseActionRuleLabel,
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
                _ruleMissing = false;
              }),
              ruleHelperText: l10n.caseActionRuleHelper,
              ruleError: _ruleMissing ? l10n.caseActionErrorRule : null,
              reasonLabel: l10n.caseActionReasonLabel,
              reasonController: _reason,
              reasonHelperText: l10n.caseActionReasonHelper,
              reasonError: _reasonMissing ? l10n.caseActionErrorReason : null,
              reasonMaxLength: ActionRules.reasonMaxLength,
              evidence: KezinActionTextInput(
                label: l10n.caseActionEvidenceLabel,
                controller: _evidence,
                helperText: l10n.caseActionEvidenceHelper,
                maxLength: ActionRules.evidenceMaxLength,
              ),
              errorTitle: _failureMessage == null
                  ? null
                  : l10n.caseAgeCheckErrorTitle,
              errorMessage: _failureMessage,
              busy: busy,
            ),
          ),
        );
      },
    );
  }
}
