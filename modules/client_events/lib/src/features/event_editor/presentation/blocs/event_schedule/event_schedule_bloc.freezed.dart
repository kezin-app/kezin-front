// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'event_schedule_bloc.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format off
T _$identity<T>(T value) => value;
/// @nodoc
mixin _$EventScheduleEvent {

 EventScheduleChange get change;
/// Create a copy of EventScheduleEvent
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$EventScheduleEventCopyWith<EventScheduleEvent> get copyWith => _$EventScheduleEventCopyWithImpl<EventScheduleEvent>(this as EventScheduleEvent, _$identity);



@override
bool operator ==(Object other) {
  final _this = this as EventScheduleEvent;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is EventScheduleEvent&&(identical(other.change, _this.change) || other.change == _this.change));
}


@override
int get hashCode {
  final _this = this as EventScheduleEvent;
  return Object.hash(runtimeType,_this.change);
}

@override
String toString() {
  final _this = this as EventScheduleEvent;
  return 'EventScheduleEvent(change: ${_this.change})';
}


}

/// @nodoc
abstract mixin class $EventScheduleEventCopyWith<$Res>  {
  factory $EventScheduleEventCopyWith(EventScheduleEvent value, $Res Function(EventScheduleEvent) _then) = _$EventScheduleEventCopyWithImpl;
@useResult
$Res call({
 EventScheduleChange change
});




}
/// @nodoc
class _$EventScheduleEventCopyWithImpl<$Res>
    implements $EventScheduleEventCopyWith<$Res> {
  _$EventScheduleEventCopyWithImpl(this._self, this._then);

  final EventScheduleEvent _self;
  final $Res Function(EventScheduleEvent) _then;

/// Create a copy of EventScheduleEvent
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? change = null,}) {
  return _then(EventScheduleEvent.changed(
null == change ? _self.change : change // ignore: cast_nullable_to_non_nullable
as EventScheduleChange,
  ));
}

}



/// @nodoc


class _Changed implements EventScheduleEvent {
  const _Changed(this.change);
  

@override final  EventScheduleChange change;

/// Create a copy of EventScheduleEvent
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$ChangedCopyWith<_Changed> get copyWith => __$ChangedCopyWithImpl<_Changed>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _Changed&&(identical(other.change, change) || other.change == change));
}


@override
int get hashCode {
    return Object.hash(runtimeType,change);
}

@override
String toString() {
    return 'EventScheduleEvent.changed(change: $change)';
}


}

/// @nodoc
abstract mixin class _$ChangedCopyWith<$Res> implements $EventScheduleEventCopyWith<$Res> {
  factory _$ChangedCopyWith(_Changed value, $Res Function(_Changed) _then) = __$ChangedCopyWithImpl;
@override @useResult
$Res call({
 EventScheduleChange change
});




}
/// @nodoc
class __$ChangedCopyWithImpl<$Res>
    implements _$ChangedCopyWith<$Res> {
  __$ChangedCopyWithImpl(this._self, this._then);

  final _Changed _self;
  final $Res Function(_Changed) _then;

/// Create a copy of EventScheduleEvent
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? change = null,}) {
  return _then(_Changed(
null == change ? _self.change : change // ignore: cast_nullable_to_non_nullable
as EventScheduleChange,
  ));
}


}

/// @nodoc
mixin _$EventScheduleState {

 EventSchedule get schedule;/// False until the sheet read the Draft's instants.
 bool get ready;
/// Create a copy of EventScheduleState
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$EventScheduleStateCopyWith<EventScheduleState> get copyWith => _$EventScheduleStateCopyWithImpl<EventScheduleState>(this as EventScheduleState, _$identity);



@override
bool operator ==(Object other) {
  final _this = this as EventScheduleState;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is EventScheduleState&&(identical(other.schedule, _this.schedule) || other.schedule == _this.schedule)&&(identical(other.ready, _this.ready) || other.ready == _this.ready));
}


@override
int get hashCode {
  final _this = this as EventScheduleState;
  return Object.hash(runtimeType,_this.schedule,_this.ready);
}

@override
String toString() {
  final _this = this as EventScheduleState;
  return 'EventScheduleState(schedule: ${_this.schedule}, ready: ${_this.ready})';
}


}

/// @nodoc
abstract mixin class $EventScheduleStateCopyWith<$Res>  {
  factory $EventScheduleStateCopyWith(EventScheduleState value, $Res Function(EventScheduleState) _then) = _$EventScheduleStateCopyWithImpl;
@useResult
$Res call({
 EventSchedule schedule, bool ready
});




}
/// @nodoc
class _$EventScheduleStateCopyWithImpl<$Res>
    implements $EventScheduleStateCopyWith<$Res> {
  _$EventScheduleStateCopyWithImpl(this._self, this._then);

  final EventScheduleState _self;
  final $Res Function(EventScheduleState) _then;

/// Create a copy of EventScheduleState
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? schedule = null,Object? ready = null,}) {
  return _then(EventScheduleState(
schedule: null == schedule ? _self.schedule : schedule // ignore: cast_nullable_to_non_nullable
as EventSchedule,ready: null == ready ? _self.ready : ready // ignore: cast_nullable_to_non_nullable
as bool,
  ));
}

}



/// @nodoc


class _EventScheduleState implements EventScheduleState {
  const _EventScheduleState({this.schedule = const EventSchedule(), this.ready = false});
  

@override@JsonKey() final  EventSchedule schedule;
/// False until the sheet read the Draft's instants.
@override@JsonKey() final  bool ready;

/// Create a copy of EventScheduleState
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$EventScheduleStateCopyWith<_EventScheduleState> get copyWith => __$EventScheduleStateCopyWithImpl<_EventScheduleState>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _EventScheduleState&&(identical(other.schedule, schedule) || other.schedule == schedule)&&(identical(other.ready, ready) || other.ready == ready));
}


@override
int get hashCode {
    return Object.hash(runtimeType,schedule,ready);
}

@override
String toString() {
    return 'EventScheduleState(schedule: $schedule, ready: $ready)';
}


}

/// @nodoc
abstract mixin class _$EventScheduleStateCopyWith<$Res> implements $EventScheduleStateCopyWith<$Res> {
  factory _$EventScheduleStateCopyWith(_EventScheduleState value, $Res Function(_EventScheduleState) _then) = __$EventScheduleStateCopyWithImpl;
@override @useResult
$Res call({
 EventSchedule schedule, bool ready
});




}
/// @nodoc
class __$EventScheduleStateCopyWithImpl<$Res>
    implements _$EventScheduleStateCopyWith<$Res> {
  __$EventScheduleStateCopyWithImpl(this._self, this._then);

  final _EventScheduleState _self;
  final $Res Function(_EventScheduleState) _then;

/// Create a copy of EventScheduleState
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? schedule = null,Object? ready = null,}) {
  return _then(_EventScheduleState(
schedule: null == schedule ? _self.schedule : schedule // ignore: cast_nullable_to_non_nullable
as EventSchedule,ready: null == ready ? _self.ready : ready // ignore: cast_nullable_to_non_nullable
as bool,
  ));
}


}

// dart format on
