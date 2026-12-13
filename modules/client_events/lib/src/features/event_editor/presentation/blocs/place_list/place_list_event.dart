part of 'place_list_bloc.dart';

@freezed
sealed class PlaceListEvent with _$PlaceListEvent {
  /// Loads (or reloads, after a failure) the places.
  const factory PlaceListEvent.started() = _Started;

  /// Loads the category chips, named in the app language.
  const factory PlaceListEvent.categoriesRequested(String languageCode) =
      _CategoriesRequested;

  /// The interface language changed (BRQ-14 AC2): the places and the
  /// category chips load again in it.
  const factory PlaceListEvent.languageChanged(String languageCode) =
      _LanguageChanged;

  const factory PlaceListEvent.queryChanged(String query) = _QueryChanged;

  /// Narrows the list to a category; null is "All".
  const factory PlaceListEvent.categorySelected(String? categoryId) =
      _CategorySelected;
}
