import 'package:admin_moderation/src/common/presentation/extensions/admin_moderation_context_x.dart';
import 'package:admin_moderation/src/features/case/domain/entities/police_report.dart';
import 'package:admin_moderation/src/features/case/domain/entities/recorded_police_report.dart';
import 'package:admin_moderation/src/features/case/presentation/blocs/police_report/police_report_bloc.dart';
import 'package:admin_moderation/src/features/case/presentation/extensions/case_failure_text_x.dart';
import 'package:core/core.dart';
import 'package:design_system/design_system.dart';
import 'package:design_system/ui_desktop.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared/ui_desktop.dart';

/// The dialog in which a moderator records a police report (BRQ-13 A9, R6;
/// BRQ-11 R5): its reference, the time it was made and an optional note.
/// The record is immutable, so this is a dialog (an irreversible action).
/// It stays open on a failure and writes the server's error in it; it
/// completes with the record and the reloaded case, or with null when
/// cancelled.
abstract final class CasePoliceReportDialog {
  static Future<RecordedPoliceReport?> show(
    BuildContext context, {
    required String caseId,
  }) => KezinDialog.show<RecordedPoliceReport>(
    context,
    builder: (_) => BlocProvider(
      create: (_) => sl<PoliceReportBloc>(),
      child: CasePoliceReportDialogContent(caseId: caseId),
    ),
  );
}

class CasePoliceReportDialogContent extends StatefulWidget {
  const CasePoliceReportDialogContent({required this.caseId, super.key});

  final String caseId;

  @override
  State<CasePoliceReportDialogContent> createState() =>
      _CasePoliceReportDialogContentState();
}

class _CasePoliceReportDialogContentState
    extends State<CasePoliceReportDialogContent> {
  final _reference = TextEditingController();
  final _note = TextEditingController();
  final _now = DateTime.now();
  final _timeFocus = FocusNode();

  late DateTime? _date = DateUtils.dateOnly(_now);
  late TimeOfDay? _time = TimeOfDay.fromDateTime(_now);
  bool _submitted = false;
  String? _failureMessage;

  @override
  void dispose() {
    _timeFocus.dispose();
    _reference.dispose();
    _note.dispose();
    super.dispose();
  }

  /// Null while the fields hold no date or no time.
  DateTime? get _reportedAt {
    final date = _date;
    final time = _time;
    return date == null || time == null
        ? null
        : DateTime(date.year, date.month, date.day, time.hour, time.minute);
  }

  bool get _referenceInvalid {
    final length = _reference.text.trim().length;
    return length == 0 || length > PoliceReportRules.referenceMaxLength;
  }

  bool get _timeInvalid => _reportedAt?.isAfter(DateTime.now()) ?? true;

  bool get _noteInvalid =>
      _note.text.trim().length > PoliceReportRules.noteMaxLength;

  void _submit() {
    setState(() {
      _submitted = true;
      _failureMessage = null;
    });
    final reportedAt = _reportedAt;
    if (_referenceInvalid ||
        _timeInvalid ||
        _noteInvalid ||
        reportedAt == null) {
      return;
    }
    context.read<PoliceReportBloc>().add(
      PoliceReportSubmittedEvent(
        PoliceReportRequest(
          caseId: widget.caseId,
          reference: _reference.text,
          reportedAt: reportedAt.toUtc(),
          note: _note.text,
        ),
      ),
    );
  }

  void _onResult(BuildContext context, PoliceReportState state) {
    final failure = state.failure;
    if (failure == null) {
      final recorded = state.recorded;
      if (recorded != null && state.status is SuccessStateStatus) {
        Navigator.of(context, rootNavigator: true).pop(recorded);
      }
      return;
    }
    setState(() => _failureMessage = failure.policeReportMessage(context.l10n));
  }

  bool get _isDirty =>
      _reference.text.trim().isNotEmpty ||
      _note.text.trim().isNotEmpty ||
      _date != DateUtils.dateOnly(_now) ||
      _time != TimeOfDay.fromDateTime(_now);

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return BlocConsumer<PoliceReportBloc, PoliceReportState>(
      listenWhen: (previous, current) => previous.status != current.status,
      listener: _onResult,
      builder: (context, state) {
        final busy = state.status.isLoading;
        final availability = busy
            ? KezinFieldAvailability.disabled
            : KezinFieldAvailability.enabled;
        return AdminUnsavedGuard(
          isDirty: () => _isDirty,
          child: KezinDialog<RecordedPoliceReport>(
            onClose: () => AdminUnsavedGuard.leave(context),
            title: l10n.casePoliceDialogTitle,
            description: l10n.casePoliceDialogDescription,
            primaryAction: KezinOverlayAction<RecordedPoliceReport>(
              label: l10n.casePoliceSubmit,
              closes: false,
              enabled: !busy,
              loading: busy,
              onPressed: _submit,
            ),
            secondaryAction: KezinOverlayAction<RecordedPoliceReport>(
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
                    title: l10n.casePoliceErrorTitle,
                    message: message,
                  ),
                KezinTextField(
                  label: l10n.casePoliceRefLabel,
                  controller: _reference,
                  required: true,
                  helperText: l10n.casePoliceRefHelper,
                  errorText: _submitted && _referenceInvalid
                      ? l10n.casePoliceErrorRef
                      : null,
                  maxLength: PoliceReportRules.referenceMaxLength,
                  availability: availability,
                ),
                KezinDateField(
                  label: l10n.casePoliceDateLabel,
                  value: _date,
                  firstDate: DateTime(_now.year - 1),
                  lastDate: DateUtils.dateOnly(_now),
                  confirmLabel: l10n.casePoliceConfirm,
                  required: true,
                  errorText: _submitted && _timeInvalid
                      ? _reportedAt == null
                            ? l10n.moderationErrorDateTimeRequired
                            : l10n.casePoliceErrorReportedAt
                      : null,
                  onChanged: (value) => setState(() => _date = value),
                  onCompleted: _timeFocus.requestFocus,
                  availability: availability,
                ),
                KezinTimeField(
                  label: l10n.casePoliceTimeLabel,
                  value: _time,
                  confirmLabel: l10n.casePoliceConfirm,
                  required: true,
                  onChanged: (value) => setState(() => _time = value),
                  focusNode: _timeFocus,
                  availability: availability,
                ),
                KezinTextArea(
                  label: l10n.casePoliceNoteLabel,
                  controller: _note,
                  helperText: l10n.casePoliceNoteHelper,
                  errorText: _submitted && _noteInvalid
                      ? l10n.casePoliceErrorNote
                      : null,
                  maxLength: PoliceReportRules.noteMaxLength,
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
