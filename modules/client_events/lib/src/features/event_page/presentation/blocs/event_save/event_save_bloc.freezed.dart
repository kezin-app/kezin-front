// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'event_save_bloc.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format off
T _$identity<T>(T value) => value;
/// @nodoc
mixin _$EventSaveEvent {





@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is EventSaveEvent);
}


@override
int get hashCode => runtimeType.hashCode;

@override
String toString() {
    return 'EventSaveEvent()';
}


}

/// @nodoc
class $EventSaveEventCopyWith<$Res>  {
$EventSaveEventCopyWith(EventSaveEvent _, $Res Function(EventSaveEvent) __);
}



/// @nodoc


class EventSaveSynced implements EventSaveEvent {
  const EventSaveSynced({required this.isSaved});
  

 final  bool isSaved;

/// Create a copy of EventSaveEvent
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$EventSaveSyncedCopyWith<EventSaveSynced> get copyWith => _$EventSaveSyncedCopyWithImpl<EventSaveSynced>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is EventSaveSynced&&(identical(other.isSaved, isSaved) || other.isSaved == isSaved));
}


@override
int get hashCode {
    return Object.hash(runtimeType,isSaved);
}

@override
String toString() {
    return 'EventSaveEvent.synced(isSaved: $isSaved)';
}


}

/// @nodoc
abstract mixin class $EventSaveSyncedCopyWith<$Res> implements $EventSaveEventCopyWith<$Res> {
  factory $EventSaveSyncedCopyWith(EventSaveSynced value, $Res Function(EventSaveSynced) _then) = _$EventSaveSyncedCopyWithImpl;
@useResult
$Res call({
 bool isSaved
});




}
/// @nodoc
class _$EventSaveSyncedCopyWithImpl<$Res>
    implements $EventSaveSyncedCopyWith<$Res> {
  _$EventSaveSyncedCopyWithImpl(this._self, this._then);

  final EventSaveSynced _self;
  final $Res Function(EventSaveSynced) _then;

/// Create a copy of EventSaveEvent
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') $Res call({Object? isSaved = null,}) {
  return _then(EventSaveSynced(
isSaved: null == isSaved ? _self.isSaved : isSaved // ignore: cast_nullable_to_non_nullable
as bool,
  ));
}


}

/// @nodoc


class EventSaveToggled implements EventSaveEvent {
  const EventSaveToggled();
  






@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is EventSaveToggled);
}


@override
int get hashCode => runtimeType.hashCode;

@override
String toString() {
    return 'EventSaveEvent.toggled()';
}


}




/// @nodoc
mixin _$EventSaveState {

 bool get isSaved;/// A save or removal is in flight.
 bool get busy; Failure? get failure;/// Changes with each failure so the same failure shows again.
 int get failureSerial;
/// Create a copy of EventSaveState
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$EventSaveStateCopyWith<EventSaveState> get copyWith => _$EventSaveStateCopyWithImpl<EventSaveState>(this as EventSaveState, _$identity);



@override
bool operator ==(Object other) {
  final _this = this as EventSaveState;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is EventSaveState&&(identical(other.isSaved, _this.isSaved) || other.isSaved == _this.isSaved)&&(identical(other.busy, _this.busy) || other.busy == _this.busy)&&(identical(other.failure, _this.failure) || other.failure == _this.failure)&&(identical(other.failureSerial, _this.failureSerial) || other.failureSerial == _this.failureSerial));
}


@override
int get hashCode {
  final _this = this as EventSaveState;
  return Object.hash(runtimeType,_this.isSaved,_this.busy,_this.failure,_this.failureSerial);
}

@override
String toString() {
  final _this = this as EventSaveState;
  return 'EventSaveState(isSaved: ${_this.isSaved}, busy: ${_this.busy}, failure: ${_this.failure}, failureSerial: ${_this.failureSerial})';
}


}

/// @nodoc
abstract mixin class $EventSaveStateCopyWith<$Res>  {
  factory $EventSaveStateCopyWith(EventSaveState value, $Res Function(EventSaveState) _then) = _$EventSaveStateCopyWithImpl;
@useResult
$Res call({
 bool isSaved, bool busy, Failure? failure, int failureSerial
});




}
/// @nodoc
class _$EventSaveStateCopyWithImpl<$Res>
    implements $EventSaveStateCopyWith<$Res> {
  _$EventSaveStateCopyWithImpl(this._self, this._then);

  final EventSaveState _self;
  final $Res Function(EventSaveState) _then;

/// Create a copy of EventSaveState
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? isSaved = null,Object? busy = null,Object? failure = freezed,Object? failureSerial = null,}) {
  return _then(EventSaveState(
isSaved: null == isSaved ? _self.isSaved : isSaved // ignore: cast_nullable_to_non_nullable
as bool,busy: null == busy ? _self.busy : busy // ignore: cast_nullable_to_non_nullable
as bool,failure: freezed == failure ? _self.failure : failure // ignore: cast_nullable_to_non_nullable
as Failure?,failureSerial: null == failureSerial ? _self.failureSerial : failureSerial // ignore: cast_nullable_to_non_nullable
as int,
  ));
}

}



/// @nodoc


class _EventSaveState implements EventSaveState {
  const _EventSaveState({this.isSaved = false, this.busy = false, this.failure, this.failureSerial = 0});
  

@override@JsonKey() final  bool isSaved;
/// A save or removal is in flight.
@override@JsonKey() final  bool busy;
@override final  Failure? failure;
/// Changes with each failure so the same failure shows again.
@override@JsonKey() final  int failureSerial;

/// Create a copy of EventSaveState
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$EventSaveStateCopyWith<_EventSaveState> get copyWith => __$EventSaveStateCopyWithImpl<_EventSaveState>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _EventSaveState&&(identical(other.isSaved, isSaved) || other.isSaved == isSaved)&&(identical(other.busy, busy) || other.busy == busy)&&(identical(other.failure, failure) || other.failure == failure)&&(identical(other.failureSerial, failureSerial) || other.failureSerial == failureSerial));
}


@override
int get hashCode {
    return Object.hash(runtimeType,isSaved,busy,failure,failureSerial);
}

@override
String toString() {
    return 'EventSaveState(isSaved: $isSaved, busy: $busy, failure: $failure, failureSerial: $failureSerial)';
}


}

/// @nodoc
abstract mixin class _$EventSaveStateCopyWith<$Res> implements $EventSaveStateCopyWith<$Res> {
  factory _$EventSaveStateCopyWith(_EventSaveState value, $Res Function(_EventSaveState) _then) = __$EventSaveStateCopyWithImpl;
@override @useResult
$Res call({
 bool isSaved, bool busy, Failure? failure, int failureSerial
});




}
/// @nodoc
class __$EventSaveStateCopyWithImpl<$Res>
    implements _$EventSaveStateCopyWith<$Res> {
  __$EventSaveStateCopyWithImpl(this._self, this._then);

  final _EventSaveState _self;
  final $Res Function(_EventSaveState) _then;

/// Create a copy of EventSaveState
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? isSaved = null,Object? busy = null,Object? failure = freezed,Object? failureSerial = null,}) {
  return _then(_EventSaveState(
isSaved: null == isSaved ? _self.isSaved : isSaved // ignore: cast_nullable_to_non_nullable
as bool,busy: null == busy ? _self.busy : busy // ignore: cast_nullable_to_non_nullable
as bool,failure: freezed == failure ? _self.failure : failure // ignore: cast_nullable_to_non_nullable
as Failure?,failureSerial: null == failureSerial ? _self.failureSerial : failureSerial // ignore: cast_nullable_to_non_nullable
as int,
  ));
}


}

// dart format on
