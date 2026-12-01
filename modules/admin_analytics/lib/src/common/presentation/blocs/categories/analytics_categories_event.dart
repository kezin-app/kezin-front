part of 'analytics_categories_bloc.dart';

sealed class AnalyticsCategoriesEvent extends Equatable {
  const AnalyticsCategoriesEvent();

  @override
  List<Object?> get props => const [];
}

final class AnalyticsCategoriesStartedEvent extends AnalyticsCategoriesEvent {
  const AnalyticsCategoriesStartedEvent();
}
