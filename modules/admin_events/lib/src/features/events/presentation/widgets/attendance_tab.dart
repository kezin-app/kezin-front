import 'dart:async';

import 'package:admin_events/src/common/presentation/extensions/admin_events_context_x.dart';
import 'package:admin_events/src/features/events/domain/entities/event_attendance.dart';
import 'package:admin_events/src/features/events/presentation/blocs/attendance/attendance_bloc.dart';
import 'package:admin_events/src/features/events/presentation/extensions/attendance_row_mapper.dart';
import 'package:admin_events/src/features/events/presentation/extensions/event_failure_text_x.dart';
import 'package:admin_events/src/features/events/presentation/extensions/event_formatter.dart';
import 'package:admin_events/src/features/events/presentation/extensions/event_labels_x.dart';
import 'package:admin_events/src/features/events/presentation/widgets/attendance_correction_dialog.dart';
import 'package:core/core.dart';
import 'package:design_system/design_system.dart';
import 'package:design_system/ui_desktop.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:shared/admin_navigation.dart';
import 'package:shared/ui_desktop.dart';

/// The Attendance tab of the event card (BRQ-13 S7 step 1, A20, A22, AC16):
/// the Organizer's automatic record, every participant's record with its
/// method, author and earlier corrections. The tab reads the server when it
/// first opens. Inside the 24-hour window and for Support it says why it is
/// read-only; a `403` shows "Not available for your role" and an event
/// with no attendance says so.
class AttendanceTab extends StatefulWidget {
  const AttendanceTab({required this.eventId, this.caseId, super.key});

  final String eventId;

  /// The dispute case the card is opened from: the corrections are linked to
  /// it (BRQ-13 S7 step 2).
  final String? caseId;

  @override
  State<AttendanceTab> createState() => _AttendanceTabState();
}

class _AttendanceTabState extends State<AttendanceTab> {
  @override
  void initState() {
    super.initState();
    context.read<AttendanceBloc>().add(AttendanceStartedEvent(widget.eventId));
  }

  @override
  Widget build(BuildContext context) =>
      BlocConsumer<AttendanceBloc, AttendanceState>(
        listenWhen: (previous, current) =>
            previous.status != current.status &&
            current.failure != null &&
            current.attendance != null,
        listener: (context, state) => KezinSnackbar.show(
          context,
          message: state.failure?.eventMessage(context.l10n) ?? '',
          tone: KezinSnackbarTone.error,
        ),
        builder: (context, state) {
          final l10n = context.l10n;
          final attendance = state.attendance;
          final failure = state.failure;
          if (attendance != null) {
            return AttendanceContent(
              eventId: widget.eventId,
              caseId: widget.caseId,
              attendance: attendance,
              refreshing: state.status.isLoading,
            );
          }
          if (failure == null) {
            return Center(
              child: KezinProgress(
                type: KezinProgressType.circular,
                semanticLabel: l10n.attendanceLoading,
              ),
            );
          }
          if (failure.isForbidden) {
            return const Center(child: AdminNotAvailableState());
          }
          final unavailable = failure.isAttendanceUnavailable;
          final offline = failure is NoConnectionFailure;
          return Center(
            child: KezinStateView(
              type: unavailable
                  ? KezinStateViewType.empty
                  : offline
                  ? KezinStateViewType.offline
                  : KezinStateViewType.error,
              title: unavailable
                  ? l10n.attendanceUnavailableTitle
                  : offline
                  ? l10n.eventsOfflineTitle
                  : l10n.attendanceErrorTitle,
              description: unavailable
                  ? l10n.attendanceUnavailableDescription
                  : offline
                  ? l10n.eventsOfflineDescription
                  : l10n.eventsErrorDescription,
              actionLabel: unavailable ? null : l10n.eventsRetry,
              onAction: unavailable
                  ? null
                  : () => context.read<AttendanceBloc>().add(
                      const AttendanceRefreshedEvent(),
                    ),
            ),
          );
        },
      );
}

/// The loaded Attendance tab: what the server says about the window and the
/// role, the recording facts and the table.
class AttendanceContent extends StatefulWidget {
  const AttendanceContent({
    required this.eventId,
    required this.attendance,
    required this.refreshing,
    this.caseId,
    super.key,
  });

  final String eventId;
  final String? caseId;
  final EventAttendance attendance;
  final bool refreshing;

  @override
  State<AttendanceContent> createState() => _AttendanceContentState();
}

class _AttendanceContentState extends State<AttendanceContent> {
  List<KezinAttendanceRow> _rows = const [];
  EventAttendance? _builtFrom;
  Locale? _builtLocale;

  /// Opens the dialog of one correction; a saved one shows the tab the
  /// server answered with and reads the server again, so the recording
  /// status shows as the server recomputed it (BRQ-13 A21, AC15, AC17). A
  /// tab that changed meanwhile reloads and says why.
  Future<void> _correct(
    AttendanceParticipant participant,
    AttendanceCorrectionAction action,
  ) async {
    final bloc = context.read<AttendanceBloc>();
    final result = await AttendanceCorrectionDialog.show(
      context,
      eventId: widget.eventId,
      person: participant.person,
      action: action,
      caseId: widget.caseId,
    );
    if (!mounted) return;
    final l10n = context.l10n;
    final saved = result.saved;
    final failure = result.failure;
    if (saved != null) {
      bloc
        ..add(AttendanceReplacedEvent(saved))
        ..add(const AttendanceRefreshedEvent());
      KezinSnackbar.show(
        context,
        message: switch (action) {
          AttendanceCorrectionAction.add => l10n.attendanceAddedSnackbar,
          AttendanceCorrectionAction.remove => l10n.attendanceRemovedSnackbar,
        },
        tone: KezinSnackbarTone.success,
      );
    } else if (failure != null) {
      bloc.add(const AttendanceRefreshedEvent());
      KezinSnackbar.show(
        context,
        message: failure.attendanceCorrectionMessage(l10n),
        tone: KezinSnackbarTone.error,
      );
    }
  }

  /// The controls of a participant's row: "Add record" without a record,
  /// "Remove record" with one. Only an editable tab has them; the
  /// Organizer's automatic record never does (A22).
  List<Widget> _actionsOf(AttendanceParticipant participant) {
    final l10n = context.l10n;
    final name = participant.person.isDeleted
        ? l10n.eventsDeletedUser
        : participant.person.displayName;
    final adding = participant.record == null;
    final action = adding
        ? AttendanceCorrectionAction.add
        : AttendanceCorrectionAction.remove;
    return [
      KezinButton(
        label: adding ? l10n.attendanceAdd : l10n.attendanceRemove,
        type: KezinButtonType.outlined,
        size: KezinButtonSize.small,
        expand: false,
        semanticLabel: adding
            ? l10n.attendanceAddSemantics(name)
            : l10n.attendanceRemoveSemantics(name),
        onPressed: () => unawaited(_correct(participant, action)),
      ),
    ];
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final format = EventFormatter(l10n);
    final attendance = widget.attendance;
    final refreshing = widget.refreshing;
    final reason = attendance.readOnlyReason;
    final caseId = widget.caseId;
    final locale = Localizations.localeOf(context);
    // Rows are rebuilt only for a new tab or a new language: the table keys
    // its rows by identity, so a stable list keeps keyboard focus.
    if (!identical(_builtFrom, attendance) || _builtLocale != locale) {
      _builtFrom = attendance;
      _builtLocale = locale;
      _rows = AttendanceRowMapper(l10n: l10n).rows(
        attendance,
        actions: attendance.editable ? _actionsOf : null,
      );
    }
    final rows = _rows;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: KezinSpacing.spacing16,
      children: [
        if (refreshing) KezinProgress(semanticLabel: l10n.attendanceLoading),
        if (caseId != null) _CaseBanner(caseId: caseId),
        if (reason == AttendanceReadOnlyReason.insideWindow)
          KezinBanner(
            title: l10n.attendanceInsideWindowTitle(
              format.dateTime(attendance.windowClosesAt),
            ),
            message: l10n.attendanceInsideWindowMessage,
          )
        else if (reason == AttendanceReadOnlyReason.roleReadOnly)
          KezinBanner(
            title: l10n.attendanceRoleReadOnlyTitle,
            message: l10n.attendanceRoleReadOnlyMessage,
          ),
        KezinCaseFacts(
          facts: [
            KezinCaseFact(
              label: l10n.eventFactRecording,
              value: attendance.recordingStatus.label(l10n),
            ),
            KezinCaseFact(
              label: l10n.attendanceFactWindow,
              value: format.dateTime(attendance.windowClosesAt),
            ),
            KezinCaseFact(
              label: l10n.attendanceFactRecords,
              value: format.count(attendance.participantRecordsCount),
            ),
            KezinCaseFact(
              label: l10n.attendanceFactConfirmations,
              value:
                  attendance.confirmationsCount?.toString() ??
                  l10n.eventsEmptyValue,
            ),
          ],
        ),
        KezinAttendanceTable(
          rows: rows,
          labels: KezinAttendanceTableLabels(
            tableLabel: l10n.attendanceTableLabel,
            personColumn: l10n.attendanceColumnPerson,
            recordColumn: l10n.attendanceColumnRecord,
            methodsColumn: l10n.attendanceColumnMethods,
            createdByColumn: l10n.attendanceColumnCreatedBy,
            createdAtColumn: l10n.attendanceColumnCreatedAt,
            correctionsColumn: l10n.attendanceColumnCorrections,
            emptyValue: l10n.eventsEmptyValue,
            noCorrections: l10n.attendanceNoCorrections,
            actionsColumn: attendance.editable
                ? l10n.attendanceColumnActions
                : null,
          ),
          empty: KezinTableMessage(
            title: l10n.attendanceEmptyTitle,
            description: l10n.attendanceEmptyDescription,
          ),
        ),
      ],
    );
  }
}

/// The tab was opened from a dispute case: the corrections are linked to it
/// and the moderator returns to it to reply within its deadline (BRQ-13 S7
/// steps 2 and 5, R1). The link shows only when the moderation module can
/// open the case.
class _CaseBanner extends StatelessWidget {
  const _CaseBanner({required this.caseId});

  final String caseId;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final contract = AdminCaseRouteContract(caseId: caseId);
    final canOpen = context.canOpenAdminRoute(contract);
    return KezinBanner(
      title: l10n.attendanceFromCaseTitle,
      message: l10n.attendanceFromCaseMessage,
      primaryActionLabel: canOpen ? l10n.attendanceReturnToCase : null,
      onPrimaryAction: canOpen ? () => context.openAdminRoute(contract) : null,
    );
  }
}
