import 'dart:async';

import 'package:admin_compliance/src/common/presentation/blocs/submit/submit_bloc.dart';
import 'package:admin_compliance/src/common/presentation/extensions/admin_compliance_context_x.dart';
import 'package:admin_compliance/src/features/server_config/domain/entities/server_parameter.dart';
import 'package:admin_compliance/src/features/server_config/presentation/blocs/server_config_actions/calendar_day_save_bloc.dart';
import 'package:admin_compliance/src/features/server_config/presentation/extensions/server_config_labels_x.dart';
import 'package:core/core.dart';
import 'package:design_system/design_system.dart';
import 'package:design_system/ui_desktop.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared/ui_desktop.dart';

/// The dialog that marks a day as working or non-working (BRQ-13 R2, AC2).
/// It says the change applies to deadlines computed after it. It stays open
/// on a failure and writes the server's message in it; it completes with true
/// when the day is saved. Needs the [CalendarDaySaveBloc] of the screen.
abstract final class CalendarDayDialog {
  /// [day] is the row being changed, or null to mark a new day.
  static Future<bool> show(BuildContext context, {CalendarDay? day}) async {
    final bloc = context.read<CalendarDaySaveBloc>()
      ..add(const SubmitResetEvent());
    final done = await KezinDialog.show<bool>(
      context,
      builder: (_) => BlocProvider.value(
        value: bloc,
        child: CalendarDayDialogContent(day: day),
      ),
    );
    return done ?? false;
  }
}

class CalendarDayDialogContent extends StatefulWidget {
  const CalendarDayDialogContent({this.day, super.key});

  final CalendarDay? day;

  @override
  State<CalendarDayDialogContent> createState() =>
      _CalendarDayDialogContentState();
}

class _CalendarDayDialogContentState extends State<CalendarDayDialogContent> {
  late DateTime? _day = widget.day?.day;
  late bool _working = widget.day?.isWorkingDay ?? false;
  late final _note = TextEditingController(text: widget.day?.note);
  bool _invalid = false;

  @override
  void dispose() {
    _note.dispose();
    super.dispose();
  }

  bool get _badNote =>
      _note.text.trim().length > ServerConfigRules.noteMaxLength;

  /// Leaves the date field first, so a date that was typed and not yet read
  /// (the field reads it when it loses focus) counts.
  Future<void> _submit() async {
    FocusManager.instance.primaryFocus?.unfocus();
    await Future<void>.delayed(Duration.zero);
    if (!mounted) return;
    final day = _day;
    final invalid = day == null || _badNote;
    setState(() => _invalid = invalid);
    if (invalid) return;
    context.read<CalendarDaySaveBloc>().add(
      SubmitRequestedEvent(
        CalendarDayEdit(day: day, isWorkingDay: _working, note: _note.text),
      ),
    );
  }

  bool get _isDirty =>
      _day != widget.day?.day ||
      _working != (widget.day?.isWorkingDay ?? false) ||
      _note.text.trim() != (widget.day?.note ?? '').trim();

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final now = DateTime.now();
    return BlocConsumer<CalendarDaySaveBloc, SubmitState<CalendarDay>>(
      listenWhen: (previous, current) => previous.status != current.status,
      listener: (context, state) {
        if (state.result != null) {
          Navigator.of(context, rootNavigator: true).pop(true);
        }
      },
      builder: (context, state) {
        final busy = state.status.isLoading;
        final failure = state.failure;
        final availability = busy
            ? KezinFieldAvailability.disabled
            : KezinFieldAvailability.enabled;
        return AdminUnsavedGuard(
          isDirty: () => _isDirty,
          child: KezinDialog<bool>(
            onClose: () => AdminUnsavedGuard.leave(context),
            title: l10n.calendarDialogTitle,
            description: l10n.calendarAppliesMessage,
            primaryAction: KezinOverlayAction<bool>(
              label: l10n.calendarSave,
              closes: false,
              enabled: !busy,
              loading: busy,
              onPressed: () => unawaited(_submit()),
            ),
            secondaryAction: KezinOverlayAction<bool>(
              label: l10n.legalCancel,
              enabled: !busy,
              closes: false,
              onPressed: () => AdminUnsavedGuard.leave(context),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              spacing: KezinSpacing.spacing16,
              children: [
                KezinDateField(
                  label: l10n.calendarColumnDay,
                  confirmLabel: l10n.complianceFilterSelect,
                  value: _day,
                  firstDate: DateTime(now.year - 1),
                  lastDate: DateTime(now.year + 5),
                  required: true,
                  errorText: _invalid && _day == null
                      ? l10n.calendarDayError
                      : null,
                  availability: widget.day == null
                      ? availability
                      : KezinFieldAvailability.disabled,
                  onChanged: (day) => setState(() => _day = day),
                ),
                KezinSegmentedControl(
                  semanticLabel: l10n.calendarColumnState,
                  segments: [
                    KezinSegment(label: l10n.calendarNonWorking),
                    KezinSegment(label: l10n.calendarWorking),
                  ],
                  selectedIndex: _working ? 1 : 0,
                  onChanged: (index) => setState(() => _working = index == 1),
                ),
                KezinTextField(
                  label: l10n.calendarColumnNote,
                  controller: _note,
                  maxLength: ServerConfigRules.noteMaxLength,
                  errorText: _invalid && _badNote
                      ? l10n.calendarNoteError
                      : null,
                  availability: availability,
                ),
                if (failure != null)
                  KezinBanner(
                    tone: KezinBannerTone.error,
                    title: l10n.legalErrorTitle,
                    message: failure.serverConfigMessage(l10n),
                  ),
              ],
            ),
          ),
        );
      },
    );
  }
}
