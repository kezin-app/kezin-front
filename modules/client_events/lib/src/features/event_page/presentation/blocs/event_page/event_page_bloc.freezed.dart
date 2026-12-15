// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'event_page_bloc.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format off
T _$identity<T>(T value) => value;
/// @nodoc
mixin _$EventPageEvent {





@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is EventPageEvent);
}


@override
int get hashCode => runtimeType.hashCode;

@override
String toString() {
    return 'EventPageEvent()';
}


}

/// @nodoc
class $EventPageEventCopyWith<$Res>  {
$EventPageEventCopyWith(EventPageEvent _, $Res Function(EventPageEvent) __);
}



/// @nodoc


class EventPageStarted implements EventPageEvent {
  const EventPageStarted();
  






@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is EventPageStarted);
}


@override
int get hashCode => runtimeType.hashCode;

@override
String toString() {
    return 'EventPageEvent.started()';
}


}




/// @nodoc


class EventPageRetried implements EventPageEvent {
  const EventPageRetried();
  






@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is EventPageRetried);
}


@override
int get hashCode => runtimeType.hashCode;

@override
String toString() {
    return 'EventPageEvent.retried()';
}


}




/// @nodoc


class EventPageRefreshed implements EventPageEvent {
  const EventPageRefreshed();
  






@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is EventPageRefreshed);
}


@override
int get hashCode => runtimeType.hashCode;

@override
String toString() {
    return 'EventPageEvent.refreshed()';
}


}




/// @nodoc


class EventPageViewerChanged implements EventPageEvent {
  const EventPageViewerChanged();
  






@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is EventPageViewerChanged);
}


@override
int get hashCode => runtimeType.hashCode;

@override
String toString() {
    return 'EventPageEvent.viewerChanged()';
}


}




/// @nodoc
mixin _$EventPageState {

 StateStatus get status;/// Set only with a successful load.
 EventPageDetail? get event;/// A retry after an error runs: the error stays on screen and its Retry
/// button shows its loading state.
 bool get retrying;
/// Create a copy of EventPageState
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$EventPageStateCopyWith<EventPageState> get copyWith => _$EventPageStateCopyWithImpl<EventPageState>(this as EventPageState, _$identity);



@override
bool operator ==(Object other) {
  final _this = this as EventPageState;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is EventPageState&&(identical(other.status, _this.status) || other.status == _this.status)&&(identical(other.event, _this.event) || other.event == _this.event)&&(identical(other.retrying, _this.retrying) || other.retrying == _this.retrying));
}


@override
int get hashCode {
  final _this = this as EventPageState;
  return Object.hash(runtimeType,_this.status,_this.event,_this.retrying);
}

@override
String toString() {
  final _this = this as EventPageState;
  return 'EventPageState(status: ${_this.status}, event: ${_this.event}, retrying: ${_this.retrying})';
}


}

/// @nodoc
abstract mixin class $EventPageStateCopyWith<$Res>  {
  factory $EventPageStateCopyWith(EventPageState value, $Res Function(EventPageState) _then) = _$EventPageStateCopyWithImpl;
@useResult
$Res call({
 StateStatus status, EventPageDetail? event, bool retrying
});


$StateStatusCopyWith<$Res> get status;

}
/// @nodoc
class _$EventPageStateCopyWithImpl<$Res>
    implements $EventPageStateCopyWith<$Res> {
  _$EventPageStateCopyWithImpl(this._self, this._then);

  final EventPageState _self;
  final $Res Function(EventPageState) _then;

/// Create a copy of EventPageState
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? status = null,Object? event = freezed,Object? retrying = null,}) {
  return _then(EventPageState(
status: null == status ? _self.status : status // ignore: cast_nullable_to_non_nullable
as StateStatus,event: freezed == event ? _self.event : event // ignore: cast_nullable_to_non_nullable
as EventPageDetail?,retrying: null == retrying ? _self.retrying : retrying // ignore: cast_nullable_to_non_nullable
as bool,
  ));
}
/// Create a copy of EventPageState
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


class _EventPageState implements EventPageState {
  const _EventPageState({this.status = const StateStatus.initial(), this.event, this.retrying = false});
  

@override@JsonKey() final  StateStatus status;
/// Set only with a successful load.
@override final  EventPageDetail? event;
/// A retry after an error runs: the error stays on screen and its Retry
/// button shows its loading state.
@override@JsonKey() final  bool retrying;

/// Create a copy of EventPageState
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$EventPageStateCopyWith<_EventPageState> get copyWith => __$EventPageStateCopyWithImpl<_EventPageState>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _EventPageState&&(identical(other.status, status) || other.status == status)&&(identical(other.event, event) || other.event == event)&&(identical(other.retrying, retrying) || other.retrying == retrying));
}


@override
int get hashCode {
    return Object.hash(runtimeType,status,event,retrying);
}

@override
String toString() {
    return 'EventPageState(status: $status, event: $event, retrying: $retrying)';
}


}

/// @nodoc
abstract mixin class _$EventPageStateCopyWith<$Res> implements $EventPageStateCopyWith<$Res> {
  factory _$EventPageStateCopyWith(_EventPageState value, $Res Function(_EventPageState) _then) = __$EventPageStateCopyWithImpl;
@override @useResult
$Res call({
 StateStatus status, EventPageDetail? event, bool retrying
});


@override $StateStatusCopyWith<$Res> get status;

}
/// @nodoc
class __$EventPageStateCopyWithImpl<$Res>
    implements _$EventPageStateCopyWith<$Res> {
  __$EventPageStateCopyWithImpl(this._self, this._then);

  final _EventPageState _self;
  final $Res Function(_EventPageState) _then;

/// Create a copy of EventPageState
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? status = null,Object? event = freezed,Object? retrying = null,}) {
  return _then(_EventPageState(
status: null == status ? _self.status : status // ignore: cast_nullable_to_non_nullable
as StateStatus,event: freezed == event ? _self.event : event // ignore: cast_nullable_to_non_nullable
as EventPageDetail?,retrying: null == retrying ? _self.retrying : retrying // ignore: cast_nullable_to_non_nullable
as bool,
  ));
}

/// Create a copy of EventPageState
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
