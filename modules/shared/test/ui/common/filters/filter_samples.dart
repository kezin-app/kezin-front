import 'package:material_ui/material_ui.dart';
import 'package:shared/shared.dart';
import 'package:shared/ui_desktop.dart';

/// Figma copy of `Product/Shared/EventFilterContent` (BRQ-03 S3 groups).
const cityOptions = [
  KezinFilterOption(id: 'almaty', label: 'Алматы'),
  KezinFilterOption(id: 'astana', label: 'Астана'),
];
const interestOptions = [
  KezinFilterOption(id: 'run', label: 'Бег'),
  KezinFilterOption(id: 'hike', label: 'Походы'),
  KezinFilterOption(id: 'board', label: 'Настолки'),
  KezinFilterOption(id: 'yoga', label: 'Йога'),
  KezinFilterOption(id: 'photo', label: 'Фото'),
];
const dateOptions = [
  KezinFilterOption(id: 'today', label: 'Сегодня'),
  KezinFilterOption(id: 'tomorrow', label: 'Завтра'),
  KezinFilterOption(id: 'weekend', label: 'Выходные'),
  KezinFilterOption(id: 'range', label: 'Свои даты'),
];
const languageOptions = [
  KezinFilterOption(id: 'kk', label: 'Қазақша'),
  KezinFilterOption(id: 'ru', label: 'Русский'),
  KezinFilterOption(id: 'en', label: 'English'),
];
const statusOptions = [
  KezinFilterOption(id: 'all', label: 'Все статусы'),
  KezinFilterOption(id: 'active', label: 'Активные'),
  KezinFilterOption(id: 'blocked', label: 'Заблокированные'),
];

/// The event filters with Figma copy; every change is recorded in [log].
KezinEventFilterContent eventFilters({
  List<String>? log,
  String? selectedCityId = 'almaty',
  Set<String> selectedInterestIds = const {'hike'},
  String? selectedDateId = 'today',
  Set<String> selectedLanguageIds = const {'ru'},
  bool freeSeatsOnly = false,
  String? languageHelper = 'Можно выбрать несколько',
  String? freeSeatsDescription = 'Скроем встречи без свободных мест',
  List<KezinFilterOption> cities = cityOptions,
  List<KezinFilterOption> interests = interestOptions,
  List<KezinFilterOption> languages = languageOptions,
}) => KezinEventFilterContent(
  cityTitle: 'Город',
  cityOptions: cities,
  selectedCityId: selectedCityId,
  onCityChanged: (id) => log?.add('city $id'),
  interestsTitle: 'Интересы',
  interestOptions: interests,
  selectedInterestIds: selectedInterestIds,
  onInterestChanged: (id, selected) => log?.add('interest $id $selected'),
  dateTitle: 'Когда',
  dateOptions: dateOptions,
  selectedDateId: selectedDateId,
  onDateChanged: (id) => log?.add('date $id'),
  customDateId: 'range',
  onCustomDateTap: () => log?.add('custom dates'),
  languageTitle: 'Язык встречи',
  languageHelper: languageHelper,
  languageOptions: languages,
  selectedLanguageIds: selectedLanguageIds,
  onLanguageChanged: (id, selected) => log?.add('language $id $selected'),
  freeSeatsTitle: 'Места',
  freeSeatsLabel: 'Только встречи, где есть места',
  freeSeatsDescription: freeSeatsDescription,
  freeSeatsOnly: freeSeatsOnly,
  onFreeSeatsChanged: (value) => log?.add('seats $value'),
);

/// The admin status filter; changes are recorded in [log].
KezinAdminUserFilterContent statusFilter({
  List<String>? log,
  String selected = 'all',
}) => KezinAdminUserFilterContent(
  statusTitle: 'Статус участника',
  statusOptions: statusOptions,
  selectedStatusId: selected,
  onStatusChanged: (id) => log?.add('status $id'),
);

/// Gives a panel the height of a sheet or a side panel.
Widget bounded(Widget child, {double height = 720}) =>
    SizedBox(height: height, child: child);
