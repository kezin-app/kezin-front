// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'event_qr_bloc.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format off
T _$identity<T>(T value) => value;
/// @nodoc
mixin _$EventQrEvent {





@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is EventQrEvent);
}


@override
int get hashCode => runtimeType.hashCode;

@override
String toString() {
    return 'EventQrEvent()';
}


}

/// @nodoc
class $EventQrEventCopyWith<$Res>  {
$EventQrEventCopyWith(EventQrEvent _, $Res Function(EventQrEvent) __);
}



/// @nodoc


class EventQrStarted implements EventQrEvent {
  const EventQrStarted();
  






@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is EventQrStarted);
}


@override
int get hashCode => runtimeType.hashCode;

@override
String toString() {
    return 'EventQrEvent.started()';
}


}




/// @nodoc


class EventQrRetried implements EventQrEvent {
  const EventQrRetried();
  






@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is EventQrRetried);
}


@override
int get hashCode => runtimeType.hashCode;

@override
String toString() {
    return 'EventQrEvent.retried()';
}


}




/// @nodoc


class EventQrRefreshed implements EventQrEvent {
  const EventQrRefreshed();
  






@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is EventQrRefreshed);
}


@override
int get hashCode => runtimeType.hashCode;

@override
String toString() {
    return 'EventQrEvent.refreshed()';
}


}




/// @nodoc
mixin _$EventQrState {

 StateStatus get status;/// Set only with a successful load.
 EventQrView? get view;/// A retry after an error runs: the error stays on screen and its Retry
/// button shows its loading state.
 bool get retrying;
/// Create a copy of EventQrState
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$EventQrStateCopyWith<EventQrState> get copyWith => _$EventQrStateCopyWithImpl<EventQrState>(this as EventQrState, _$identity);



@override
bool operator ==(Object other) {
  final _this = this as EventQrState;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is EventQrState&&(identical(other.status, _this.status) || other.status == _this.status)&&(identical(other.view, _this.view) || other.view == _this.view)&&(identical(other.retrying, _this.retrying) || other.retrying == _this.retrying));
}


@override
int get hashCode {
  final _this = this as EventQrState;
  return Object.hash(runtimeType,_this.status,_this.view,_this.retrying);
}

@override
String toString() {
  final _this = this as EventQrState;
  return 'EventQrState(status: ${_this.status}, view: ${_this.view}, retrying: ${_this.retrying})';
}


}

/// @nodoc
abstract mixin class $EventQrStateCopyWith<$Res>  {
  factory $EventQrStateCopyWith(EventQrState value, $Res Function(EventQrState) _then) = _$EventQrStateCopyWithImpl;
@useResult
$Res call({
 StateStatus status, EventQrView? view, bool retrying
});


$StateStatusCopyWith<$Res> get status;

}
/// @nodoc
class _$EventQrStateCopyWithImpl<$Res>
    implements $EventQrStateCopyWith<$Res> {
  _$EventQrStateCopyWithImpl(this._self, this._then);

  final EventQrState _self;
  final $Res Function(EventQrState) _then;

/// Create a copy of EventQrState
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? status = null,Object? view = freezed,Object? retrying = null,}) {
  return _then(EventQrState(
status: null == status ? _self.status : status // ignore: cast_nullable_to_non_nullable
as StateStatus,view: freezed == view ? _self.view : view // ignore: cast_nullable_to_non_nullable
as EventQrView?,retrying: null == retrying ? _self.retrying : retrying // ignore: cast_nullable_to_non_nullable
as bool,
  ));
}
/// Create a copy of EventQrState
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


class _EventQrState implements EventQrState {
  const _EventQrState({this.status = const StateStatus.initial(), this.view, this.retrying = false});
  

@override@JsonKey() final  StateStatus status;
/// Set only with a successful load.
@override final  EventQrView? view;
/// A retry after an error runs: the error stays on screen and its Retry
/// button shows its loading state.
@override@JsonKey() final  bool retrying;

/// Create a copy of EventQrState
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$EventQrStateCopyWith<_EventQrState> get copyWith => __$EventQrStateCopyWithImpl<_EventQrState>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _EventQrState&&(identical(other.status, status) || other.status == status)&&(identical(other.view, view) || other.view == view)&&(identical(other.retrying, retrying) || other.retrying == retrying));
}


@override
int get hashCode {
    return Object.hash(runtimeType,status,view,retrying);
}

@override
String toString() {
    return 'EventQrState(status: $status, view: $view, retrying: $retrying)';
}


}

/// @nodoc
abstract mixin class _$EventQrStateCopyWith<$Res> implements $EventQrStateCopyWith<$Res> {
  factory _$EventQrStateCopyWith(_EventQrState value, $Res Function(_EventQrState) _then) = __$EventQrStateCopyWithImpl;
@override @useResult
$Res call({
 StateStatus status, EventQrView? view, bool retrying
});


@override $StateStatusCopyWith<$Res> get status;

}
/// @nodoc
class __$EventQrStateCopyWithImpl<$Res>
    implements _$EventQrStateCopyWith<$Res> {
  __$EventQrStateCopyWithImpl(this._self, this._then);

  final _EventQrState _self;
  final $Res Function(_EventQrState) _then;

/// Create a copy of EventQrState
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? status = null,Object? view = freezed,Object? retrying = null,}) {
  return _then(_EventQrState(
status: null == status ? _self.status : status // ignore: cast_nullable_to_non_nullable
as StateStatus,view: freezed == view ? _self.view : view // ignore: cast_nullable_to_non_nullable
as EventQrView?,retrying: null == retrying ? _self.retrying : retrying // ignore: cast_nullable_to_non_nullable
as bool,
  ));
}

/// Create a copy of EventQrState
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
