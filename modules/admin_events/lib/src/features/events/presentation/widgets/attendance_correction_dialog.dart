import 'package:admin_events/src/common/presentation/extensions/admin_events_context_x.dart';
import 'package:admin_events/src/features/events/domain/entities/event_attendance.dart';
import 'package:admin_events/src/features/events/presentation/blocs/attendance_correction/attendance_correction_bloc.dart';
import 'package:admin_events/src/features/events/presentation/extensions/event_failure_text_x.dart';
import 'package:core/core.dart';
import 'package:design_system/design_system.dart';
import 'package:design_system/ui_desktop.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:shared/ui_desktop.dart';

/// What the dialog gives back: the tab the server answered with after the
/// correction, or null when nothing was saved (cancelled, or the tab changed
/// under the moderator and must be read again).
typedef AttendanceCorrectionResult = ({
  EventAttendance? saved,
  Failure? failure,
});

/// The dialog in which a moderator adds a record for a participant without
/// one or removes a participant's record (BRQ-13 S7 steps 2-3, R13, A19):
/// the reason is required and the save is not sent without it
/// (`ATTENDANCE_CORRECTION_REASON_REQUIRED` shows on the field). It stays
/// open on a failure and writes the server's message in it, except when the
/// tab changed meanwhile (a record added or removed already, the window
/// open): it then closes and the tab reloads. Needs the
/// [AttendanceCorrectionBloc] of the screen.
abstract final class AttendanceCorrectionDialog {
  static Future<AttendanceCorrectionResult> show(
    BuildContext context, {
    required String eventId,
    required AttendancePerson person,
    required AttendanceCorrectionAction action,
    String? caseId,
  }) async {
    final bloc = context.read<AttendanceCorrectionBloc>()
      ..add(const AttendanceCorrectionResetEvent());
    final done = await KezinDialog.show<bool>(
      context,
      builder: (_) => BlocProvider.value(
        value: bloc,
        child: AttendanceCorrectionDialogContent(
          eventId: eventId,
          person: person,
          action: action,
          caseId: caseId,
        ),
      ),
    );
    final state = bloc.state;
    return (
      saved: (done ?? false) ? state.saved : null,
      failure: done == false ? state.failure : null,
    );
  }
}

class AttendanceCorrectionDialogContent extends StatefulWidget {
  const AttendanceCorrectionDialogContent({
    required this.eventId,
    required this.person,
    required this.action,
    this.caseId,
    super.key,
  });

  final String eventId;
  final AttendancePerson person;
  final AttendanceCorrectionAction action;
  final String? caseId;

  @override
  State<AttendanceCorrectionDialogContent> createState() =>
      _AttendanceCorrectionDialogContentState();
}

class _AttendanceCorrectionDialogContentState
    extends State<AttendanceCorrectionDialogContent> {
  final _reason = TextEditingController();
  String? _reasonError;
  String? _failureMessage;

  @override
  void dispose() {
    _reason.dispose();
    super.dispose();
  }

  void _submit() {
    final l10n = context.l10n;
    final text = _reason.text.trim();
    final invalid =
        text.length < AttendanceRules.reasonMinLength ||
        text.length > AttendanceRules.reasonMaxLength;
    setState(() {
      _reasonError = invalid ? l10n.attendanceCorrectionReasonError : null;
      _failureMessage = null;
    });
    if (invalid) return;
    context.read<AttendanceCorrectionBloc>().add(
      AttendanceCorrectionSubmittedEvent(
        AttendanceCorrectionRequest(
          eventId: widget.eventId,
          userId: widget.person.userId,
          action: widget.action,
          reason: text,
          caseId: widget.caseId,
        ),
      ),
    );
  }

  void _onResult(BuildContext context, AttendanceCorrectionState state) {
    final failure = state.failure;
    if (failure == null) {
      if (state.status is SuccessStateStatus) {
        Navigator.of(context, rootNavigator: true).pop(true);
      }
      return;
    }
    if (failure.isAttendanceStale) {
      // The tab reloads behind the dialog and shows what changed.
      Navigator.of(context, rootNavigator: true).pop(false);
      return;
    }
    final l10n = context.l10n;
    setState(() {
      if (failure.isAttendanceReasonError) {
        _reasonError = failure.attendanceCorrectionMessage(l10n);
      } else {
        _failureMessage = failure.attendanceCorrectionMessage(l10n);
      }
    });
  }

  bool get _isDirty => _reason.text.trim().isNotEmpty;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final adding = widget.action == AttendanceCorrectionAction.add;
    final name = widget.person.isDeleted
        ? l10n.eventsDeletedUser
        : widget.person.displayName;
    return BlocConsumer<AttendanceCorrectionBloc, AttendanceCorrectionState>(
      listenWhen: (previous, current) => previous.status != current.status,
      listener: _onResult,
      builder: (context, state) {
        final busy = state.status.isLoading;
        return AdminUnsavedGuard(
          isDirty: () => _isDirty,
          child: KezinDialog<bool>(
            onClose: () => AdminUnsavedGuard.leave(context),
            title: adding
                ? l10n.attendanceAddTitle(name)
                : l10n.attendanceRemoveTitle(name),
            description: adding
                ? l10n.attendanceAddDescription
                : l10n.attendanceRemoveDescription,
            primaryAction: KezinOverlayAction<bool>(
              label: adding ? l10n.attendanceAdd : l10n.attendanceRemove,
              closes: false,
              destructive: !adding,
              enabled: !busy,
              loading: busy,
              onPressed: _submit,
            ),
            secondaryAction: KezinOverlayAction<bool>(
              label: l10n.attendanceCancel,
              enabled: !busy,
              closes: false,
              onPressed: () => AdminUnsavedGuard.leave(context),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              spacing: KezinSpacing.spacing16,
              children: [
                KezinTextArea(
                  label: l10n.attendanceReasonLabel,
                  controller: _reason,
                  helperText: l10n.attendanceReasonHelper,
                  errorText: _reasonError,
                  maxLength: AttendanceRules.reasonMaxLength,
                  required: true,
                  availability: busy
                      ? KezinFieldAvailability.disabled
                      : KezinFieldAvailability.enabled,
                ),
                if (widget.caseId != null)
                  KezinBanner(title: l10n.attendanceLinkedToCase),
                if (_failureMessage != null)
                  KezinBanner(
                    tone: KezinBannerTone.error,
                    title: l10n.attendanceCorrectionErrorTitle,
                    message: _failureMessage,
                  ),
              ],
            ),
          ),
        );
      },
    );
  }
}
