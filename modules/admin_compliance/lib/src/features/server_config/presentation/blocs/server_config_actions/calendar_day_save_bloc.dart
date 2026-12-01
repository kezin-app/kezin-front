import 'package:admin_compliance/src/common/presentation/blocs/submit/submit_bloc.dart';
import 'package:admin_compliance/src/features/server_config/domain/entities/server_parameter.dart';
import 'package:admin_compliance/src/features/server_config/domain/usecases/update_calendar_day_use_case.dart';
import 'package:injectable/injectable.dart';

/// Marks a day as working or non-working (BRQ-13 R2).
@injectable
class CalendarDaySaveBloc extends SubmitBloc<CalendarDayEdit, CalendarDay> {
  CalendarDaySaveBloc(UpdateCalendarDayUseCase super.useCase);
}
