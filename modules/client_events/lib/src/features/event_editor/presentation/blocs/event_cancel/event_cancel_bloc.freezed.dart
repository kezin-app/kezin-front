// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'event_cancel_bloc.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format off
T _$identity<T>(T value) => value;
/// @nodoc
mixin _$EventCancelEvent {

 CancelReason get reason; String get text;
/// Create a copy of EventCancelEvent
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$EventCancelEventCopyWith<EventCancelEvent> get copyWith => _$EventCancelEventCopyWithImpl<EventCancelEvent>(this as EventCancelEvent, _$identity);



@override
bool operator ==(Object other) {
  final _this = this as EventCancelEvent;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is EventCancelEvent&&(identical(other.reason, _this.reason) || other.reason == _this.reason)&&(identical(other.text, _this.text) || other.text == _this.text));
}


@override
int get hashCode {
  final _this = this as EventCancelEvent;
  return Object.hash(runtimeType,_this.reason,_this.text);
}

@override
String toString() {
  final _this = this as EventCancelEvent;
  return 'EventCancelEvent(reason: ${_this.reason}, text: ${_this.text})';
}


}

/// @nodoc
abstract mixin class $EventCancelEventCopyWith<$Res>  {
  factory $EventCancelEventCopyWith(EventCancelEvent value, $Res Function(EventCancelEvent) _then) = _$EventCancelEventCopyWithImpl;
@useResult
$Res call({
 CancelReason reason, String text
});




}
/// @nodoc
class _$EventCancelEventCopyWithImpl<$Res>
    implements $EventCancelEventCopyWith<$Res> {
  _$EventCancelEventCopyWithImpl(this._self, this._then);

  final EventCancelEvent _self;
  final $Res Function(EventCancelEvent) _then;

/// Create a copy of EventCancelEvent
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? reason = null,Object? text = null,}) {
  return _then(EventCancelEvent.submitted(
reason: null == reason ? _self.reason : reason // ignore: cast_nullable_to_non_nullable
as CancelReason,text: null == text ? _self.text : text // ignore: cast_nullable_to_non_nullable
as String,
  ));
}

}



/// @nodoc


class _Submitted implements EventCancelEvent {
  const _Submitted({required this.reason, this.text = ''});
  

@override final  CancelReason reason;
@override@JsonKey() final  String text;

/// Create a copy of EventCancelEvent
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$SubmittedCopyWith<_Submitted> get copyWith => __$SubmittedCopyWithImpl<_Submitted>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _Submitted&&(identical(other.reason, reason) || other.reason == reason)&&(identical(other.text, text) || other.text == text));
}


@override
int get hashCode {
    return Object.hash(runtimeType,reason,text);
}

@override
String toString() {
    return 'EventCancelEvent.submitted(reason: $reason, text: $text)';
}


}

/// @nodoc
abstract mixin class _$SubmittedCopyWith<$Res> implements $EventCancelEventCopyWith<$Res> {
  factory _$SubmittedCopyWith(_Submitted value, $Res Function(_Submitted) _then) = __$SubmittedCopyWithImpl;
@override @useResult
$Res call({
 CancelReason reason, String text
});




}
/// @nodoc
class __$SubmittedCopyWithImpl<$Res>
    implements _$SubmittedCopyWith<$Res> {
  __$SubmittedCopyWithImpl(this._self, this._then);

  final _Submitted _self;
  final $Res Function(_Submitted) _then;

/// Create a copy of EventCancelEvent
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? reason = null,Object? text = null,}) {
  return _then(_Submitted(
reason: null == reason ? _self.reason : reason // ignore: cast_nullable_to_non_nullable
as CancelReason,text: null == text ? _self.text : text // ignore: cast_nullable_to_non_nullable
as String,
  ));
}


}

/// @nodoc
mixin _$EventCancelState {

 StateStatus get status; EventCancelResult? get result;
/// Create a copy of EventCancelState
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$EventCancelStateCopyWith<EventCancelState> get copyWith => _$EventCancelStateCopyWithImpl<EventCancelState>(this as EventCancelState, _$identity);



@override
bool operator ==(Object other) {
  final _this = this as EventCancelState;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is EventCancelState&&(identical(other.status, _this.status) || other.status == _this.status)&&(identical(other.result, _this.result) || other.result == _this.result));
}


@override
int get hashCode {
  final _this = this as EventCancelState;
  return Object.hash(runtimeType,_this.status,_this.result);
}

@override
String toString() {
  final _this = this as EventCancelState;
  return 'EventCancelState(status: ${_this.status}, result: ${_this.result})';
}


}

/// @nodoc
abstract mixin class $EventCancelStateCopyWith<$Res>  {
  factory $EventCancelStateCopyWith(EventCancelState value, $Res Function(EventCancelState) _then) = _$EventCancelStateCopyWithImpl;
@useResult
$Res call({
 StateStatus status, EventCancelResult? result
});


$StateStatusCopyWith<$Res> get status;

}
/// @nodoc
class _$EventCancelStateCopyWithImpl<$Res>
    implements $EventCancelStateCopyWith<$Res> {
  _$EventCancelStateCopyWithImpl(this._self, this._then);

  final EventCancelState _self;
  final $Res Function(EventCancelState) _then;

/// Create a copy of EventCancelState
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? status = null,Object? result = freezed,}) {
  return _then(EventCancelState(
status: null == status ? _self.status : status // ignore: cast_nullable_to_non_nullable
as StateStatus,result: freezed == result ? _self.result : result // ignore: cast_nullable_to_non_nullable
as EventCancelResult?,
  ));
}
/// Create a copy of EventCancelState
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


class _EventCancelState implements EventCancelState {
  const _EventCancelState({this.status = const StateStatus.initial(), this.result});
  

@override@JsonKey() final  StateStatus status;
@override final  EventCancelResult? result;

/// Create a copy of EventCancelState
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$EventCancelStateCopyWith<_EventCancelState> get copyWith => __$EventCancelStateCopyWithImpl<_EventCancelState>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _EventCancelState&&(identical(other.status, status) || other.status == status)&&(identical(other.result, result) || other.result == result));
}


@override
int get hashCode {
    return Object.hash(runtimeType,status,result);
}

@override
String toString() {
    return 'EventCancelState(status: $status, result: $result)';
}


}

/// @nodoc
abstract mixin class _$EventCancelStateCopyWith<$Res> implements $EventCancelStateCopyWith<$Res> {
  factory _$EventCancelStateCopyWith(_EventCancelState value, $Res Function(_EventCancelState) _then) = __$EventCancelStateCopyWithImpl;
@override @useResult
$Res call({
 StateStatus status, EventCancelResult? result
});


@override $StateStatusCopyWith<$Res> get status;

}
/// @nodoc
class __$EventCancelStateCopyWithImpl<$Res>
    implements _$EventCancelStateCopyWith<$Res> {
  __$EventCancelStateCopyWithImpl(this._self, this._then);

  final _EventCancelState _self;
  final $Res Function(_EventCancelState) _then;

/// Create a copy of EventCancelState
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? status = null,Object? result = freezed,}) {
  return _then(_EventCancelState(
status: null == status ? _self.status : status // ignore: cast_nullable_to_non_nullable
as StateStatus,result: freezed == result ? _self.result : result // ignore: cast_nullable_to_non_nullable
as EventCancelResult?,
  ));
}

/// Create a copy of EventCancelState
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
