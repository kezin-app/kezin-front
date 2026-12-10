// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'my_events_list_bloc.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format off
T _$identity<T>(T value) => value;
/// @nodoc
mixin _$MyEventsListEvent {





@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is MyEventsListEvent);
}


@override
int get hashCode => runtimeType.hashCode;

@override
String toString() {
    return 'MyEventsListEvent()';
}


}

/// @nodoc
class $MyEventsListEventCopyWith<$Res>  {
$MyEventsListEventCopyWith(MyEventsListEvent _, $Res Function(MyEventsListEvent) __);
}



/// @nodoc


class MyEventsListLoaded implements MyEventsListEvent {
  const MyEventsListLoaded();
  






@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is MyEventsListLoaded);
}


@override
int get hashCode => runtimeType.hashCode;

@override
String toString() {
    return 'MyEventsListEvent.loaded()';
}


}




/// @nodoc
mixin _$MyEventsListState {

 bool get loading; List<PlanItem> get items;/// The network failed and the last list of the session is shown (A9).
 bool get fromCache;/// The load failed and there is nothing to show.
 Failure? get failure;/// A refresh failed while the list was on screen: the list stays and the
/// view reports it with a snackbar (once per [refreshFailureSerial]).
 Failure? get refreshFailure; int get refreshFailureSerial;
/// Create a copy of MyEventsListState
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$MyEventsListStateCopyWith<MyEventsListState> get copyWith => _$MyEventsListStateCopyWithImpl<MyEventsListState>(this as MyEventsListState, _$identity);



@override
bool operator ==(Object other) {
  final _this = this as MyEventsListState;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is MyEventsListState&&(identical(other.loading, _this.loading) || other.loading == _this.loading)&&const DeepCollectionEquality().equals(other.items, _this.items)&&(identical(other.fromCache, _this.fromCache) || other.fromCache == _this.fromCache)&&(identical(other.failure, _this.failure) || other.failure == _this.failure)&&(identical(other.refreshFailure, _this.refreshFailure) || other.refreshFailure == _this.refreshFailure)&&(identical(other.refreshFailureSerial, _this.refreshFailureSerial) || other.refreshFailureSerial == _this.refreshFailureSerial));
}


@override
int get hashCode {
  final _this = this as MyEventsListState;
  return Object.hash(runtimeType,_this.loading,const DeepCollectionEquality().hash(_this.items),_this.fromCache,_this.failure,_this.refreshFailure,_this.refreshFailureSerial);
}

@override
String toString() {
  final _this = this as MyEventsListState;
  return 'MyEventsListState(loading: ${_this.loading}, items: ${_this.items}, fromCache: ${_this.fromCache}, failure: ${_this.failure}, refreshFailure: ${_this.refreshFailure}, refreshFailureSerial: ${_this.refreshFailureSerial})';
}


}

/// @nodoc
abstract mixin class $MyEventsListStateCopyWith<$Res>  {
  factory $MyEventsListStateCopyWith(MyEventsListState value, $Res Function(MyEventsListState) _then) = _$MyEventsListStateCopyWithImpl;
@useResult
$Res call({
 bool loading, List<PlanItem> items, bool fromCache, Failure? failure, Failure? refreshFailure, int refreshFailureSerial
});




}
/// @nodoc
class _$MyEventsListStateCopyWithImpl<$Res>
    implements $MyEventsListStateCopyWith<$Res> {
  _$MyEventsListStateCopyWithImpl(this._self, this._then);

  final MyEventsListState _self;
  final $Res Function(MyEventsListState) _then;

/// Create a copy of MyEventsListState
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? loading = null,Object? items = null,Object? fromCache = null,Object? failure = freezed,Object? refreshFailure = freezed,Object? refreshFailureSerial = null,}) {
  return _then(MyEventsListState(
loading: null == loading ? _self.loading : loading // ignore: cast_nullable_to_non_nullable
as bool,items: null == items ? _self.items : items // ignore: cast_nullable_to_non_nullable
as List<PlanItem>,fromCache: null == fromCache ? _self.fromCache : fromCache // ignore: cast_nullable_to_non_nullable
as bool,failure: freezed == failure ? _self.failure : failure // ignore: cast_nullable_to_non_nullable
as Failure?,refreshFailure: freezed == refreshFailure ? _self.refreshFailure : refreshFailure // ignore: cast_nullable_to_non_nullable
as Failure?,refreshFailureSerial: null == refreshFailureSerial ? _self.refreshFailureSerial : refreshFailureSerial // ignore: cast_nullable_to_non_nullable
as int,
  ));
}

}



/// @nodoc


class _MyEventsListState implements MyEventsListState {
  const _MyEventsListState({this.loading = true,  List<PlanItem> items = const <PlanItem>[], this.fromCache = false, this.failure, this.refreshFailure, this.refreshFailureSerial = 0}): _items = items;
  

@override@JsonKey() final  bool loading;
 final  List<PlanItem> _items;
@override@JsonKey() List<PlanItem> get items {
  if (_items is EqualUnmodifiableListView) return _items;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_items);
}

/// The network failed and the last list of the session is shown (A9).
@override@JsonKey() final  bool fromCache;
/// The load failed and there is nothing to show.
@override final  Failure? failure;
/// A refresh failed while the list was on screen: the list stays and the
/// view reports it with a snackbar (once per [refreshFailureSerial]).
@override final  Failure? refreshFailure;
@override@JsonKey() final  int refreshFailureSerial;

/// Create a copy of MyEventsListState
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$MyEventsListStateCopyWith<_MyEventsListState> get copyWith => __$MyEventsListStateCopyWithImpl<_MyEventsListState>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _MyEventsListState&&(identical(other.loading, loading) || other.loading == loading)&&const DeepCollectionEquality().equals(other.items, _items)&&(identical(other.fromCache, fromCache) || other.fromCache == fromCache)&&(identical(other.failure, failure) || other.failure == failure)&&(identical(other.refreshFailure, refreshFailure) || other.refreshFailure == refreshFailure)&&(identical(other.refreshFailureSerial, refreshFailureSerial) || other.refreshFailureSerial == refreshFailureSerial));
}


@override
int get hashCode {
    return Object.hash(runtimeType,loading,const DeepCollectionEquality().hash(_items),fromCache,failure,refreshFailure,refreshFailureSerial);
}

@override
String toString() {
    return 'MyEventsListState(loading: $loading, items: $items, fromCache: $fromCache, failure: $failure, refreshFailure: $refreshFailure, refreshFailureSerial: $refreshFailureSerial)';
}


}

/// @nodoc
abstract mixin class _$MyEventsListStateCopyWith<$Res> implements $MyEventsListStateCopyWith<$Res> {
  factory _$MyEventsListStateCopyWith(_MyEventsListState value, $Res Function(_MyEventsListState) _then) = __$MyEventsListStateCopyWithImpl;
@override @useResult
$Res call({
 bool loading, List<PlanItem> items, bool fromCache, Failure? failure, Failure? refreshFailure, int refreshFailureSerial
});




}
/// @nodoc
class __$MyEventsListStateCopyWithImpl<$Res>
    implements _$MyEventsListStateCopyWith<$Res> {
  __$MyEventsListStateCopyWithImpl(this._self, this._then);

  final _MyEventsListState _self;
  final $Res Function(_MyEventsListState) _then;

/// Create a copy of MyEventsListState
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? loading = null,Object? items = null,Object? fromCache = null,Object? failure = freezed,Object? refreshFailure = freezed,Object? refreshFailureSerial = null,}) {
  return _then(_MyEventsListState(
loading: null == loading ? _self.loading : loading // ignore: cast_nullable_to_non_nullable
as bool,items: null == items ? _self._items : items // ignore: cast_nullable_to_non_nullable
as List<PlanItem>,fromCache: null == fromCache ? _self.fromCache : fromCache // ignore: cast_nullable_to_non_nullable
as bool,failure: freezed == failure ? _self.failure : failure // ignore: cast_nullable_to_non_nullable
as Failure?,refreshFailure: freezed == refreshFailure ? _self.refreshFailure : refreshFailure // ignore: cast_nullable_to_non_nullable
as Failure?,refreshFailureSerial: null == refreshFailureSerial ? _self.refreshFailureSerial : refreshFailureSerial // ignore: cast_nullable_to_non_nullable
as int,
  ));
}


}

// dart format on
