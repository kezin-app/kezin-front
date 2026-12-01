import 'package:admin_api/admin_api.dart' as api;
import 'package:admin_compliance/src/features/server_config/domain/entities/server_parameter.dart';

extension ServerParameterMapper on api.AdminAppParameter {
  ServerParameter toEntity() => ServerParameter(
    key: key,
    type: valueType == api.AdminAppParameterValueType.bool2
        ? ParameterType.boolean
        : ParameterType.integer,
    boolValue: boolValue,
    intValue: intValue,
    description: description,
    updatedAt: updatedAt,
  );
}

extension ParameterPageMapper on api.AdminAppParameterPageResponse {
  ParameterPage toEntity() => ParameterPage(
    items: [for (final item in items) item.toEntity()],
    page: pagination.page,
    totalPages: pagination.totalPages < 1 ? 1 : pagination.totalPages,
    totalItems: pagination.totalItems,
  );
}

/// The date of a server `date` (`2026-12-16`) without a time, or null when it
/// does not parse.
DateTime? calendarDateOf(String value) {
  final parsed = DateTime.tryParse(value);
  return parsed == null
      ? null
      : DateTime(parsed.year, parsed.month, parsed.day);
}

/// The server `date` of [day], `yyyy-MM-dd`.
String calendarDateText(DateTime day) =>
    '${day.year.toString().padLeft(4, '0')}-'
    '${day.month.toString().padLeft(2, '0')}-'
    '${day.day.toString().padLeft(2, '0')}';

extension CalendarDayMapper on api.AdminAppCalendarDay {
  /// Null for a day the server sent that is not a date.
  CalendarDay? toEntity() {
    final date = calendarDateOf(day);
    if (date == null) return null;
    return CalendarDay(
      day: date,
      isWorkingDay: isWorkingDay,
      note: note,
      updatedAt: updatedAt,
    );
  }
}

extension CalendarPageMapper on api.AdminAppCalendarDayPageResponse {
  CalendarPage toEntity() => CalendarPage(
    items: [for (final item in items) ?item.toEntity()],
    page: pagination.page,
    totalPages: pagination.totalPages < 1 ? 1 : pagination.totalPages,
    totalItems: pagination.totalItems,
  );
}
