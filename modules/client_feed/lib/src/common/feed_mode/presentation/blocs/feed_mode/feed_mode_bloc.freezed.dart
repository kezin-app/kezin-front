// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'feed_mode_bloc.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format off
T _$identity<T>(T value) => value;
/// @nodoc
mixin _$FeedModeEvent {





@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is FeedModeEvent);
}


@override
int get hashCode => runtimeType.hashCode;

@override
String toString() {
    return 'FeedModeEvent()';
}


}

/// @nodoc
class $FeedModeEventCopyWith<$Res>  {
$FeedModeEventCopyWith(FeedModeEvent _, $Res Function(FeedModeEvent) __);
}



/// @nodoc


class _Started implements FeedModeEvent {
  const _Started();
  






@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _Started);
}


@override
int get hashCode => runtimeType.hashCode;

@override
String toString() {
    return 'FeedModeEvent.started()';
}


}




/// @nodoc


class _Toggled implements FeedModeEvent {
  const _Toggled({required this.nonPersonalized});
  

 final  bool nonPersonalized;

/// Create a copy of FeedModeEvent
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$ToggledCopyWith<_Toggled> get copyWith => __$ToggledCopyWithImpl<_Toggled>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _Toggled&&(identical(other.nonPersonalized, nonPersonalized) || other.nonPersonalized == nonPersonalized));
}


@override
int get hashCode {
    return Object.hash(runtimeType,nonPersonalized);
}

@override
String toString() {
    return 'FeedModeEvent.toggled(nonPersonalized: $nonPersonalized)';
}


}

/// @nodoc
abstract mixin class _$ToggledCopyWith<$Res> implements $FeedModeEventCopyWith<$Res> {
  factory _$ToggledCopyWith(_Toggled value, $Res Function(_Toggled) _then) = __$ToggledCopyWithImpl;
@useResult
$Res call({
 bool nonPersonalized
});




}
/// @nodoc
class __$ToggledCopyWithImpl<$Res>
    implements _$ToggledCopyWith<$Res> {
  __$ToggledCopyWithImpl(this._self, this._then);

  final _Toggled _self;
  final $Res Function(_Toggled) _then;

/// Create a copy of FeedModeEvent
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') $Res call({Object? nonPersonalized = null,}) {
  return _then(_Toggled(
nonPersonalized: null == nonPersonalized ? _self.nonPersonalized : nonPersonalized // ignore: cast_nullable_to_non_nullable
as bool,
  ));
}


}

/// @nodoc
mixin _$FeedModeState {

 FeedMode get mode; bool get saving;/// Why the last save failed; the switch went back.
 Failure? get failure;/// Counts failures so each one is shown once.
 int get failureSerial;/// Counts saved changes: the feed reloads on each.
 int get appliedSerial;
/// Create a copy of FeedModeState
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$FeedModeStateCopyWith<FeedModeState> get copyWith => _$FeedModeStateCopyWithImpl<FeedModeState>(this as FeedModeState, _$identity);



@override
bool operator ==(Object other) {
  final _this = this as FeedModeState;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is FeedModeState&&(identical(other.mode, _this.mode) || other.mode == _this.mode)&&(identical(other.saving, _this.saving) || other.saving == _this.saving)&&(identical(other.failure, _this.failure) || other.failure == _this.failure)&&(identical(other.failureSerial, _this.failureSerial) || other.failureSerial == _this.failureSerial)&&(identical(other.appliedSerial, _this.appliedSerial) || other.appliedSerial == _this.appliedSerial));
}


@override
int get hashCode {
  final _this = this as FeedModeState;
  return Object.hash(runtimeType,_this.mode,_this.saving,_this.failure,_this.failureSerial,_this.appliedSerial);
}

@override
String toString() {
  final _this = this as FeedModeState;
  return 'FeedModeState(mode: ${_this.mode}, saving: ${_this.saving}, failure: ${_this.failure}, failureSerial: ${_this.failureSerial}, appliedSerial: ${_this.appliedSerial})';
}


}

/// @nodoc
abstract mixin class $FeedModeStateCopyWith<$Res>  {
  factory $FeedModeStateCopyWith(FeedModeState value, $Res Function(FeedModeState) _then) = _$FeedModeStateCopyWithImpl;
@useResult
$Res call({
 FeedMode mode, bool saving, Failure? failure, int failureSerial, int appliedSerial
});




}
/// @nodoc
class _$FeedModeStateCopyWithImpl<$Res>
    implements $FeedModeStateCopyWith<$Res> {
  _$FeedModeStateCopyWithImpl(this._self, this._then);

  final FeedModeState _self;
  final $Res Function(FeedModeState) _then;

/// Create a copy of FeedModeState
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? mode = null,Object? saving = null,Object? failure = freezed,Object? failureSerial = null,Object? appliedSerial = null,}) {
  return _then(FeedModeState(
mode: null == mode ? _self.mode : mode // ignore: cast_nullable_to_non_nullable
as FeedMode,saving: null == saving ? _self.saving : saving // ignore: cast_nullable_to_non_nullable
as bool,failure: freezed == failure ? _self.failure : failure // ignore: cast_nullable_to_non_nullable
as Failure?,failureSerial: null == failureSerial ? _self.failureSerial : failureSerial // ignore: cast_nullable_to_non_nullable
as int,appliedSerial: null == appliedSerial ? _self.appliedSerial : appliedSerial // ignore: cast_nullable_to_non_nullable
as int,
  ));
}

}



/// @nodoc


class _FeedModeState implements FeedModeState {
  const _FeedModeState({this.mode = FeedMode.personalized, this.saving = false, this.failure, this.failureSerial = 0, this.appliedSerial = 0});
  

@override@JsonKey() final  FeedMode mode;
@override@JsonKey() final  bool saving;
/// Why the last save failed; the switch went back.
@override final  Failure? failure;
/// Counts failures so each one is shown once.
@override@JsonKey() final  int failureSerial;
/// Counts saved changes: the feed reloads on each.
@override@JsonKey() final  int appliedSerial;

/// Create a copy of FeedModeState
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$FeedModeStateCopyWith<_FeedModeState> get copyWith => __$FeedModeStateCopyWithImpl<_FeedModeState>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _FeedModeState&&(identical(other.mode, mode) || other.mode == mode)&&(identical(other.saving, saving) || other.saving == saving)&&(identical(other.failure, failure) || other.failure == failure)&&(identical(other.failureSerial, failureSerial) || other.failureSerial == failureSerial)&&(identical(other.appliedSerial, appliedSerial) || other.appliedSerial == appliedSerial));
}


@override
int get hashCode {
    return Object.hash(runtimeType,mode,saving,failure,failureSerial,appliedSerial);
}

@override
String toString() {
    return 'FeedModeState(mode: $mode, saving: $saving, failure: $failure, failureSerial: $failureSerial, appliedSerial: $appliedSerial)';
}


}

/// @nodoc
abstract mixin class _$FeedModeStateCopyWith<$Res> implements $FeedModeStateCopyWith<$Res> {
  factory _$FeedModeStateCopyWith(_FeedModeState value, $Res Function(_FeedModeState) _then) = __$FeedModeStateCopyWithImpl;
@override @useResult
$Res call({
 FeedMode mode, bool saving, Failure? failure, int failureSerial, int appliedSerial
});




}
/// @nodoc
class __$FeedModeStateCopyWithImpl<$Res>
    implements _$FeedModeStateCopyWith<$Res> {
  __$FeedModeStateCopyWithImpl(this._self, this._then);

  final _FeedModeState _self;
  final $Res Function(_FeedModeState) _then;

/// Create a copy of FeedModeState
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? mode = null,Object? saving = null,Object? failure = freezed,Object? failureSerial = null,Object? appliedSerial = null,}) {
  return _then(_FeedModeState(
mode: null == mode ? _self.mode : mode // ignore: cast_nullable_to_non_nullable
as FeedMode,saving: null == saving ? _self.saving : saving // ignore: cast_nullable_to_non_nullable
as bool,failure: freezed == failure ? _self.failure : failure // ignore: cast_nullable_to_non_nullable
as Failure?,failureSerial: null == failureSerial ? _self.failureSerial : failureSerial // ignore: cast_nullable_to_non_nullable
as int,appliedSerial: null == appliedSerial ? _self.appliedSerial : appliedSerial // ignore: cast_nullable_to_non_nullable
as int,
  ));
}


}

// dart format on
