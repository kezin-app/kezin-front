import 'dart:async';

import 'package:auto_route/auto_route.dart';
import 'package:client_safety/src/common/presentation/extensions/client_safety_context_x.dart';
import 'package:client_safety/src/features/reports/domain/entities/report_target.dart';
import 'package:client_safety/src/features/reports/presentation/blocs/report_form/report_form_bloc.dart';
import 'package:client_safety/src/features/reports/presentation/widgets/report_evidence_list.dart';
import 'package:core/core.dart';
import 'package:design_system/design_system.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:shared/shared.dart';
import 'package:url_launcher/url_launcher.dart';

/// The fields of the report form around `KezinReportForm`: the screen keeps
/// the text controller, the bloc keeps the values.
class ReportFormBody extends StatefulWidget {
  const ReportFormBody({
    required this.target,
    required this.state,
    super.key,
  });

  final ReportTarget target;
  final ReportFormState state;

  @override
  State<ReportFormBody> createState() => _ReportFormBodyState();
}

class _ReportFormBodyState extends State<ReportFormBody> {
  static final _emergency = Uri(scheme: 'tel', path: '112');

  final TextEditingController _comment = TextEditingController();
  bool _touched = false;

  @override
  void dispose() {
    _comment.dispose();
    super.dispose();
  }

  String? _subject() {
    final l10n = context.l10n;
    final name = widget.target.subject;
    return switch (widget.target.kind) {
      ReportTargetKind.platform => l10n.reportFormSubjectPlatform,
      ReportTargetKind.event when name != null => l10n.reportFormSubjectEvent(
        name,
      ),
      ReportTargetKind.user when name != null => l10n.reportFormSubjectUser(
        name,
      ),
      _ => name,
    };
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final bloc = context.read<ReportFormBloc>();
    final state = widget.state;
    final submitting = state.submitStatus.isLoading;
    final category = state.category;
    final today = DateTime.now();
    final tooShort = _touched && !state.descriptionValid;
    return ListView(
      padding: const EdgeInsets.all(KezinSpacing.spacing16),
      children: [
        ReportEvidenceList(
          files: state.files,
          enabled: !submitting,
          onRemove: (index) =>
              bloc.add(ReportFormEvent.screenshotRemoved(index)),
        ),
        KezinReportForm(
          title: l10n.reportFormTitle,
          subject: _subject(),
          reasonsTitle: l10n.reportFormReasonsTitle,
          reasons: [
            for (final item in state.categories)
              KezinReportReason(id: item.code, label: item.label),
          ],
          selectedReasonId: state.categoryCode,
          onReasonChanged: (code) =>
              bloc.add(ReportFormEvent.categoryChosen(code)),
          comment: KezinTextArea(
            label: l10n.reportFormCommentLabel,
            controller: _comment,
            helperText: l10n.reportFormCommentHelper,
            errorText: tooShort ? l10n.reportFormCommentTooShort : null,
            maxLength: ReportFormBloc.maxLength,
            required: true,
            availability: submitting
                ? KezinFieldAvailability.disabled
                : KezinFieldAvailability.enabled,
            onChanged: (text) {
              setState(() => _touched = true);
              bloc.add(ReportFormEvent.descriptionChanged(text));
            },
          ),
          screenshotsLabel: state.files.length < ReportFormBloc.maxScreenshots
              ? l10n.reportFormScreenshots
              : null,
          onAddScreenshots: () =>
              bloc.add(const ReportFormEvent.screenshotsRequested()),
          offlineLabel: l10n.reportFormOffline,
          offline: state.offline,
          onOfflineChanged: (value) =>
              bloc.add(ReportFormEvent.offlineChanged(value: value)),
          offlineDate: KezinDateField(
            label: l10n.reportFormOfflineDate,
            pickerTitle: l10n.reportFormOfflineDate,
            confirmLabel: l10n.reportFormOfflineDateConfirm,
            firstDate: today.subtract(const Duration(days: 365)),
            lastDate: today,
            value: state.offlineDate,
            required: true,
            useRootNavigator: true,
            availability: submitting
                ? KezinFieldAvailability.disabled
                : KezinFieldAvailability.enabled,
            onChanged: (date) =>
                bloc.add(ReportFormEvent.offlineDateChanged(date)),
          ),
          contactLabel: l10n.reportFormContact,
          contact: state.contactAllowed,
          onContactChanged: (value) =>
              bloc.add(ReportFormEvent.contactChanged(value: value)),
          depictedLabel: state.asksDepicted(widget.target.kind)
              ? l10n.reportFormDepicted
              : null,
          depictedDescription: l10n.reportFormDepictedDescription,
          depicted: state.depicted,
          onDepictedChanged: (value) =>
              bloc.add(ReportFormEvent.depictedChanged(value: value)),
          blockLabel: widget.target.authorId == null
              ? null
              : l10n.reportFormAlsoBlock,
          blockDescription: widget.target.authorName,
          block: state.alsoBlock,
          onBlockChanged: (value) =>
              bloc.add(ReportFormEvent.blockChanged(value: value)),
          note: state.offline
              ? l10n.reportFormNoteOffline
              : l10n.reportFormNoteDefault,
          emergencyTitle: (category?.showsEmergencyHint ?? false)
              ? l10n.reportFormEmergencyTitle
              : null,
          emergencyActionLabel: l10n.reportFormEmergencyAction,
          onEmergencyAction: () => unawaited(launchUrl(_emergency)),
          submitLabel: l10n.reportFormSubmit,
          onSubmit: state.canSubmit
              ? () => bloc.add(const ReportFormEvent.submitted())
              : null,
          submitting: submitting,
          cancelLabel: l10n.reportFormCancel,
          onCancel: () => unawaited(context.router.maybePop()),
        ),
      ],
    );
  }
}
