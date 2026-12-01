// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'address_search_bloc.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format off
T _$identity<T>(T value) => value;
/// @nodoc
mixin _$AddressSearchEvent {

 String get query;
/// Create a copy of AddressSearchEvent
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$AddressSearchEventCopyWith<AddressSearchEvent> get copyWith => _$AddressSearchEventCopyWithImpl<AddressSearchEvent>(this as AddressSearchEvent, _$identity);



@override
bool operator ==(Object other) {
  final _this = this as AddressSearchEvent;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is AddressSearchEvent&&(identical(other.query, _this.query) || other.query == _this.query));
}


@override
int get hashCode {
  final _this = this as AddressSearchEvent;
  return Object.hash(runtimeType,_this.query);
}

@override
String toString() {
  final _this = this as AddressSearchEvent;
  return 'AddressSearchEvent(query: ${_this.query})';
}


}

/// @nodoc
abstract mixin class $AddressSearchEventCopyWith<$Res>  {
  factory $AddressSearchEventCopyWith(AddressSearchEvent value, $Res Function(AddressSearchEvent) _then) = _$AddressSearchEventCopyWithImpl;
@useResult
$Res call({
 String query
});




}
/// @nodoc
class _$AddressSearchEventCopyWithImpl<$Res>
    implements $AddressSearchEventCopyWith<$Res> {
  _$AddressSearchEventCopyWithImpl(this._self, this._then);

  final AddressSearchEvent _self;
  final $Res Function(AddressSearchEvent) _then;

/// Create a copy of AddressSearchEvent
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? query = null,}) {
  return _then(AddressSearchEvent.queryChanged(
null == query ? _self.query : query // ignore: cast_nullable_to_non_nullable
as String,
  ));
}

}



/// @nodoc


class _QueryChanged implements AddressSearchEvent {
  const _QueryChanged(this.query);
  

@override final  String query;

/// Create a copy of AddressSearchEvent
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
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
    return 'AddressSearchEvent.queryChanged(query: $query)';
}


}

/// @nodoc
abstract mixin class _$QueryChangedCopyWith<$Res> implements $AddressSearchEventCopyWith<$Res> {
  factory _$QueryChangedCopyWith(_QueryChanged value, $Res Function(_QueryChanged) _then) = __$QueryChangedCopyWithImpl;
@override @useResult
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

/// Create a copy of AddressSearchEvent
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? query = null,}) {
  return _then(_QueryChanged(
null == query ? _self.query : query // ignore: cast_nullable_to_non_nullable
as String,
  ));
}


}

/// @nodoc
mixin _$AddressSearchState {

 StateStatus get status; String get query; List<AddressSuggestion> get results;/// The search failed: the typed address can still be used.
 bool get unavailable;
/// Create a copy of AddressSearchState
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$AddressSearchStateCopyWith<AddressSearchState> get copyWith => _$AddressSearchStateCopyWithImpl<AddressSearchState>(this as AddressSearchState, _$identity);



@override
bool operator ==(Object other) {
  final _this = this as AddressSearchState;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is AddressSearchState&&(identical(other.status, _this.status) || other.status == _this.status)&&(identical(other.query, _this.query) || other.query == _this.query)&&const DeepCollectionEquality().equals(other.results, _this.results)&&(identical(other.unavailable, _this.unavailable) || other.unavailable == _this.unavailable));
}


@override
int get hashCode {
  final _this = this as AddressSearchState;
  return Object.hash(runtimeType,_this.status,_this.query,const DeepCollectionEquality().hash(_this.results),_this.unavailable);
}

@override
String toString() {
  final _this = this as AddressSearchState;
  return 'AddressSearchState(status: ${_this.status}, query: ${_this.query}, results: ${_this.results}, unavailable: ${_this.unavailable})';
}


}

/// @nodoc
abstract mixin class $AddressSearchStateCopyWith<$Res>  {
  factory $AddressSearchStateCopyWith(AddressSearchState value, $Res Function(AddressSearchState) _then) = _$AddressSearchStateCopyWithImpl;
@useResult
$Res call({
 StateStatus status, String query, List<AddressSuggestion> results, bool unavailable
});


$StateStatusCopyWith<$Res> get status;

}
/// @nodoc
class _$AddressSearchStateCopyWithImpl<$Res>
    implements $AddressSearchStateCopyWith<$Res> {
  _$AddressSearchStateCopyWithImpl(this._self, this._then);

  final AddressSearchState _self;
  final $Res Function(AddressSearchState) _then;

/// Create a copy of AddressSearchState
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? status = null,Object? query = null,Object? results = null,Object? unavailable = null,}) {
  return _then(AddressSearchState(
status: null == status ? _self.status : status // ignore: cast_nullable_to_non_nullable
as StateStatus,query: null == query ? _self.query : query // ignore: cast_nullable_to_non_nullable
as String,results: null == results ? _self.results : results // ignore: cast_nullable_to_non_nullable
as List<AddressSuggestion>,unavailable: null == unavailable ? _self.unavailable : unavailable // ignore: cast_nullable_to_non_nullable
as bool,
  ));
}
/// Create a copy of AddressSearchState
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


class _AddressSearchState implements AddressSearchState {
  const _AddressSearchState({this.status = const StateStatus.initial(), this.query = '',  List<AddressSuggestion> results = const <AddressSuggestion>[], this.unavailable = false}): _results = results;
  

@override@JsonKey() final  StateStatus status;
@override@JsonKey() final  String query;
 final  List<AddressSuggestion> _results;
@override@JsonKey() List<AddressSuggestion> get results {
  if (_results is EqualUnmodifiableListView) return _results;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_results);
}

/// The search failed: the typed address can still be used.
@override@JsonKey() final  bool unavailable;

/// Create a copy of AddressSearchState
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$AddressSearchStateCopyWith<_AddressSearchState> get copyWith => __$AddressSearchStateCopyWithImpl<_AddressSearchState>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _AddressSearchState&&(identical(other.status, status) || other.status == status)&&(identical(other.query, query) || other.query == query)&&const DeepCollectionEquality().equals(other.results, _results)&&(identical(other.unavailable, unavailable) || other.unavailable == unavailable));
}


@override
int get hashCode {
    return Object.hash(runtimeType,status,query,const DeepCollectionEquality().hash(_results),unavailable);
}

@override
String toString() {
    return 'AddressSearchState(status: $status, query: $query, results: $results, unavailable: $unavailable)';
}


}

/// @nodoc
abstract mixin class _$AddressSearchStateCopyWith<$Res> implements $AddressSearchStateCopyWith<$Res> {
  factory _$AddressSearchStateCopyWith(_AddressSearchState value, $Res Function(_AddressSearchState) _then) = __$AddressSearchStateCopyWithImpl;
@override @useResult
$Res call({
 StateStatus status, String query, List<AddressSuggestion> results, bool unavailable
});


@override $StateStatusCopyWith<$Res> get status;

}
/// @nodoc
class __$AddressSearchStateCopyWithImpl<$Res>
    implements _$AddressSearchStateCopyWith<$Res> {
  __$AddressSearchStateCopyWithImpl(this._self, this._then);

  final _AddressSearchState _self;
  final $Res Function(_AddressSearchState) _then;

/// Create a copy of AddressSearchState
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? status = null,Object? query = null,Object? results = null,Object? unavailable = null,}) {
  return _then(_AddressSearchState(
status: null == status ? _self.status : status // ignore: cast_nullable_to_non_nullable
as StateStatus,query: null == query ? _self.query : query // ignore: cast_nullable_to_non_nullable
as String,results: null == results ? _self._results : results // ignore: cast_nullable_to_non_nullable
as List<AddressSuggestion>,unavailable: null == unavailable ? _self.unavailable : unavailable // ignore: cast_nullable_to_non_nullable
as bool,
  ));
}

/// Create a copy of AddressSearchState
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
