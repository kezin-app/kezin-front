import 'package:admin_analytics/src/common/domain/entities/analytics_period.dart';
import 'package:admin_analytics/src/features/user_counts/domain/usecases/export_kz_user_counts_use_case.dart';
import 'package:core/core.dart';
import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:injectable/injectable.dart';

part 'kz_user_counts_export_event.dart';
part 'kz_user_counts_export_state.dart';

/// Exports the daily counts as CSV for a regulator (BRQ-13 S4 step 3). One
/// export at a time: the button shows its loading state and ignores taps.
@injectable
class KzUserCountsExportBloc
    extends Bloc<KzUserCountsExportEvent, KzUserCountsExportState> {
  KzUserCountsExportBloc(this._exportUseCase)
    : super(const KzUserCountsExportState()) {
    on<KzUserCountsExportRequestedEvent>(_export);
  }

  final ExportKzUserCountsUseCase _exportUseCase;

  Future<void> _export(
    KzUserCountsExportRequestedEvent event,
    Emitter<KzUserCountsExportState> emit,
  ) async {
    if (state.status.isLoading) return;
    emit(const KzUserCountsExportState(status: StateStatus.loading()));
    final result = await _exportUseCase(event.period);
    if (emit.isDone) return;
    result.fold(
      (failure) =>
          emit(KzUserCountsExportState(status: StateStatus.error(failure))),
      (_) => emit(
        const KzUserCountsExportState(status: StateStatus.success()),
      ),
    );
  }
}
