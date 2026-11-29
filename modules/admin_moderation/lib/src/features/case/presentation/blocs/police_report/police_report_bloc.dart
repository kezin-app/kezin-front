import 'package:admin_moderation/src/features/case/domain/entities/police_report.dart';
import 'package:admin_moderation/src/features/case/domain/entities/recorded_police_report.dart';
import 'package:admin_moderation/src/features/case/domain/usecases/record_police_report_use_case.dart';
import 'package:core/core.dart';
import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:injectable/injectable.dart';

part 'police_report_event.dart';
part 'police_report_state.dart';

@injectable
class PoliceReportBloc extends Bloc<PoliceReportEvent, PoliceReportState> {
  PoliceReportBloc(this._recordPoliceReportUseCase)
    : super(const PoliceReportState()) {
    on<PoliceReportSubmittedEvent>(_record);
  }

  final RecordPoliceReportUseCase _recordPoliceReportUseCase;

  Future<void> _record(
    PoliceReportSubmittedEvent event,
    Emitter<PoliceReportState> emit,
  ) async {
    // One request at a time: a second tap while one runs is ignored.
    if (state.status.isLoading) return;
    emit(const PoliceReportState(status: StateStatus.loading()));
    final result = await _recordPoliceReportUseCase(event.request);
    if (emit.isDone) return;
    result.fold(
      (failure) => emit(PoliceReportState(status: StateStatus.error(failure))),
      (recorded) => emit(
        PoliceReportState(
          status: const StateStatus.success(),
          recorded: recorded,
        ),
      ),
    );
  }
}
