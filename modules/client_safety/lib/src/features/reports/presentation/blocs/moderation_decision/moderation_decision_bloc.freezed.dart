// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'moderation_decision_bloc.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format off
T _$identity<T>(T value) => value;
/// @nodoc
mixin _$ModerationDecisionEvent {





@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is ModerationDecisionEvent);
}


@override
int get hashCode => runtimeType.hashCode;

@override
String toString() {
    return 'ModerationDecisionEvent()';
}


}

/// @nodoc
class $ModerationDecisionEventCopyWith<$Res>  {
$ModerationDecisionEventCopyWith(ModerationDecisionEvent _, $Res Function(ModerationDecisionEvent) __);
}



/// @nodoc


class ModerationDecisionStarted implements ModerationDecisionEvent {
  const ModerationDecisionStarted();
  






@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is ModerationDecisionStarted);
}


@override
int get hashCode => runtimeType.hashCode;

@override
String toString() {
    return 'ModerationDecisionEvent.started()';
}


}




/// @nodoc
mixin _$ModerationDecisionState {

 StateStatus get status;/// Retry after a failed load is running: the error stays on screen
/// with its Retry button loading.
 bool get retrying; ModerationDecision? get decision;
/// Create a copy of ModerationDecisionState
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$ModerationDecisionStateCopyWith<ModerationDecisionState> get copyWith => _$ModerationDecisionStateCopyWithImpl<ModerationDecisionState>(this as ModerationDecisionState, _$identity);



@override
bool operator ==(Object other) {
  final _this = this as ModerationDecisionState;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is ModerationDecisionState&&(identical(other.status, _this.status) || other.status == _this.status)&&(identical(other.retrying, _this.retrying) || other.retrying == _this.retrying)&&(identical(other.decision, _this.decision) || other.decision == _this.decision));
}


@override
int get hashCode {
  final _this = this as ModerationDecisionState;
  return Object.hash(runtimeType,_this.status,_this.retrying,_this.decision);
}

@override
String toString() {
  final _this = this as ModerationDecisionState;
  return 'ModerationDecisionState(status: ${_this.status}, retrying: ${_this.retrying}, decision: ${_this.decision})';
}


}

/// @nodoc
abstract mixin class $ModerationDecisionStateCopyWith<$Res>  {
  factory $ModerationDecisionStateCopyWith(ModerationDecisionState value, $Res Function(ModerationDecisionState) _then) = _$ModerationDecisionStateCopyWithImpl;
@useResult
$Res call({
 StateStatus status, bool retrying, ModerationDecision? decision
});


$StateStatusCopyWith<$Res> get status;

}
/// @nodoc
class _$ModerationDecisionStateCopyWithImpl<$Res>
    implements $ModerationDecisionStateCopyWith<$Res> {
  _$ModerationDecisionStateCopyWithImpl(this._self, this._then);

  final ModerationDecisionState _self;
  final $Res Function(ModerationDecisionState) _then;

/// Create a copy of ModerationDecisionState
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? status = null,Object? retrying = null,Object? decision = freezed,}) {
  return _then(ModerationDecisionState(
status: null == status ? _self.status : status // ignore: cast_nullable_to_non_nullable
as StateStatus,retrying: null == retrying ? _self.retrying : retrying // ignore: cast_nullable_to_non_nullable
as bool,decision: freezed == decision ? _self.decision : decision // ignore: cast_nullable_to_non_nullable
as ModerationDecision?,
  ));
}
/// Create a copy of ModerationDecisionState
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


class _ModerationDecisionState implements ModerationDecisionState {
  const _ModerationDecisionState({this.status = const StateStatus.initial(), this.retrying = false, this.decision});
  

@override@JsonKey() final  StateStatus status;
/// Retry after a failed load is running: the error stays on screen
/// with its Retry button loading.
@override@JsonKey() final  bool retrying;
@override final  ModerationDecision? decision;

/// Create a copy of ModerationDecisionState
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$ModerationDecisionStateCopyWith<_ModerationDecisionState> get copyWith => __$ModerationDecisionStateCopyWithImpl<_ModerationDecisionState>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _ModerationDecisionState&&(identical(other.status, status) || other.status == status)&&(identical(other.retrying, retrying) || other.retrying == retrying)&&(identical(other.decision, decision) || other.decision == decision));
}


@override
int get hashCode {
    return Object.hash(runtimeType,status,retrying,decision);
}

@override
String toString() {
    return 'ModerationDecisionState(status: $status, retrying: $retrying, decision: $decision)';
}


}

/// @nodoc
abstract mixin class _$ModerationDecisionStateCopyWith<$Res> implements $ModerationDecisionStateCopyWith<$Res> {
  factory _$ModerationDecisionStateCopyWith(_ModerationDecisionState value, $Res Function(_ModerationDecisionState) _then) = __$ModerationDecisionStateCopyWithImpl;
@override @useResult
$Res call({
 StateStatus status, bool retrying, ModerationDecision? decision
});


@override $StateStatusCopyWith<$Res> get status;

}
/// @nodoc
class __$ModerationDecisionStateCopyWithImpl<$Res>
    implements _$ModerationDecisionStateCopyWith<$Res> {
  __$ModerationDecisionStateCopyWithImpl(this._self, this._then);

  final _ModerationDecisionState _self;
  final $Res Function(_ModerationDecisionState) _then;

/// Create a copy of ModerationDecisionState
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? status = null,Object? retrying = null,Object? decision = freezed,}) {
  return _then(_ModerationDecisionState(
status: null == status ? _self.status : status // ignore: cast_nullable_to_non_nullable
as StateStatus,retrying: null == retrying ? _self.retrying : retrying // ignore: cast_nullable_to_non_nullable
as bool,decision: freezed == decision ? _self.decision : decision // ignore: cast_nullable_to_non_nullable
as ModerationDecision?,
  ));
}

/// Create a copy of ModerationDecisionState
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
