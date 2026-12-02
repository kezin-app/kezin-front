// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'scanner_bloc.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format off
T _$identity<T>(T value) => value;
/// @nodoc
mixin _$ScannerEvent {





@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is ScannerEvent);
}


@override
int get hashCode => runtimeType.hashCode;

@override
String toString() {
    return 'ScannerEvent()';
}


}

/// @nodoc
class $ScannerEventCopyWith<$Res>  {
$ScannerEventCopyWith(ScannerEvent _, $Res Function(ScannerEvent) __);
}



/// @nodoc


class ScannerCodeRead implements ScannerEvent {
  const ScannerCodeRead(this.token);
  

 final  String token;

/// Create a copy of ScannerEvent
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$ScannerCodeReadCopyWith<ScannerCodeRead> get copyWith => _$ScannerCodeReadCopyWithImpl<ScannerCodeRead>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is ScannerCodeRead&&(identical(other.token, token) || other.token == token));
}


@override
int get hashCode {
    return Object.hash(runtimeType,token);
}

@override
String toString() {
    return 'ScannerEvent.codeRead(token: $token)';
}


}

/// @nodoc
abstract mixin class $ScannerCodeReadCopyWith<$Res> implements $ScannerEventCopyWith<$Res> {
  factory $ScannerCodeReadCopyWith(ScannerCodeRead value, $Res Function(ScannerCodeRead) _then) = _$ScannerCodeReadCopyWithImpl;
@useResult
$Res call({
 String token
});




}
/// @nodoc
class _$ScannerCodeReadCopyWithImpl<$Res>
    implements $ScannerCodeReadCopyWith<$Res> {
  _$ScannerCodeReadCopyWithImpl(this._self, this._then);

  final ScannerCodeRead _self;
  final $Res Function(ScannerCodeRead) _then;

/// Create a copy of ScannerEvent
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') $Res call({Object? token = null,}) {
  return _then(ScannerCodeRead(
null == token ? _self.token : token // ignore: cast_nullable_to_non_nullable
as String,
  ));
}


}

/// @nodoc


class ScannerJoinConfirmed implements ScannerEvent {
  const ScannerJoinConfirmed(this.gate);
  

 final  BeforeFirstJoinGate gate;

/// Create a copy of ScannerEvent
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$ScannerJoinConfirmedCopyWith<ScannerJoinConfirmed> get copyWith => _$ScannerJoinConfirmedCopyWithImpl<ScannerJoinConfirmed>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is ScannerJoinConfirmed&&(identical(other.gate, gate) || other.gate == gate));
}


@override
int get hashCode {
    return Object.hash(runtimeType,gate);
}

@override
String toString() {
    return 'ScannerEvent.joinConfirmed(gate: $gate)';
}


}

/// @nodoc
abstract mixin class $ScannerJoinConfirmedCopyWith<$Res> implements $ScannerEventCopyWith<$Res> {
  factory $ScannerJoinConfirmedCopyWith(ScannerJoinConfirmed value, $Res Function(ScannerJoinConfirmed) _then) = _$ScannerJoinConfirmedCopyWithImpl;
@useResult
$Res call({
 BeforeFirstJoinGate gate
});




}
/// @nodoc
class _$ScannerJoinConfirmedCopyWithImpl<$Res>
    implements $ScannerJoinConfirmedCopyWith<$Res> {
  _$ScannerJoinConfirmedCopyWithImpl(this._self, this._then);

  final ScannerJoinConfirmed _self;
  final $Res Function(ScannerJoinConfirmed) _then;

/// Create a copy of ScannerEvent
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') $Res call({Object? gate = null,}) {
  return _then(ScannerJoinConfirmed(
null == gate ? _self.gate : gate // ignore: cast_nullable_to_non_nullable
as BeforeFirstJoinGate,
  ));
}


}

/// @nodoc


class ScannerRestarted implements ScannerEvent {
  const ScannerRestarted();
  






@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is ScannerRestarted);
}


@override
int get hashCode => runtimeType.hashCode;

@override
String toString() {
    return 'ScannerEvent.restarted()';
}


}




/// @nodoc
mixin _$ScannerState {

 ScannerPhase get phase; ScanOutcome? get outcome; Failure? get failure;/// The code read while [ScannerPhase.joinOffer] waits for the answer.
 String? get token;
/// Create a copy of ScannerState
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$ScannerStateCopyWith<ScannerState> get copyWith => _$ScannerStateCopyWithImpl<ScannerState>(this as ScannerState, _$identity);



@override
bool operator ==(Object other) {
  final _this = this as ScannerState;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is ScannerState&&(identical(other.phase, _this.phase) || other.phase == _this.phase)&&(identical(other.outcome, _this.outcome) || other.outcome == _this.outcome)&&(identical(other.failure, _this.failure) || other.failure == _this.failure)&&(identical(other.token, _this.token) || other.token == _this.token));
}


@override
int get hashCode {
  final _this = this as ScannerState;
  return Object.hash(runtimeType,_this.phase,_this.outcome,_this.failure,_this.token);
}

@override
String toString() {
  final _this = this as ScannerState;
  return 'ScannerState(phase: ${_this.phase}, outcome: ${_this.outcome}, failure: ${_this.failure}, token: ${_this.token})';
}


}

/// @nodoc
abstract mixin class $ScannerStateCopyWith<$Res>  {
  factory $ScannerStateCopyWith(ScannerState value, $Res Function(ScannerState) _then) = _$ScannerStateCopyWithImpl;
@useResult
$Res call({
 ScannerPhase phase, ScanOutcome? outcome, Failure? failure, String? token
});




}
/// @nodoc
class _$ScannerStateCopyWithImpl<$Res>
    implements $ScannerStateCopyWith<$Res> {
  _$ScannerStateCopyWithImpl(this._self, this._then);

  final ScannerState _self;
  final $Res Function(ScannerState) _then;

/// Create a copy of ScannerState
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? phase = null,Object? outcome = freezed,Object? failure = freezed,Object? token = freezed,}) {
  return _then(ScannerState(
phase: null == phase ? _self.phase : phase // ignore: cast_nullable_to_non_nullable
as ScannerPhase,outcome: freezed == outcome ? _self.outcome : outcome // ignore: cast_nullable_to_non_nullable
as ScanOutcome?,failure: freezed == failure ? _self.failure : failure // ignore: cast_nullable_to_non_nullable
as Failure?,token: freezed == token ? _self.token : token // ignore: cast_nullable_to_non_nullable
as String?,
  ));
}

}



/// @nodoc


class _ScannerState implements ScannerState {
  const _ScannerState({this.phase = ScannerPhase.scanning, this.outcome, this.failure, this.token});
  

@override@JsonKey() final  ScannerPhase phase;
@override final  ScanOutcome? outcome;
@override final  Failure? failure;
/// The code read while [ScannerPhase.joinOffer] waits for the answer.
@override final  String? token;

/// Create a copy of ScannerState
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$ScannerStateCopyWith<_ScannerState> get copyWith => __$ScannerStateCopyWithImpl<_ScannerState>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _ScannerState&&(identical(other.phase, phase) || other.phase == phase)&&(identical(other.outcome, outcome) || other.outcome == outcome)&&(identical(other.failure, failure) || other.failure == failure)&&(identical(other.token, token) || other.token == token));
}


@override
int get hashCode {
    return Object.hash(runtimeType,phase,outcome,failure,token);
}

@override
String toString() {
    return 'ScannerState(phase: $phase, outcome: $outcome, failure: $failure, token: $token)';
}


}

/// @nodoc
abstract mixin class _$ScannerStateCopyWith<$Res> implements $ScannerStateCopyWith<$Res> {
  factory _$ScannerStateCopyWith(_ScannerState value, $Res Function(_ScannerState) _then) = __$ScannerStateCopyWithImpl;
@override @useResult
$Res call({
 ScannerPhase phase, ScanOutcome? outcome, Failure? failure, String? token
});




}
/// @nodoc
class __$ScannerStateCopyWithImpl<$Res>
    implements _$ScannerStateCopyWith<$Res> {
  __$ScannerStateCopyWithImpl(this._self, this._then);

  final _ScannerState _self;
  final $Res Function(_ScannerState) _then;

/// Create a copy of ScannerState
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? phase = null,Object? outcome = freezed,Object? failure = freezed,Object? token = freezed,}) {
  return _then(_ScannerState(
phase: null == phase ? _self.phase : phase // ignore: cast_nullable_to_non_nullable
as ScannerPhase,outcome: freezed == outcome ? _self.outcome : outcome // ignore: cast_nullable_to_non_nullable
as ScanOutcome?,failure: freezed == failure ? _self.failure : failure // ignore: cast_nullable_to_non_nullable
as Failure?,token: freezed == token ? _self.token : token // ignore: cast_nullable_to_non_nullable
as String?,
  ));
}


}

// dart format on
