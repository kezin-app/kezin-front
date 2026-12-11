import 'package:design_system/design_system.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared/src/common/presentation/widgets/internal/kezin_choice_chip_wrap.dart';
import 'package:shared/src/common/presentation/widgets/internal/kezin_filter_options_check.dart';
import 'package:shared/src/common/presentation/widgets/kezin_filter_option.dart';
import 'package:shared/src/features/events/presentation/widgets/common/internal/kezin_filter_chip_wrap.dart';

/// `Product/Shared/EventFilterContent`: the feed and search filters of
/// BRQ-03 S3, the content of the mobile filter sheet and of the desktop
/// filter panel.
///
/// A column (gap 24) of `Shared/FilterGroup`s separated by
/// `Shared/Divider`s, the ones people change most first, as in Figma:
/// - Date — one `Shared/Chip/Choice` («Сегодня», «Завтра», «Выходные»,
///   «Свои даты»); a repeated tap on the selected chip does nothing (Reset
///   of the panel clears it; null is "any date"). The own-dates chip
///   ([customDateId]) never selects itself: every tap, also on the
///   selected chip, calls [onCustomDateTap], the screen opens its
///   `KezinDateRangePicker` overlay and, once a range is chosen, selects
///   [customDateId] and puts the range in that option's label (decision
///   F6);
/// - Interests — any number of `Shared/Chip/Filter`s;
/// - Event language — any number of chips with an optional helper («Можно
///   выбрать несколько»);
/// - Has free seats — a `Shared/Switch` with label and description;
/// - City — one city (`Shared/Radio`s; BRQ-03 4.7 `filters.city` is one
///   value and the feed request always carries a city, so there is no
///   "any city" option; null [selectedCityId] is only the initial state
///   before the screen knows the city, decision F5).
///
/// Each chip group is announced as a group named by its title. An empty
/// Interests or Language list hides that group. There is no gender or age
/// filter (BRQ-03 R5, AC4). Every text is the caller's; the screen keeps
/// the values, counts the matches and applies them (BRQ-03 S3 steps 2–3).
/// City and Date need options; ids must be unique per group and selected
/// ids among the options (asserted).
class KezinEventFilterContent extends StatelessWidget {
  const KezinEventFilterContent({
    required this.cityTitle,
    required this.cityOptions,
    required this.selectedCityId,
    required this.onCityChanged,
    required this.interestsTitle,
    required this.interestOptions,
    required this.selectedInterestIds,
    required this.onInterestChanged,
    required this.dateTitle,
    required this.dateOptions,
    required this.selectedDateId,
    required this.onDateChanged,
    required this.languageTitle,
    required this.languageOptions,
    required this.selectedLanguageIds,
    required this.onLanguageChanged,
    required this.freeSeatsTitle,
    required this.freeSeatsLabel,
    required this.freeSeatsOnly,
    required this.onFreeSeatsChanged,
    this.customDateId,
    this.onCustomDateTap,
    this.languageHelper,
    this.freeSeatsDescription,
    super.key,
  }) : assert(
         (customDateId == null) == (onCustomDateTap == null),
         'customDateId and onCustomDateTap go together',
       );

  /// For example «Город».
  final String cityTitle;
  final List<KezinFilterOption> cityOptions;

  /// Null only before the screen knows the city (no "any city", F5).
  final String? selectedCityId;
  final ValueChanged<String> onCityChanged;

  /// For example «Интересы».
  final String interestsTitle;
  final List<KezinFilterOption> interestOptions;
  final Set<String> selectedInterestIds;
  final void Function(String id, bool selected) onInterestChanged;

  /// For example «Когда».
  final String dateTitle;
  final List<KezinFilterOption> dateOptions;

  /// Null is "any date".
  final String? selectedDateId;

  /// The tapped unselected option other than [customDateId].
  final ValueChanged<String> onDateChanged;

  /// The own-dates option among [dateOptions]; with [onCustomDateTap].
  final String? customDateId;

  /// Every tap on the own-dates chip: the screen opens the range picker.
  final VoidCallback? onCustomDateTap;

  /// For example «Язык встречи».
  final String languageTitle;

  /// For example «Можно выбрать несколько»; null or empty hides it.
  final String? languageHelper;
  final List<KezinFilterOption> languageOptions;
  final Set<String> selectedLanguageIds;
  final void Function(String id, bool selected) onLanguageChanged;

  /// For example «Места».
  final String freeSeatsTitle;

  /// For example «Только встречи, где есть места».
  final String freeSeatsLabel;

  /// For example «Скроем встречи без свободных мест»; null or empty hides
  /// it.
  final String? freeSeatsDescription;
  final bool freeSeatsOnly;
  final ValueChanged<bool> onFreeSeatsChanged;

  @override
  Widget build(BuildContext context) {
    final selectedDateId = this.selectedDateId;
    assert(
      kezinCheckFilterOptions('City', cityOptions, [?selectedCityId]) &&
          kezinCheckFilterOptions('Date', dateOptions, [
            ?selectedDateId,
            ?customDateId,
          ]) &&
          (interestOptions.isEmpty ||
              kezinCheckFilterOptions(
                'Interests',
                interestOptions,
                selectedInterestIds,
              )) &&
          (languageOptions.isEmpty ||
              kezinCheckFilterOptions(
                'Language',
                languageOptions,
                selectedLanguageIds,
              )),
      'Filter options are checked inside',
    );
    final languageHelper = this.languageHelper;
    final onCustomDateTap = this.onCustomDateTap;
    final freeSeatsDescription = this.freeSeatsDescription;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      mainAxisSize: MainAxisSize.min,
      spacing: KezinSpacing.spacing24,
      children: [
        KezinFilterGroup(
          title: dateTitle,
          content: KezinChoiceChipWrap(
            semanticLabel: dateTitle,
            options: dateOptions,
            selectedId: selectedDateId,
            onSelected: (id) => id == customDateId && onCustomDateTap != null
                ? onCustomDateTap()
                : onDateChanged(id),
            reselectableId: customDateId,
            onReselected: onCustomDateTap,
          ),
        ),
        const KezinDivider(),
        if (interestOptions.isNotEmpty) ...[
          KezinFilterGroup(
            title: interestsTitle,
            content: KezinFilterChipWrap(
              semanticLabel: interestsTitle,
              options: interestOptions,
              selectedIds: selectedInterestIds,
              onChanged: onInterestChanged,
            ),
          ),
          const KezinDivider(),
        ],
        if (languageOptions.isNotEmpty) ...[
          KezinFilterGroup(
            title: languageTitle,
            helper: languageHelper == null || languageHelper.isEmpty
                ? null
                : languageHelper,
            content: KezinFilterChipWrap(
              semanticLabel: languageTitle,
              options: languageOptions,
              selectedIds: selectedLanguageIds,
              onChanged: onLanguageChanged,
            ),
          ),
          const KezinDivider(),
        ],
        KezinFilterGroup(
          title: freeSeatsTitle,
          content: KezinSwitch(
            selected: freeSeatsOnly,
            onChanged: onFreeSeatsChanged,
            label: freeSeatsLabel,
            description:
                freeSeatsDescription == null || freeSeatsDescription.isEmpty
                ? null
                : freeSeatsDescription,
          ),
        ),
        const KezinDivider(),
        KezinFilterGroup(
          title: cityTitle,
          content: KezinRadioGroup<String>(
            groupValue: selectedCityId,
            onChanged: onCityChanged,
            semanticLabel: cityTitle,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              mainAxisSize: MainAxisSize.min,
              children: [
                for (final option in cityOptions)
                  KezinRadio<String>(value: option.id, label: option.label),
              ],
            ),
          ),
        ),
      ],
    );
  }
}
