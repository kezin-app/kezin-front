import 'package:admin_analytics/src/common/domain/entities/analytics_category.dart';
import 'package:admin_analytics/src/common/domain/usecases/list_analytics_categories_use_case.dart';
import 'package:core/core.dart';
import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:injectable/injectable.dart';

part 'analytics_categories_event.dart';
part 'analytics_categories_state.dart';

/// The categories the metrics and funnel filters offer. A failure leaves
/// the list empty: the category filter then offers nothing, and the figures
/// still load.
@injectable
class AnalyticsCategoriesBloc
    extends Bloc<AnalyticsCategoriesEvent, AnalyticsCategoriesState> {
  AnalyticsCategoriesBloc(this._listCategoriesUseCase)
    : super(const AnalyticsCategoriesState()) {
    on<AnalyticsCategoriesStartedEvent>(_load);
  }

  final ListAnalyticsCategoriesUseCase _listCategoriesUseCase;

  Future<void> _load(
    AnalyticsCategoriesStartedEvent event,
    Emitter<AnalyticsCategoriesState> emit,
  ) async {
    emit(const AnalyticsCategoriesState(status: StateStatus.loading()));
    final result = await _listCategoriesUseCase(const NoParams());
    if (emit.isDone) return;
    result.fold(
      (failure) => emit(
        AnalyticsCategoriesState(status: StateStatus.error(failure)),
      ),
      (categories) => emit(
        AnalyticsCategoriesState(
          status: const StateStatus.success(),
          categories: categories,
        ),
      ),
    );
  }
}
