import 'package:admin_compliance/src/features/server_config/domain/entities/server_parameter.dart';
import 'package:core/core.dart';

abstract interface class ServerConfigRepository {
  /// `admin_app_configs_list_parameters`, by key.
  FutureEither<ParameterPage> listParameters({
    required int page,
    int limit = ServerConfigRules.pageSize,
  });

  /// `admin_app_configs_update_parameter`.
  FutureEither<ServerParameter> updateParameter(ParameterEdit edit);

  /// `admin_app_configs_list_calendar_days`, by day.
  FutureEither<CalendarPage> listCalendarDays({
    required int page,
    int limit = ServerConfigRules.pageSize,
  });

  /// `admin_app_configs_update_calendar_day`.
  FutureEither<CalendarDay> updateCalendarDay(CalendarDayEdit edit);
}
