// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'saved_events_bloc.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format off
T _$identity<T>(T value) => value;
/// @nodoc
mixin _$SavedEventsEvent {





@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is SavedEventsEvent);
}


@override
int get hashCode => runtimeType.hashCode;

@override
String toString() {
    return 'SavedEventsEvent()';
}


}

/// @nodoc
class $SavedEventsEventCopyWith<$Res>  {
$SavedEventsEventCopyWith(SavedEventsEvent _, $Res Function(SavedEventsEvent) __);
}



/// @nodoc


class SavedEventsLoaded implements SavedEventsEvent {
  const SavedEventsLoaded();
  






@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is SavedEventsLoaded);
}


@override
int get hashCode => runtimeType.hashCode;

@override
String toString() {
    return 'SavedEventsEvent.loaded()';
}


}




/// @nodoc


class SavedEventsUnsaved implements SavedEventsEvent {
  const SavedEventsUnsaved(this.item);
  

 final  SavedEvent item;

/// Create a copy of SavedEventsEvent
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$SavedEventsUnsavedCopyWith<SavedEventsUnsaved> get copyWith => _$SavedEventsUnsavedCopyWithImpl<SavedEventsUnsaved>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is SavedEventsUnsaved&&(identical(other.item, item) || other.item == item));
}


@override
int get hashCode {
    return Object.hash(runtimeType,item);
}

@override
String toString() {
    return 'SavedEventsEvent.unsaved(item: $item)';
}


}

/// @nodoc
abstract mixin class $SavedEventsUnsavedCopyWith<$Res> implements $SavedEventsEventCopyWith<$Res> {
  factory $SavedEventsUnsavedCopyWith(SavedEventsUnsaved value, $Res Function(SavedEventsUnsaved) _then) = _$SavedEventsUnsavedCopyWithImpl;
@useResult
$Res call({
 SavedEvent item
});




}
/// @nodoc
class _$SavedEventsUnsavedCopyWithImpl<$Res>
    implements $SavedEventsUnsavedCopyWith<$Res> {
  _$SavedEventsUnsavedCopyWithImpl(this._self, this._then);

  final SavedEventsUnsaved _self;
  final $Res Function(SavedEventsUnsaved) _then;

/// Create a copy of SavedEventsEvent
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') $Res call({Object? item = null,}) {
  return _then(SavedEventsUnsaved(
null == item ? _self.item : item // ignore: cast_nullable_to_non_nullable
as SavedEvent,
  ));
}


}

/// @nodoc


class SavedEventsUndone implements SavedEventsEvent {
  const SavedEventsUndone();
  






@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is SavedEventsUndone);
}


@override
int get hashCode => runtimeType.hashCode;

@override
String toString() {
    return 'SavedEventsEvent.undone()';
}


}




/// @nodoc
mixin _$SavedEventsState {

 bool get loading; List<SavedEvent> get items;/// The load failed and there is nothing to show.
 Failure? get failure;/// A refresh failed while the list was on screen: the list stays and the
/// view reports it with a snackbar (once per [refreshFailureSerial]).
 Failure? get refreshFailure; int get refreshFailureSerial;/// The last unsaved item and its place, for "Undo".
 SavedEvent? get removed; int get removedIndex;/// Grows on each unsave: shows the snackbar with "Undo".
 int get removedSerial;/// An unsave or undo that failed; the list is put back.
 Failure? get actionFailure; int get actionFailureSerial;
/// Create a copy of SavedEventsState
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$SavedEventsStateCopyWith<SavedEventsState> get copyWith => _$SavedEventsStateCopyWithImpl<SavedEventsState>(this as SavedEventsState, _$identity);



@override
bool operator ==(Object other) {
  final _this = this as SavedEventsState;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is SavedEventsState&&(identical(other.loading, _this.loading) || other.loading == _this.loading)&&const DeepCollectionEquality().equals(other.items, _this.items)&&(identical(other.failure, _this.failure) || other.failure == _this.failure)&&(identical(other.refreshFailure, _this.refreshFailure) || other.refreshFailure == _this.refreshFailure)&&(identical(other.refreshFailureSerial, _this.refreshFailureSerial) || other.refreshFailureSerial == _this.refreshFailureSerial)&&(identical(other.removed, _this.removed) || other.removed == _this.removed)&&(identical(other.removedIndex, _this.removedIndex) || other.removedIndex == _this.removedIndex)&&(identical(other.removedSerial, _this.removedSerial) || other.removedSerial == _this.removedSerial)&&(identical(other.actionFailure, _this.actionFailure) || other.actionFailure == _this.actionFailure)&&(identical(other.actionFailureSerial, _this.actionFailureSerial) || other.actionFailureSerial == _this.actionFailureSerial));
}


@override
int get hashCode {
  final _this = this as SavedEventsState;
  return Object.hash(runtimeType,_this.loading,const DeepCollectionEquality().hash(_this.items),_this.failure,_this.refreshFailure,_this.refreshFailureSerial,_this.removed,_this.removedIndex,_this.removedSerial,_this.actionFailure,_this.actionFailureSerial);
}

@override
String toString() {
  final _this = this as SavedEventsState;
  return 'SavedEventsState(loading: ${_this.loading}, items: ${_this.items}, failure: ${_this.failure}, refreshFailure: ${_this.refreshFailure}, refreshFailureSerial: ${_this.refreshFailureSerial}, removed: ${_this.removed}, removedIndex: ${_this.removedIndex}, removedSerial: ${_this.removedSerial}, actionFailure: ${_this.actionFailure}, actionFailureSerial: ${_this.actionFailureSerial})';
}


}

/// @nodoc
abstract mixin class $SavedEventsStateCopyWith<$Res>  {
  factory $SavedEventsStateCopyWith(SavedEventsState value, $Res Function(SavedEventsState) _then) = _$SavedEventsStateCopyWithImpl;
@useResult
$Res call({
 bool loading, List<SavedEvent> items, Failure? failure, Failure? refreshFailure, int refreshFailureSerial, SavedEvent? removed, int removedIndex, int removedSerial, Failure? actionFailure, int actionFailureSerial
});




}
/// @nodoc
class _$SavedEventsStateCopyWithImpl<$Res>
    implements $SavedEventsStateCopyWith<$Res> {
  _$SavedEventsStateCopyWithImpl(this._self, this._then);

  final SavedEventsState _self;
  final $Res Function(SavedEventsState) _then;

/// Create a copy of SavedEventsState
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? loading = null,Object? items = null,Object? failure = freezed,Object? refreshFailure = freezed,Object? refreshFailureSerial = null,Object? removed = freezed,Object? removedIndex = null,Object? removedSerial = null,Object? actionFailure = freezed,Object? actionFailureSerial = null,}) {
  return _then(SavedEventsState(
loading: null == loading ? _self.loading : loading // ignore: cast_nullable_to_non_nullable
as bool,items: null == items ? _self.items : items // ignore: cast_nullable_to_non_nullable
as List<SavedEvent>,failure: freezed == failure ? _self.failure : failure // ignore: cast_nullable_to_non_nullable
as Failure?,refreshFailure: freezed == refreshFailure ? _self.refreshFailure : refreshFailure // ignore: cast_nullable_to_non_nullable
as Failure?,refreshFailureSerial: null == refreshFailureSerial ? _self.refreshFailureSerial : refreshFailureSerial // ignore: cast_nullable_to_non_nullable
as int,removed: freezed == removed ? _self.removed : removed // ignore: cast_nullable_to_non_nullable
as SavedEvent?,removedIndex: null == removedIndex ? _self.removedIndex : removedIndex // ignore: cast_nullable_to_non_nullable
as int,removedSerial: null == removedSerial ? _self.removedSerial : removedSerial // ignore: cast_nullable_to_non_nullable
as int,actionFailure: freezed == actionFailure ? _self.actionFailure : actionFailure // ignore: cast_nullable_to_non_nullable
as Failure?,actionFailureSerial: null == actionFailureSerial ? _self.actionFailureSerial : actionFailureSerial // ignore: cast_nullable_to_non_nullable
as int,
  ));
}

}



/// @nodoc


class _SavedEventsState implements SavedEventsState {
  const _SavedEventsState({this.loading = true,  List<SavedEvent> items = const <SavedEvent>[], this.failure, this.refreshFailure, this.refreshFailureSerial = 0, this.removed, this.removedIndex = 0, this.removedSerial = 0, this.actionFailure, this.actionFailureSerial = 0}): _items = items;
  

@override@JsonKey() final  bool loading;
 final  List<SavedEvent> _items;
@override@JsonKey() List<SavedEvent> get items {
  if (_items is EqualUnmodifiableListView) return _items;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_items);
}

/// The load failed and there is nothing to show.
@override final  Failure? failure;
/// A refresh failed while the list was on screen: the list stays and the
/// view reports it with a snackbar (once per [refreshFailureSerial]).
@override final  Failure? refreshFailure;
@override@JsonKey() final  int refreshFailureSerial;
/// The last unsaved item and its place, for "Undo".
@override final  SavedEvent? removed;
@override@JsonKey() final  int removedIndex;
/// Grows on each unsave: shows the snackbar with "Undo".
@override@JsonKey() final  int removedSerial;
/// An unsave or undo that failed; the list is put back.
@override final  Failure? actionFailure;
@override@JsonKey() final  int actionFailureSerial;

/// Create a copy of SavedEventsState
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$SavedEventsStateCopyWith<_SavedEventsState> get copyWith => __$SavedEventsStateCopyWithImpl<_SavedEventsState>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _SavedEventsState&&(identical(other.loading, loading) || other.loading == loading)&&const DeepCollectionEquality().equals(other.items, _items)&&(identical(other.failure, failure) || other.failure == failure)&&(identical(other.refreshFailure, refreshFailure) || other.refreshFailure == refreshFailure)&&(identical(other.refreshFailureSerial, refreshFailureSerial) || other.refreshFailureSerial == refreshFailureSerial)&&(identical(other.removed, removed) || other.removed == removed)&&(identical(other.removedIndex, removedIndex) || other.removedIndex == removedIndex)&&(identical(other.removedSerial, removedSerial) || other.removedSerial == removedSerial)&&(identical(other.actionFailure, actionFailure) || other.actionFailure == actionFailure)&&(identical(other.actionFailureSerial, actionFailureSerial) || other.actionFailureSerial == actionFailureSerial));
}


@override
int get hashCode {
    return Object.hash(runtimeType,loading,const DeepCollectionEquality().hash(_items),failure,refreshFailure,refreshFailureSerial,removed,removedIndex,removedSerial,actionFailure,actionFailureSerial);
}

@override
String toString() {
    return 'SavedEventsState(loading: $loading, items: $items, failure: $failure, refreshFailure: $refreshFailure, refreshFailureSerial: $refreshFailureSerial, removed: $removed, removedIndex: $removedIndex, removedSerial: $removedSerial, actionFailure: $actionFailure, actionFailureSerial: $actionFailureSerial)';
}


}

/// @nodoc
abstract mixin class _$SavedEventsStateCopyWith<$Res> implements $SavedEventsStateCopyWith<$Res> {
  factory _$SavedEventsStateCopyWith(_SavedEventsState value, $Res Function(_SavedEventsState) _then) = __$SavedEventsStateCopyWithImpl;
@override @useResult
$Res call({
 bool loading, List<SavedEvent> items, Failure? failure, Failure? refreshFailure, int refreshFailureSerial, SavedEvent? removed, int removedIndex, int removedSerial, Failure? actionFailure, int actionFailureSerial
});




}
/// @nodoc
class __$SavedEventsStateCopyWithImpl<$Res>
    implements _$SavedEventsStateCopyWith<$Res> {
  __$SavedEventsStateCopyWithImpl(this._self, this._then);

  final _SavedEventsState _self;
  final $Res Function(_SavedEventsState) _then;

/// Create a copy of SavedEventsState
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? loading = null,Object? items = null,Object? failure = freezed,Object? refreshFailure = freezed,Object? refreshFailureSerial = null,Object? removed = freezed,Object? removedIndex = null,Object? removedSerial = null,Object? actionFailure = freezed,Object? actionFailureSerial = null,}) {
  return _then(_SavedEventsState(
loading: null == loading ? _self.loading : loading // ignore: cast_nullable_to_non_nullable
as bool,items: null == items ? _self._items : items // ignore: cast_nullable_to_non_nullable
as List<SavedEvent>,failure: freezed == failure ? _self.failure : failure // ignore: cast_nullable_to_non_nullable
as Failure?,refreshFailure: freezed == refreshFailure ? _self.refreshFailure : refreshFailure // ignore: cast_nullable_to_non_nullable
as Failure?,refreshFailureSerial: null == refreshFailureSerial ? _self.refreshFailureSerial : refreshFailureSerial // ignore: cast_nullable_to_non_nullable
as int,removed: freezed == removed ? _self.removed : removed // ignore: cast_nullable_to_non_nullable
as SavedEvent?,removedIndex: null == removedIndex ? _self.removedIndex : removedIndex // ignore: cast_nullable_to_non_nullable
as int,removedSerial: null == removedSerial ? _self.removedSerial : removedSerial // ignore: cast_nullable_to_non_nullable
as int,actionFailure: freezed == actionFailure ? _self.actionFailure : actionFailure // ignore: cast_nullable_to_non_nullable
as Failure?,actionFailureSerial: null == actionFailureSerial ? _self.actionFailureSerial : actionFailureSerial // ignore: cast_nullable_to_non_nullable
as int,
  ));
}


}

// dart format on
