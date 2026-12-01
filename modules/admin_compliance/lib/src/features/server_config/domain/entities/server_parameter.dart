import 'package:equatable/equatable.dart';

/// The type of a server parameter's value (`AdminAppParameter.value_type`).
enum ParameterType {
  boolean('bool'),
  integer('int');

  const ParameterType(this.value);

  final String value;
}

/// A tunable server parameter (BRQ-04 S1.5, A14; BRQ-13 R3, R4): its keys are
/// seeded by the modules and staff change values only.
final class ServerParameter extends Equatable {
  const ServerParameter({
    required this.key,
    required this.type,
    required this.description,
    required this.updatedAt,
    this.boolValue,
    this.intValue,
  });

  /// For example `events.pilot_pre_review_enabled`.
  final String key;
  final ParameterType type;

  /// The value of a boolean parameter, null for an integer one.
  final bool? boolValue;

  /// The value of an integer parameter, null for a boolean one.
  final int? intValue;
  final String description;
  final DateTime updatedAt;

  @override
  List<Object?> get props => [
    key,
    type,
    boolValue,
    intValue,
    description,
    updatedAt,
  ];
}

/// A change of a parameter: the value of its type and the reason, which the
/// server keeps in the action log (BRQ-13 R6).
final class ParameterEdit extends Equatable {
  const ParameterEdit({
    required this.key,
    required this.type,
    required this.reason,
    this.boolValue,
    this.intValue,
  });

  final String key;
  final ParameterType type;
  final bool? boolValue;
  final int? intValue;
  final String reason;

  @override
  List<Object?> get props => [key, type, boolValue, intValue, reason];
}

/// A page of parameters and whether the role may change them.
final class ParameterPage extends Equatable {
  const ParameterPage({
    required this.items,
    required this.page,
    required this.totalPages,
    required this.totalItems,
    this.canWrite = false,
  });

  final List<ServerParameter> items;

  /// 1-based.
  final int page;
  final int totalPages;
  final int totalItems;

  /// Whether the role changes parameters (super admin and admin).
  final bool canWrite;

  ParameterPage withCanWrite({required bool value}) => ParameterPage(
    items: items,
    page: page,
    totalPages: totalPages,
    totalItems: totalItems,
    canWrite: value,
  );

  @override
  List<Object?> get props => [items, page, totalPages, totalItems, canWrite];
}

/// A day that overrides the Monday to Friday default of the official
/// Kazakhstan calendar: a holiday or a transferred working day (BRQ-13 R2).
final class CalendarDay extends Equatable {
  const CalendarDay({
    required this.day,
    required this.isWorkingDay,
    required this.updatedAt,
    this.note,
  });

  /// The calendar date, without a time.
  final DateTime day;
  final bool isWorkingDay;
  final String? note;
  final DateTime updatedAt;

  @override
  List<Object?> get props => [day, isWorkingDay, note, updatedAt];
}

/// A day marked as working or non-working.
final class CalendarDayEdit extends Equatable {
  const CalendarDayEdit({
    required this.day,
    required this.isWorkingDay,
    this.note,
  });

  final DateTime day;
  final bool isWorkingDay;
  final String? note;

  @override
  List<Object?> get props => [day, isWorkingDay, note];
}

/// A page of calendar days and whether the role may change them.
final class CalendarPage extends Equatable {
  const CalendarPage({
    required this.items,
    required this.page,
    required this.totalPages,
    required this.totalItems,
    this.canWrite = false,
  });

  final List<CalendarDay> items;

  /// 1-based.
  final int page;
  final int totalPages;
  final int totalItems;
  final bool canWrite;

  CalendarPage withCanWrite({required bool value}) => CalendarPage(
    items: items,
    page: page,
    totalPages: totalPages,
    totalItems: totalItems,
    canWrite: value,
  );

  @override
  List<Object?> get props => [items, page, totalPages, totalItems, canWrite];
}

/// The rules of the server configuration forms.
abstract final class ServerConfigRules {
  static const pageSize = 25;
  static const reasonMinLength = 5;
  static const reasonMaxLength = 1000;
  static const noteMaxLength = 200;

  /// The key of the pilot pre-publication review (BRQ-04 A14).
  static const pilotReviewKey = 'events.pilot_pre_review_enabled';
}
