import 'package:admin_analytics/src/features/metrics/domain/entities/metrics_overview.dart';
import 'package:admin_analytics/src/features/metrics/domain/usecases/export_metrics_use_case.dart';
import 'package:core/core.dart';
import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:injectable/injectable.dart';

part 'metrics_export_event.dart';
part 'metrics_export_state.dart';

/// Exports a block of the metrics as CSV (BRQ-13 S8 step 5). One export at a
/// time: the button of the block shows its loading state and ignores taps.
@injectable
class MetricsExportBloc extends Bloc<MetricsExportEvent, MetricsExportState> {
  MetricsExportBloc(this._exportMetricsUseCase)
    : super(const MetricsExportState()) {
    on<MetricsExportRequestedEvent>(_export);
  }

  final ExportMetricsUseCase _exportMetricsUseCase;

  Future<void> _export(
    MetricsExportRequestedEvent event,
    Emitter<MetricsExportState> emit,
  ) async {
    if (state.status.isLoading) return;
    emit(
      MetricsExportState(
        status: const StateStatus.loading(),
        block: event.request.block,
      ),
    );
    final result = await _exportMetricsUseCase(event.request);
    if (emit.isDone) return;
    result.fold(
      (failure) => emit(
        MetricsExportState(
          status: StateStatus.error(failure),
          block: event.request.block,
        ),
      ),
      (_) => emit(
        MetricsExportState(
          status: const StateStatus.success(),
          block: event.request.block,
        ),
      ),
    );
  }
}
