// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'event_calendar_bloc.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format off
T _$identity<T>(T value) => value;
/// @nodoc
mixin _$EventCalendarEvent {

 EventPageDetail get event; String get languageCode;
/// Create a copy of EventCalendarEvent
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$EventCalendarEventCopyWith<EventCalendarEvent> get copyWith => _$EventCalendarEventCopyWithImpl<EventCalendarEvent>(this as EventCalendarEvent, _$identity);



@override
bool operator ==(Object other) {
  final _this = this as EventCalendarEvent;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is EventCalendarEvent&&(identical(other.event, _this.event) || other.event == _this.event)&&(identical(other.languageCode, _this.languageCode) || other.languageCode == _this.languageCode));
}


@override
int get hashCode {
  final _this = this as EventCalendarEvent;
  return Object.hash(runtimeType,_this.event,_this.languageCode);
}

@override
String toString() {
  final _this = this as EventCalendarEvent;
  return 'EventCalendarEvent(event: ${_this.event}, languageCode: ${_this.languageCode})';
}


}

/// @nodoc
abstract mixin class $EventCalendarEventCopyWith<$Res>  {
  factory $EventCalendarEventCopyWith(EventCalendarEvent value, $Res Function(EventCalendarEvent) _then) = _$EventCalendarEventCopyWithImpl;
@useResult
$Res call({
 EventPageDetail event, String languageCode
});




}
/// @nodoc
class _$EventCalendarEventCopyWithImpl<$Res>
    implements $EventCalendarEventCopyWith<$Res> {
  _$EventCalendarEventCopyWithImpl(this._self, this._then);

  final EventCalendarEvent _self;
  final $Res Function(EventCalendarEvent) _then;

/// Create a copy of EventCalendarEvent
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? event = null,Object? languageCode = null,}) {
  return _then(EventCalendarEvent.pressed(
event: null == event ? _self.event : event // ignore: cast_nullable_to_non_nullable
as EventPageDetail,languageCode: null == languageCode ? _self.languageCode : languageCode // ignore: cast_nullable_to_non_nullable
as String,
  ));
}

}



/// @nodoc


class EventCalendarPressed implements EventCalendarEvent {
  const EventCalendarPressed({required this.event, required this.languageCode});
  

@override final  EventPageDetail event;
@override final  String languageCode;

/// Create a copy of EventCalendarEvent
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$EventCalendarPressedCopyWith<EventCalendarPressed> get copyWith => _$EventCalendarPressedCopyWithImpl<EventCalendarPressed>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is EventCalendarPressed&&(identical(other.event, event) || other.event == event)&&(identical(other.languageCode, languageCode) || other.languageCode == languageCode));
}


@override
int get hashCode {
    return Object.hash(runtimeType,event,languageCode);
}

@override
String toString() {
    return 'EventCalendarEvent.pressed(event: $event, languageCode: $languageCode)';
}


}

/// @nodoc
abstract mixin class $EventCalendarPressedCopyWith<$Res> implements $EventCalendarEventCopyWith<$Res> {
  factory $EventCalendarPressedCopyWith(EventCalendarPressed value, $Res Function(EventCalendarPressed) _then) = _$EventCalendarPressedCopyWithImpl;
@override @useResult
$Res call({
 EventPageDetail event, String languageCode
});




}
/// @nodoc
class _$EventCalendarPressedCopyWithImpl<$Res>
    implements $EventCalendarPressedCopyWith<$Res> {
  _$EventCalendarPressedCopyWithImpl(this._self, this._then);

  final EventCalendarPressed _self;
  final $Res Function(EventCalendarPressed) _then;

/// Create a copy of EventCalendarEvent
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? event = null,Object? languageCode = null,}) {
  return _then(EventCalendarPressed(
event: null == event ? _self.event : event // ignore: cast_nullable_to_non_nullable
as EventPageDetail,languageCode: null == languageCode ? _self.languageCode : languageCode // ignore: cast_nullable_to_non_nullable
as String,
  ));
}


}

/// @nodoc
mixin _$EventCalendarState {

 bool get running;/// The last attempt saved the entry.
 bool get added;/// Grows after each attempt: shows its snackbar.
 int get outcomeSerial;
/// Create a copy of EventCalendarState
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$EventCalendarStateCopyWith<EventCalendarState> get copyWith => _$EventCalendarStateCopyWithImpl<EventCalendarState>(this as EventCalendarState, _$identity);



@override
bool operator ==(Object other) {
  final _this = this as EventCalendarState;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is EventCalendarState&&(identical(other.running, _this.running) || other.running == _this.running)&&(identical(other.added, _this.added) || other.added == _this.added)&&(identical(other.outcomeSerial, _this.outcomeSerial) || other.outcomeSerial == _this.outcomeSerial));
}


@override
int get hashCode {
  final _this = this as EventCalendarState;
  return Object.hash(runtimeType,_this.running,_this.added,_this.outcomeSerial);
}

@override
String toString() {
  final _this = this as EventCalendarState;
  return 'EventCalendarState(running: ${_this.running}, added: ${_this.added}, outcomeSerial: ${_this.outcomeSerial})';
}


}

/// @nodoc
abstract mixin class $EventCalendarStateCopyWith<$Res>  {
  factory $EventCalendarStateCopyWith(EventCalendarState value, $Res Function(EventCalendarState) _then) = _$EventCalendarStateCopyWithImpl;
@useResult
$Res call({
 bool running, bool added, int outcomeSerial
});




}
/// @nodoc
class _$EventCalendarStateCopyWithImpl<$Res>
    implements $EventCalendarStateCopyWith<$Res> {
  _$EventCalendarStateCopyWithImpl(this._self, this._then);

  final EventCalendarState _self;
  final $Res Function(EventCalendarState) _then;

/// Create a copy of EventCalendarState
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? running = null,Object? added = null,Object? outcomeSerial = null,}) {
  return _then(EventCalendarState(
running: null == running ? _self.running : running // ignore: cast_nullable_to_non_nullable
as bool,added: null == added ? _self.added : added // ignore: cast_nullable_to_non_nullable
as bool,outcomeSerial: null == outcomeSerial ? _self.outcomeSerial : outcomeSerial // ignore: cast_nullable_to_non_nullable
as int,
  ));
}

}



/// @nodoc


class _EventCalendarState implements EventCalendarState {
  const _EventCalendarState({this.running = false, this.added = false, this.outcomeSerial = 0});
  

@override@JsonKey() final  bool running;
/// The last attempt saved the entry.
@override@JsonKey() final  bool added;
/// Grows after each attempt: shows its snackbar.
@override@JsonKey() final  int outcomeSerial;

/// Create a copy of EventCalendarState
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$EventCalendarStateCopyWith<_EventCalendarState> get copyWith => __$EventCalendarStateCopyWithImpl<_EventCalendarState>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _EventCalendarState&&(identical(other.running, running) || other.running == running)&&(identical(other.added, added) || other.added == added)&&(identical(other.outcomeSerial, outcomeSerial) || other.outcomeSerial == outcomeSerial));
}


@override
int get hashCode {
    return Object.hash(runtimeType,running,added,outcomeSerial);
}

@override
String toString() {
    return 'EventCalendarState(running: $running, added: $added, outcomeSerial: $outcomeSerial)';
}


}

/// @nodoc
abstract mixin class _$EventCalendarStateCopyWith<$Res> implements $EventCalendarStateCopyWith<$Res> {
  factory _$EventCalendarStateCopyWith(_EventCalendarState value, $Res Function(_EventCalendarState) _then) = __$EventCalendarStateCopyWithImpl;
@override @useResult
$Res call({
 bool running, bool added, int outcomeSerial
});




}
/// @nodoc
class __$EventCalendarStateCopyWithImpl<$Res>
    implements _$EventCalendarStateCopyWith<$Res> {
  __$EventCalendarStateCopyWithImpl(this._self, this._then);

  final _EventCalendarState _self;
  final $Res Function(_EventCalendarState) _then;

/// Create a copy of EventCalendarState
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? running = null,Object? added = null,Object? outcomeSerial = null,}) {
  return _then(_EventCalendarState(
running: null == running ? _self.running : running // ignore: cast_nullable_to_non_nullable
as bool,added: null == added ? _self.added : added // ignore: cast_nullable_to_non_nullable
as bool,outcomeSerial: null == outcomeSerial ? _self.outcomeSerial : outcomeSerial // ignore: cast_nullable_to_non_nullable
as int,
  ));
}


}

// dart format on
