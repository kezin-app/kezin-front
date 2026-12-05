// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'automated_decision_bloc.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format off
T _$identity<T>(T value) => value;
/// @nodoc
mixin _$AutomatedDecisionEvent {





@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is AutomatedDecisionEvent);
}


@override
int get hashCode => runtimeType.hashCode;

@override
String toString() {
    return 'AutomatedDecisionEvent()';
}


}

/// @nodoc
class $AutomatedDecisionEventCopyWith<$Res>  {
$AutomatedDecisionEventCopyWith(AutomatedDecisionEvent _, $Res Function(AutomatedDecisionEvent) __);
}



/// @nodoc


class AutomatedDecisionStarted implements AutomatedDecisionEvent {
  const AutomatedDecisionStarted();
  






@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is AutomatedDecisionStarted);
}


@override
int get hashCode => runtimeType.hashCode;

@override
String toString() {
    return 'AutomatedDecisionEvent.started()';
}


}




/// @nodoc
mixin _$AutomatedDecisionState {

 StateStatus get status;/// Retry after a failed load is running: the error stays on screen
/// with its Retry button loading.
 bool get retrying; AutomatedDecision? get decision;
/// Create a copy of AutomatedDecisionState
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$AutomatedDecisionStateCopyWith<AutomatedDecisionState> get copyWith => _$AutomatedDecisionStateCopyWithImpl<AutomatedDecisionState>(this as AutomatedDecisionState, _$identity);



@override
bool operator ==(Object other) {
  final _this = this as AutomatedDecisionState;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is AutomatedDecisionState&&(identical(other.status, _this.status) || other.status == _this.status)&&(identical(other.retrying, _this.retrying) || other.retrying == _this.retrying)&&(identical(other.decision, _this.decision) || other.decision == _this.decision));
}


@override
int get hashCode {
  final _this = this as AutomatedDecisionState;
  return Object.hash(runtimeType,_this.status,_this.retrying,_this.decision);
}

@override
String toString() {
  final _this = this as AutomatedDecisionState;
  return 'AutomatedDecisionState(status: ${_this.status}, retrying: ${_this.retrying}, decision: ${_this.decision})';
}


}

/// @nodoc
abstract mixin class $AutomatedDecisionStateCopyWith<$Res>  {
  factory $AutomatedDecisionStateCopyWith(AutomatedDecisionState value, $Res Function(AutomatedDecisionState) _then) = _$AutomatedDecisionStateCopyWithImpl;
@useResult
$Res call({
 StateStatus status, bool retrying, AutomatedDecision? decision
});


$StateStatusCopyWith<$Res> get status;

}
/// @nodoc
class _$AutomatedDecisionStateCopyWithImpl<$Res>
    implements $AutomatedDecisionStateCopyWith<$Res> {
  _$AutomatedDecisionStateCopyWithImpl(this._self, this._then);

  final AutomatedDecisionState _self;
  final $Res Function(AutomatedDecisionState) _then;

/// Create a copy of AutomatedDecisionState
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? status = null,Object? retrying = null,Object? decision = freezed,}) {
  return _then(AutomatedDecisionState(
status: null == status ? _self.status : status // ignore: cast_nullable_to_non_nullable
as StateStatus,retrying: null == retrying ? _self.retrying : retrying // ignore: cast_nullable_to_non_nullable
as bool,decision: freezed == decision ? _self.decision : decision // ignore: cast_nullable_to_non_nullable
as AutomatedDecision?,
  ));
}
/// Create a copy of AutomatedDecisionState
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


class _AutomatedDecisionState implements AutomatedDecisionState {
  const _AutomatedDecisionState({this.status = const StateStatus.initial(), this.retrying = false, this.decision});
  

@override@JsonKey() final  StateStatus status;
/// Retry after a failed load is running: the error stays on screen
/// with its Retry button loading.
@override@JsonKey() final  bool retrying;
@override final  AutomatedDecision? decision;

/// Create a copy of AutomatedDecisionState
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$AutomatedDecisionStateCopyWith<_AutomatedDecisionState> get copyWith => __$AutomatedDecisionStateCopyWithImpl<_AutomatedDecisionState>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _AutomatedDecisionState&&(identical(other.status, status) || other.status == status)&&(identical(other.retrying, retrying) || other.retrying == retrying)&&(identical(other.decision, decision) || other.decision == decision));
}


@override
int get hashCode {
    return Object.hash(runtimeType,status,retrying,decision);
}

@override
String toString() {
    return 'AutomatedDecisionState(status: $status, retrying: $retrying, decision: $decision)';
}


}

/// @nodoc
abstract mixin class _$AutomatedDecisionStateCopyWith<$Res> implements $AutomatedDecisionStateCopyWith<$Res> {
  factory _$AutomatedDecisionStateCopyWith(_AutomatedDecisionState value, $Res Function(_AutomatedDecisionState) _then) = __$AutomatedDecisionStateCopyWithImpl;
@override @useResult
$Res call({
 StateStatus status, bool retrying, AutomatedDecision? decision
});


@override $StateStatusCopyWith<$Res> get status;

}
/// @nodoc
class __$AutomatedDecisionStateCopyWithImpl<$Res>
    implements _$AutomatedDecisionStateCopyWith<$Res> {
  __$AutomatedDecisionStateCopyWithImpl(this._self, this._then);

  final _AutomatedDecisionState _self;
  final $Res Function(_AutomatedDecisionState) _then;

/// Create a copy of AutomatedDecisionState
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? status = null,Object? retrying = null,Object? decision = freezed,}) {
  return _then(_AutomatedDecisionState(
status: null == status ? _self.status : status // ignore: cast_nullable_to_non_nullable
as StateStatus,retrying: null == retrying ? _self.retrying : retrying // ignore: cast_nullable_to_non_nullable
as bool,decision: freezed == decision ? _self.decision : decision // ignore: cast_nullable_to_non_nullable
as AutomatedDecision?,
  ));
}

/// Create a copy of AutomatedDecisionState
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
