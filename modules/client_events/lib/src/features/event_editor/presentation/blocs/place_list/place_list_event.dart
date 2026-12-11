part of 'place_list_bloc.dart';

@freezed
sealed class PlaceListEvent with _$PlaceListEvent {
  /// Loads (or reloads, after a failure) the places.
  const factory PlaceListEvent.started() = _Started;

  /// Loads the category chips, named in the app language.
  const factory PlaceListEvent.categoriesRequested(String languageCode) =
      _CategoriesRequested;

  const factory PlaceListEvent.queryChanged(String query) = _QueryChanged;

  /// Narrows the list to a category; null is "All".
  const factory PlaceListEvent.categorySelected(String? categoryId) =
      _CategorySelected;
}
