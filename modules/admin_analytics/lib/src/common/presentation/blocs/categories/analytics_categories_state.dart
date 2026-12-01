part of 'analytics_categories_bloc.dart';

final class AnalyticsCategoriesState extends Equatable {
  const AnalyticsCategoriesState({
    this.status = const StateStatus.initial(),
    this.categories = const [],
  });

  final StateStatus status;
  final List<AnalyticsCategory> categories;

  /// The name of the category [id], or null when it is not known.
  String? nameOf(String? id) {
    for (final category in categories) {
      if (category.id == id) return category.name;
    }
    return null;
  }

  @override
  List<Object?> get props => [status, categories];
}
