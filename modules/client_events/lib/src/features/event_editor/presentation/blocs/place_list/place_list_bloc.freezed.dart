// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'place_list_bloc.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format off
T _$identity<T>(T value) => value;
/// @nodoc
mixin _$PlaceListEvent {





@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is PlaceListEvent);
}


@override
int get hashCode => runtimeType.hashCode;

@override
String toString() {
    return 'PlaceListEvent()';
}


}

/// @nodoc
class $PlaceListEventCopyWith<$Res>  {
$PlaceListEventCopyWith(PlaceListEvent _, $Res Function(PlaceListEvent) __);
}



/// @nodoc


class _Started implements PlaceListEvent {
  const _Started();
  






@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _Started);
}


@override
int get hashCode => runtimeType.hashCode;

@override
String toString() {
    return 'PlaceListEvent.started()';
}


}




/// @nodoc


class _CategoriesRequested implements PlaceListEvent {
  const _CategoriesRequested(this.languageCode);
  

 final  String languageCode;

/// Create a copy of PlaceListEvent
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$CategoriesRequestedCopyWith<_CategoriesRequested> get copyWith => __$CategoriesRequestedCopyWithImpl<_CategoriesRequested>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _CategoriesRequested&&(identical(other.languageCode, languageCode) || other.languageCode == languageCode));
}


@override
int get hashCode {
    return Object.hash(runtimeType,languageCode);
}

@override
String toString() {
    return 'PlaceListEvent.categoriesRequested(languageCode: $languageCode)';
}


}

/// @nodoc
abstract mixin class _$CategoriesRequestedCopyWith<$Res> implements $PlaceListEventCopyWith<$Res> {
  factory _$CategoriesRequestedCopyWith(_CategoriesRequested value, $Res Function(_CategoriesRequested) _then) = __$CategoriesRequestedCopyWithImpl;
@useResult
$Res call({
 String languageCode
});




}
/// @nodoc
class __$CategoriesRequestedCopyWithImpl<$Res>
    implements _$CategoriesRequestedCopyWith<$Res> {
  __$CategoriesRequestedCopyWithImpl(this._self, this._then);

  final _CategoriesRequested _self;
  final $Res Function(_CategoriesRequested) _then;

/// Create a copy of PlaceListEvent
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') $Res call({Object? languageCode = null,}) {
  return _then(_CategoriesRequested(
null == languageCode ? _self.languageCode : languageCode // ignore: cast_nullable_to_non_nullable
as String,
  ));
}


}

/// @nodoc


class _LanguageChanged implements PlaceListEvent {
  const _LanguageChanged(this.languageCode);
  

 final  String languageCode;

/// Create a copy of PlaceListEvent
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$LanguageChangedCopyWith<_LanguageChanged> get copyWith => __$LanguageChangedCopyWithImpl<_LanguageChanged>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _LanguageChanged&&(identical(other.languageCode, languageCode) || other.languageCode == languageCode));
}


@override
int get hashCode {
    return Object.hash(runtimeType,languageCode);
}

@override
String toString() {
    return 'PlaceListEvent.languageChanged(languageCode: $languageCode)';
}


}

/// @nodoc
abstract mixin class _$LanguageChangedCopyWith<$Res> implements $PlaceListEventCopyWith<$Res> {
  factory _$LanguageChangedCopyWith(_LanguageChanged value, $Res Function(_LanguageChanged) _then) = __$LanguageChangedCopyWithImpl;
@useResult
$Res call({
 String languageCode
});




}
/// @nodoc
class __$LanguageChangedCopyWithImpl<$Res>
    implements _$LanguageChangedCopyWith<$Res> {
  __$LanguageChangedCopyWithImpl(this._self, this._then);

  final _LanguageChanged _self;
  final $Res Function(_LanguageChanged) _then;

/// Create a copy of PlaceListEvent
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') $Res call({Object? languageCode = null,}) {
  return _then(_LanguageChanged(
null == languageCode ? _self.languageCode : languageCode // ignore: cast_nullable_to_non_nullable
as String,
  ));
}


}

/// @nodoc


class _QueryChanged implements PlaceListEvent {
  const _QueryChanged(this.query);
  

 final  String query;

/// Create a copy of PlaceListEvent
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$QueryChangedCopyWith<_QueryChanged> get copyWith => __$QueryChangedCopyWithImpl<_QueryChanged>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _QueryChanged&&(identical(other.query, query) || other.query == query));
}


@override
int get hashCode {
    return Object.hash(runtimeType,query);
}

@override
String toString() {
    return 'PlaceListEvent.queryChanged(query: $query)';
}


}

/// @nodoc
abstract mixin class _$QueryChangedCopyWith<$Res> implements $PlaceListEventCopyWith<$Res> {
  factory _$QueryChangedCopyWith(_QueryChanged value, $Res Function(_QueryChanged) _then) = __$QueryChangedCopyWithImpl;
@useResult
$Res call({
 String query
});




}
/// @nodoc
class __$QueryChangedCopyWithImpl<$Res>
    implements _$QueryChangedCopyWith<$Res> {
  __$QueryChangedCopyWithImpl(this._self, this._then);

  final _QueryChanged _self;
  final $Res Function(_QueryChanged) _then;

/// Create a copy of PlaceListEvent
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') $Res call({Object? query = null,}) {
  return _then(_QueryChanged(
null == query ? _self.query : query // ignore: cast_nullable_to_non_nullable
as String,
  ));
}


}

/// @nodoc


class _CategorySelected implements PlaceListEvent {
  const _CategorySelected(this.categoryId);
  

 final  String? categoryId;

/// Create a copy of PlaceListEvent
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$CategorySelectedCopyWith<_CategorySelected> get copyWith => __$CategorySelectedCopyWithImpl<_CategorySelected>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _CategorySelected&&(identical(other.categoryId, categoryId) || other.categoryId == categoryId));
}


@override
int get hashCode {
    return Object.hash(runtimeType,categoryId);
}

@override
String toString() {
    return 'PlaceListEvent.categorySelected(categoryId: $categoryId)';
}


}

/// @nodoc
abstract mixin class _$CategorySelectedCopyWith<$Res> implements $PlaceListEventCopyWith<$Res> {
  factory _$CategorySelectedCopyWith(_CategorySelected value, $Res Function(_CategorySelected) _then) = __$CategorySelectedCopyWithImpl;
@useResult
$Res call({
 String? categoryId
});




}
/// @nodoc
class __$CategorySelectedCopyWithImpl<$Res>
    implements _$CategorySelectedCopyWith<$Res> {
  __$CategorySelectedCopyWithImpl(this._self, this._then);

  final _CategorySelected _self;
  final $Res Function(_CategorySelected) _then;

/// Create a copy of PlaceListEvent
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') $Res call({Object? categoryId = freezed,}) {
  return _then(_CategorySelected(
freezed == categoryId ? _self.categoryId : categoryId // ignore: cast_nullable_to_non_nullable
as String?,
  ));
}


}

/// @nodoc
mixin _$PlaceListState {

 StateStatus get status; List<PlaceSummary> get places; String get query;/// The [places] answer a name search, so they are shown as one list.
 bool get isSearchResult;/// The categories to filter by; empty until they load or when they fail.
 List<CatalogCategory> get categories;/// The category that narrows the list (BRQ-04 S7.1); null is "All".
 String? get categoryId;
/// Create a copy of PlaceListState
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$PlaceListStateCopyWith<PlaceListState> get copyWith => _$PlaceListStateCopyWithImpl<PlaceListState>(this as PlaceListState, _$identity);



@override
bool operator ==(Object other) {
  final _this = this as PlaceListState;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is PlaceListState&&(identical(other.status, _this.status) || other.status == _this.status)&&const DeepCollectionEquality().equals(other.places, _this.places)&&(identical(other.query, _this.query) || other.query == _this.query)&&(identical(other.isSearchResult, _this.isSearchResult) || other.isSearchResult == _this.isSearchResult)&&const DeepCollectionEquality().equals(other.categories, _this.categories)&&(identical(other.categoryId, _this.categoryId) || other.categoryId == _this.categoryId));
}


@override
int get hashCode {
  final _this = this as PlaceListState;
  return Object.hash(runtimeType,_this.status,const DeepCollectionEquality().hash(_this.places),_this.query,_this.isSearchResult,const DeepCollectionEquality().hash(_this.categories),_this.categoryId);
}

@override
String toString() {
  final _this = this as PlaceListState;
  return 'PlaceListState(status: ${_this.status}, places: ${_this.places}, query: ${_this.query}, isSearchResult: ${_this.isSearchResult}, categories: ${_this.categories}, categoryId: ${_this.categoryId})';
}


}

/// @nodoc
abstract mixin class $PlaceListStateCopyWith<$Res>  {
  factory $PlaceListStateCopyWith(PlaceListState value, $Res Function(PlaceListState) _then) = _$PlaceListStateCopyWithImpl;
@useResult
$Res call({
 StateStatus status, List<PlaceSummary> places, String query, bool isSearchResult, List<CatalogCategory> categories, String? categoryId
});


$StateStatusCopyWith<$Res> get status;

}
/// @nodoc
class _$PlaceListStateCopyWithImpl<$Res>
    implements $PlaceListStateCopyWith<$Res> {
  _$PlaceListStateCopyWithImpl(this._self, this._then);

  final PlaceListState _self;
  final $Res Function(PlaceListState) _then;

/// Create a copy of PlaceListState
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? status = null,Object? places = null,Object? query = null,Object? isSearchResult = null,Object? categories = null,Object? categoryId = freezed,}) {
  return _then(PlaceListState(
status: null == status ? _self.status : status // ignore: cast_nullable_to_non_nullable
as StateStatus,places: null == places ? _self.places : places // ignore: cast_nullable_to_non_nullable
as List<PlaceSummary>,query: null == query ? _self.query : query // ignore: cast_nullable_to_non_nullable
as String,isSearchResult: null == isSearchResult ? _self.isSearchResult : isSearchResult // ignore: cast_nullable_to_non_nullable
as bool,categories: null == categories ? _self.categories : categories // ignore: cast_nullable_to_non_nullable
as List<CatalogCategory>,categoryId: freezed == categoryId ? _self.categoryId : categoryId // ignore: cast_nullable_to_non_nullable
as String?,
  ));
}
/// Create a copy of PlaceListState
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$StateStatusCopyWith<$Res> get status {
  
  return $StateStatusCopyWith<$Res>(_self.status, (value) {
    return _then(_self.copyWith(status: value));
  });
}
}



/// @nodoc


class _PlaceListState implements PlaceListState {
  const _PlaceListState({this.status = const StateStatus.initial(),  List<PlaceSummary> places = const <PlaceSummary>[], this.query = '', this.isSearchResult = false,  List<CatalogCategory> categories = const <CatalogCategory>[], this.categoryId}): _places = places,_categories = categories;
  

@override@JsonKey() final  StateStatus status;
 final  List<PlaceSummary> _places;
@override@JsonKey() List<PlaceSummary> get places {
  if (_places is EqualUnmodifiableListView) return _places;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_places);
}

@override@JsonKey() final  String query;
/// The [places] answer a name search, so they are shown as one list.
@override@JsonKey() final  bool isSearchResult;
/// The categories to filter by; empty until they load or when they fail.
 final  List<CatalogCategory> _categories;
/// The categories to filter by; empty until they load or when they fail.
@override@JsonKey() List<CatalogCategory> get categories {
  if (_categories is EqualUnmodifiableListView) return _categories;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_categories);
}

/// The category that narrows the list (BRQ-04 S7.1); null is "All".
@override final  String? categoryId;

/// Create a copy of PlaceListState
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$PlaceListStateCopyWith<_PlaceListState> get copyWith => __$PlaceListStateCopyWithImpl<_PlaceListState>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _PlaceListState&&(identical(other.status, status) || other.status == status)&&const DeepCollectionEquality().equals(other.places, _places)&&(identical(other.query, query) || other.query == query)&&(identical(other.isSearchResult, isSearchResult) || other.isSearchResult == isSearchResult)&&const DeepCollectionEquality().equals(other.categories, _categories)&&(identical(other.categoryId, categoryId) || other.categoryId == categoryId));
}


@override
int get hashCode {
    return Object.hash(runtimeType,status,const DeepCollectionEquality().hash(_places),query,isSearchResult,const DeepCollectionEquality().hash(_categories),categoryId);
}

@override
String toString() {
    return 'PlaceListState(status: $status, places: $places, query: $query, isSearchResult: $isSearchResult, categories: $categories, categoryId: $categoryId)';
}


}

/// @nodoc
abstract mixin class _$PlaceListStateCopyWith<$Res> implements $PlaceListStateCopyWith<$Res> {
  factory _$PlaceListStateCopyWith(_PlaceListState value, $Res Function(_PlaceListState) _then) = __$PlaceListStateCopyWithImpl;
@override @useResult
$Res call({
 StateStatus status, List<PlaceSummary> places, String query, bool isSearchResult, List<CatalogCategory> categories, String? categoryId
});


@override $StateStatusCopyWith<$Res> get status;

}
/// @nodoc
class __$PlaceListStateCopyWithImpl<$Res>
    implements _$PlaceListStateCopyWith<$Res> {
  __$PlaceListStateCopyWithImpl(this._self, this._then);

  final _PlaceListState _self;
  final $Res Function(_PlaceListState) _then;

/// Create a copy of PlaceListState
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? status = null,Object? places = null,Object? query = null,Object? isSearchResult = null,Object? categories = null,Object? categoryId = freezed,}) {
  return _then(_PlaceListState(
status: null == status ? _self.status : status // ignore: cast_nullable_to_non_nullable
as StateStatus,places: null == places ? _self._places : places // ignore: cast_nullable_to_non_nullable
as List<PlaceSummary>,query: null == query ? _self.query : query // ignore: cast_nullable_to_non_nullable
as String,isSearchResult: null == isSearchResult ? _self.isSearchResult : isSearchResult // ignore: cast_nullable_to_non_nullable
as bool,categories: null == categories ? _self._categories : categories // ignore: cast_nullable_to_non_nullable
as List<CatalogCategory>,categoryId: freezed == categoryId ? _self.categoryId : categoryId // ignore: cast_nullable_to_non_nullable
as String?,
  ));
}

/// Create a copy of PlaceListState
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$StateStatusCopyWith<$Res> get status {
  
  return $StateStatusCopyWith<$Res>(_self.status, (value) {
    return _then(_self.copyWith(status: value));
  });
}
}

// dart format on
