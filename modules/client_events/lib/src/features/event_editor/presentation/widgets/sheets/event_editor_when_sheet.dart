import 'dart:async';

import 'package:client_events/src/common/presentation/extensions/client_events_context_x.dart';
import 'package:client_events/src/common/time/almaty_wall_time.dart';
import 'package:client_events/src/features/event_editor/domain/entities/event_editor_block.dart';
import 'package:client_events/src/features/event_editor/domain/entities/event_schedule.dart';
import 'package:client_events/src/features/event_editor/domain/entities/place_summary.dart';
import 'package:client_events/src/features/event_editor/domain/rules/event_schedule_rules.dart';
import 'package:client_events/src/features/event_editor/presentation/blocs/event_editor/event_editor_bloc.dart';
import 'package:client_events/src/features/event_editor/presentation/blocs/event_schedule/event_schedule_bloc.dart';
import 'package:client_events/src/features/event_editor/presentation/blocs/place_hours/place_hours_bloc.dart';
import 'package:client_events/src/features/event_editor/presentation/helpers/event_editor_place_warning.dart';
import 'package:client_events/src/features/event_editor/presentation/helpers/event_editor_texts.dart';
import 'package:client_events/src/features/event_editor/presentation/widgets/sheets/event_editor_sheet_frame.dart';
import 'package:design_system/design_system.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared/shared.dart';

/// «Когда» (Figma `Editor/Sheet/When`, BRQ-04 R2, R18, R19): the start and
/// the end, each a date typed as ДД.ММ and a time typed as ЧЧ:ММ on the
/// numeric keyboard. The focus moves on by itself, date → time → end date →
/// end time; the calendar and clock icons open the pickers above the sheet.
/// The sheet's own bloc holds the values while they are typed; complete
/// instants go to the Draft at once.
class EventEditorWhenSheet extends StatefulWidget {
  const EventEditorWhenSheet({super.key});

  @override
  State<EventEditorWhenSheet> createState() => _EventEditorWhenSheetState();
}

class _EventEditorWhenSheetState extends State<EventEditorWhenSheet> {
  late final EventScheduleBloc _schedule;
  final FocusNode _startDate = FocusNode();
  final FocusNode _startTime = FocusNode();
  final FocusNode _endDate = FocusNode();
  final FocusNode _endTime = FocusNode();

  /// The sheet has read the Draft's instants.
  bool _opened = false;

  @override
  void initState() {
    super.initState();
    final draft = context.read<EventEditorBloc>().state.draft;
    _schedule = context.di<EventScheduleBloc>()
      ..add(
        EventScheduleEvent.changed(
          ScheduleLoaded(startAt: draft.startAt, endAt: draft.endAt),
        ),
      );
  }

  @override
  void dispose() {
    unawaited(_schedule.close());
    _startDate.dispose();
    _startTime.dispose();
    _endDate.dispose();
    _endTime.dispose();
    super.dispose();
  }

  void _change(EventScheduleChange change) =>
      _schedule.add(EventScheduleEvent.changed(change));

  /// Complete instants replace the Draft's; an incomplete side clears its
  /// instant, so the page never shows a time the sheet no longer holds.
  void _toDraft(EventSchedule schedule) {
    final bloc = context.read<EventEditorBloc>();
    final draft = bloc.state.draft;
    if (draft.startAt == schedule.startAt && draft.endAt == schedule.endAt) {
      return;
    }
    bloc.add(
      EventEditorEvent.changed(
        draft.copyWith(startAt: schedule.startAt, endAt: schedule.endAt),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final editor = context.watch<EventEditorBloc>().state;
    final checked =
        editor.showAllIssues ||
        editor.checkedBlocks.contains(EventEditorBlock.when);
    return BlocProvider.value(
      value: _schedule,
      child: BlocConsumer<EventScheduleBloc, EventScheduleState>(
        listenWhen: (previous, current) =>
            current.ready &&
            (!previous.ready ||
                previous.schedule.startAt != current.schedule.startAt ||
                previous.schedule.endAt != current.schedule.endAt),
        listener: (context, state) {
          // An empty sheet opens ready to type (Figma «Пусто»).
          if (!_opened) {
            _opened = true;
            if (state.schedule.startDate == null) _startDate.requestFocus();
          }
          _toDraft(state.schedule);
        },
        builder: (context, state) {
          final schedule = state.schedule;
          final startDate = schedule.startDate;
          final endDate = schedule.endDate;
          final missing = checked ? l10n.eventEditorErrorWhen : null;
          return EventEditorSheetFrame(
            block: EventEditorBlock.when,
            title: l10n.eventEditorSectionWhen,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              spacing: KezinSpacing.spacing24,
              children: [
                EventEditorWhenRow(
                  label: l10n.eventEditorStart,
                  date: startDate,
                  time: schedule.startTime,
                  dateFocus: _startDate,
                  timeFocus: _startTime,
                  dateHelper: startDate == null
                      ? l10n.eventEditorDateExample
                      : schedule.startIsToday
                      ? l10n.eventEditorToday(
                          editorTodayDate(context, startDate),
                        )
                      : editorLongDate(context, startDate),
                  dateError: startDate == null ? missing : null,
                  timeError: schedule.startPassed
                      ? l10n.eventEditorErrorStartInPast
                      : schedule.startTime == null && startDate != null
                      ? missing
                      : null,
                  timePickerTitle: l10n.eventEditorStartTime,
                  onDateTyped: (typed) => _change(
                    ScheduleDateTyped(
                      end: false,
                      day: typed?.day,
                      month: typed?.month,
                    ),
                  ),
                  onDatePicked: (date) =>
                      _change(ScheduleDatePicked(end: false, date: date)),
                  onTime: (time) =>
                      _change(ScheduleTimeSet(end: false, time: time)),
                  onDateCompleted: _startTime.requestFocus,
                  onTimeCompleted: _endDate.requestFocus,
                ),
                EventEditorWhenRow(
                  label: l10n.eventEditorEnd,
                  date: endDate,
                  time: schedule.endTime,
                  dateFocus: _endDate,
                  timeFocus: _endTime,
                  dateHelper: endDate == null
                      ? l10n.eventEditorEndAfterStart
                      : schedule.endSameDay
                      ? l10n.eventEditorSameDay
                      : editorLongDate(context, endDate),
                  dateError: endDate == null && schedule.startAt != null
                      ? missing
                      : null,
                  timeError: schedule.endNotAfterStart
                      ? l10n.eventEditorErrorEndBeforeStart
                      : schedule.endTime == null && endDate != null
                      ? missing
                      : null,
                  timePickerTitle: l10n.eventEditorEndTime,
                  onDateTyped: (typed) => _change(
                    ScheduleDateTyped(
                      end: true,
                      day: typed?.day,
                      month: typed?.month,
                    ),
                  ),
                  onDatePicked: (date) =>
                      _change(ScheduleDatePicked(end: true, date: date)),
                  onTime: (time) =>
                      _change(ScheduleTimeSet(end: true, time: time)),
                  onDateCompleted: _endTime.requestFocus,
                  onTimeCompleted: _endTime.unfocus,
                ),
                if (schedule.startsWithinHour)
                  KezinBanner(
                    title: l10n.eventEditorSoonTitle,
                    message: l10n.eventEditorSoonMessage,
                    tone: KezinBannerTone.warning,
                  ),
                const EventEditorPlaceClosedBanner(),
                EventEditorSheetNote(l10n.eventEditorWhenCaption),
              ],
            ),
          );
        },
      ),
    );
  }
}

/// «Начало» or «Конец»: the date and the time side by side.
class EventEditorWhenRow extends StatelessWidget {
  const EventEditorWhenRow({
    required this.label,
    required this.date,
    required this.time,
    required this.dateFocus,
    required this.timeFocus,
    required this.dateHelper,
    required this.timePickerTitle,
    required this.onDateTyped,
    required this.onDatePicked,
    required this.onTime,
    required this.onDateCompleted,
    required this.onTimeCompleted,
    this.dateError,
    this.timeError,
    super.key,
  });

  /// The times the picker offers at a tap.
  static const List<TimeOfDay> quickTimes = [
    TimeOfDay(hour: 9, minute: 0),
    TimeOfDay(hour: 12, minute: 0),
    TimeOfDay(hour: 18, minute: 30),
    TimeOfDay(hour: 20, minute: 0),
  ];

  final String label;
  final DateTime? date;
  final DraftClock? time;
  final FocusNode dateFocus;
  final FocusNode timeFocus;
  final String dateHelper;
  final String? dateError;
  final String? timeError;
  final String timePickerTitle;
  final ValueChanged<KezinDayMonth?> onDateTyped;
  final ValueChanged<DateTime> onDatePicked;
  final ValueChanged<DraftClock?> onTime;
  final VoidCallback onDateCompleted;
  final VoidCallback onTimeCompleted;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final now = almatyWallTime(DateTime.now());
    final today = DateTime(now.year, now.month, now.day);
    final time = this.time;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: KezinSpacing.spacing8,
      children: [
        EventEditorSheetLabel(label),
        Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          spacing: KezinSpacing.spacing12,
          children: [
            Expanded(
              child: KezinDateField(
                label: l10n.eventEditorDateLabel,
                value: date,
                inputMode: KezinFieldInputMode.editable,
                masked: true,
                required: true,
                focusNode: dateFocus,
                firstDate: today,
                lastDate: today.add(
                  const Duration(days: EventScheduleRules.horizonDays),
                ),
                currentDate: today,
                pickerTitle: l10n.eventEditorDatePickerTitle,
                confirmLabel: l10n.eventEditorDatePickerConfirm,
                placeholder: l10n.eventEditorDatePlaceholder,
                helperText: dateHelper,
                errorText: dateError,
                useRootNavigator: true,
                onDayMonthChanged: onDateTyped,
                onChanged: (picked) {
                  if (picked != null) onDatePicked(picked);
                },
                onCompleted: onDateCompleted,
              ),
            ),
            Expanded(
              child: KezinTimeField(
                label: l10n.eventEditorTimeLabel,
                value: time == null
                    ? null
                    : TimeOfDay(hour: time.hour, minute: time.minute),
                inputMode: KezinFieldInputMode.editable,
                masked: true,
                required: true,
                focusNode: timeFocus,
                pickerTitle: timePickerTitle,
                confirmLabel: l10n.eventEditorDone,
                timezoneLabel: l10n.eventEditorTimezone,
                quickTimes: quickTimes,
                placeholder: l10n.eventEditorTimePlaceholder,
                errorText: timeError,
                useRootNavigator: true,
                onChanged: (value) => onTime(
                  value == null ? null : DraftClock(value.hour, value.minute),
                ),
                onCompleted: onTimeCompleted,
              ),
            ),
          ],
        ),
      ],
    );
  }
}

/// «Место закрыто в это время» (BRQ-04 A19, AC17): the chosen catalog place
/// is closed at the event time. A warning with the hours; publishing stays
/// allowed. On an event being edited at the same place it reads «Часы места
/// изменились» (A20).
class EventEditorPlaceClosedBanner extends StatelessWidget {
  const EventEditorPlaceClosedBanner({super.key});

  @override
  Widget build(BuildContext context) {
    final closed = context.select<PlaceHoursBloc, PlaceSummary?>(
      (bloc) => bloc.state.closedPlace,
    );
    final editor = context.watch<EventEditorBloc>().state;
    final startAt = editor.draft.startAt;
    if (closed == null ||
        startAt == null ||
        closed.id != editor.draft.location?.placeId) {
      return const SizedBox.shrink();
    }
    final original = editor.original;
    final warning = placeClosedWarning(
      context,
      place: closed,
      startAt: startAt,
      hoursChanged:
          original != null &&
          original.location?.placeId == closed.id &&
          original.startAt == startAt,
    );
    return KezinBanner(
      title: warning.title,
      message: warning.message,
      tone: KezinBannerTone.warning,
    );
  }
}
