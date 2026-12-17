import 'package:admin_places/src/common/presentation/extensions/admin_places_context_x.dart';
import 'package:admin_places/src/features/place_form/presentation/controllers/place_form_controller.dart';
import 'package:admin_places/src/features/place_form/presentation/widgets/place_form_grid.dart';
import 'package:admin_places/src/features/place_form/presentation/widgets/place_text_trio.dart';
import 'package:design_system/design_system.dart';
import 'package:material_ui/material_ui.dart';

/// The access rules of a nature place: the season, the entry and whether a
/// pass is required (BRQ-13 S6 step 1; BRQ-04 4.7).
class PlaceAccessEditor extends StatelessWidget {
  const PlaceAccessEditor({
    required this.controller,
    required this.availability,
    super.key,
    this.seasonError,
    this.entryError,
  });

  final PlaceFormController controller;
  final DsFieldAvailability availability;
  final String? seasonError;
  final String? entryError;

  /// The leap year the season dates are picked in: they are a day of the
  /// year (`MM-DD`), not a calendar date.
  static const _year = 2000;

  static DateTime? _parse(String? monthDay) {
    if (monthDay == null) return null;
    final parts = monthDay.split('-');
    if (parts.length != 2) return null;
    final month = int.tryParse(parts[0]);
    final day = int.tryParse(parts[1]);
    if (month == null || day == null) return null;
    return DateTime(_year, month, day);
  }

  static String? _format(DsDayMonth? day) => day == null
      ? null
      : '${day.month.toString().padLeft(2, '0')}-'
            '${day.day.toString().padLeft(2, '0')}';

  static DsDayMonth? _dayOf(DateTime? date) =>
      date == null ? null : (day: date.day, month: date.month);

  void _setStart(DsDayMonth? day) =>
      controller.setSeason(start: _format(day), end: controller.seasonEnd);

  void _setEnd(DsDayMonth? day) =>
      controller.setSeason(start: controller.seasonStart, end: _format(day));

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return Semantics(
      container: true,
      explicitChildNodes: true,
      label: l10n.placeFormSectionAccess,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        spacing: DsSpacing.spacing16,
        children: [
          PlaceTextTrio(
            label: l10n.placeFormSeasonText,
            controllers: controller.seasonText,
            maxLength: 2000,
            availability: availability,
            errorText: seasonError,
          ),
          PlaceFormGrid(
            children: [
              DsDateField(
                label: l10n.placeFormSeasonStart,
                value: _parse(controller.seasonStart),
                firstDate: DateTime(_year),
                lastDate: DateTime(_year, 12, 31),
                confirmLabel: l10n.placeFormPickerConfirm,
                availability: availability,
                withYear: false,
                onDayMonthChanged: _setStart,
                onChanged: (value) => _setStart(_dayOf(value)),
              ),
              DsDateField(
                label: l10n.placeFormSeasonEnd,
                value: _parse(controller.seasonEnd),
                firstDate: DateTime(_year),
                lastDate: DateTime(_year, 12, 31),
                confirmLabel: l10n.placeFormPickerConfirm,
                availability: availability,
                withYear: false,
                onDayMonthChanged: _setEnd,
                onChanged: (value) => _setEnd(_dayOf(value)),
              ),
            ],
          ),
          PlaceTextTrio(
            label: l10n.placeFormEntryText,
            controllers: controller.entryText,
            maxLength: 2000,
            availability: availability,
            errorText: entryError,
          ),
          DsCheckbox(
            label: l10n.placeFormPassRequired,
            selection: controller.passRequired
                ? DsCheckboxSelection.checked
                : DsCheckboxSelection.unchecked,
            availability: availability,
            onChanged: (value) => controller.setPassRequired(value: value),
          ),
        ],
      ),
    );
  }
}
