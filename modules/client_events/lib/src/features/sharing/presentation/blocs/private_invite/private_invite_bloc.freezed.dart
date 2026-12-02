// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'private_invite_bloc.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format off
T _$identity<T>(T value) => value;
/// @nodoc
mixin _$PrivateInviteEvent {





@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is PrivateInviteEvent);
}


@override
int get hashCode => runtimeType.hashCode;

@override
String toString() {
    return 'PrivateInviteEvent()';
}


}

/// @nodoc
class $PrivateInviteEventCopyWith<$Res>  {
$PrivateInviteEventCopyWith(PrivateInviteEvent _, $Res Function(PrivateInviteEvent) __);
}



/// @nodoc


class PrivateInviteStarted implements PrivateInviteEvent {
  const PrivateInviteStarted();
  






@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is PrivateInviteStarted);
}


@override
int get hashCode => runtimeType.hashCode;

@override
String toString() {
    return 'PrivateInviteEvent.started()';
}


}




/// @nodoc


class PrivateInviteJoinPressed implements PrivateInviteEvent {
  const PrivateInviteJoinPressed();
  






@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is PrivateInviteJoinPressed);
}


@override
int get hashCode => runtimeType.hashCode;

@override
String toString() {
    return 'PrivateInviteEvent.joinPressed()';
}


}




/// @nodoc
mixin _$PrivateInviteState {

 bool get loading; PrivateLinkPreview? get preview;/// The link no longer works (A3, AC5): no event data is shown.
 bool get invalid;/// The read failed for another reason (offline, server).
 Failure? get loadFailure;/// "Join" is running.
 bool get joining;/// The event to open once the link was accepted.
 String? get openEventId;/// The link of a cancelled event, found when joining.
 bool get cancelledOnJoin; Failure? get joinFailure; int get joinFailureSerial;
/// Create a copy of PrivateInviteState
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$PrivateInviteStateCopyWith<PrivateInviteState> get copyWith => _$PrivateInviteStateCopyWithImpl<PrivateInviteState>(this as PrivateInviteState, _$identity);



@override
bool operator ==(Object other) {
  final _this = this as PrivateInviteState;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is PrivateInviteState&&(identical(other.loading, _this.loading) || other.loading == _this.loading)&&(identical(other.preview, _this.preview) || other.preview == _this.preview)&&(identical(other.invalid, _this.invalid) || other.invalid == _this.invalid)&&(identical(other.loadFailure, _this.loadFailure) || other.loadFailure == _this.loadFailure)&&(identical(other.joining, _this.joining) || other.joining == _this.joining)&&(identical(other.openEventId, _this.openEventId) || other.openEventId == _this.openEventId)&&(identical(other.cancelledOnJoin, _this.cancelledOnJoin) || other.cancelledOnJoin == _this.cancelledOnJoin)&&(identical(other.joinFailure, _this.joinFailure) || other.joinFailure == _this.joinFailure)&&(identical(other.joinFailureSerial, _this.joinFailureSerial) || other.joinFailureSerial == _this.joinFailureSerial));
}


@override
int get hashCode {
  final _this = this as PrivateInviteState;
  return Object.hash(runtimeType,_this.loading,_this.preview,_this.invalid,_this.loadFailure,_this.joining,_this.openEventId,_this.cancelledOnJoin,_this.joinFailure,_this.joinFailureSerial);
}

@override
String toString() {
  final _this = this as PrivateInviteState;
  return 'PrivateInviteState(loading: ${_this.loading}, preview: ${_this.preview}, invalid: ${_this.invalid}, loadFailure: ${_this.loadFailure}, joining: ${_this.joining}, openEventId: ${_this.openEventId}, cancelledOnJoin: ${_this.cancelledOnJoin}, joinFailure: ${_this.joinFailure}, joinFailureSerial: ${_this.joinFailureSerial})';
}


}

/// @nodoc
abstract mixin class $PrivateInviteStateCopyWith<$Res>  {
  factory $PrivateInviteStateCopyWith(PrivateInviteState value, $Res Function(PrivateInviteState) _then) = _$PrivateInviteStateCopyWithImpl;
@useResult
$Res call({
 bool loading, PrivateLinkPreview? preview, bool invalid, Failure? loadFailure, bool joining, String? openEventId, bool cancelledOnJoin, Failure? joinFailure, int joinFailureSerial
});




}
/// @nodoc
class _$PrivateInviteStateCopyWithImpl<$Res>
    implements $PrivateInviteStateCopyWith<$Res> {
  _$PrivateInviteStateCopyWithImpl(this._self, this._then);

  final PrivateInviteState _self;
  final $Res Function(PrivateInviteState) _then;

/// Create a copy of PrivateInviteState
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? loading = null,Object? preview = freezed,Object? invalid = null,Object? loadFailure = freezed,Object? joining = null,Object? openEventId = freezed,Object? cancelledOnJoin = null,Object? joinFailure = freezed,Object? joinFailureSerial = null,}) {
  return _then(PrivateInviteState(
loading: null == loading ? _self.loading : loading // ignore: cast_nullable_to_non_nullable
as bool,preview: freezed == preview ? _self.preview : preview // ignore: cast_nullable_to_non_nullable
as PrivateLinkPreview?,invalid: null == invalid ? _self.invalid : invalid // ignore: cast_nullable_to_non_nullable
as bool,loadFailure: freezed == loadFailure ? _self.loadFailure : loadFailure // ignore: cast_nullable_to_non_nullable
as Failure?,joining: null == joining ? _self.joining : joining // ignore: cast_nullable_to_non_nullable
as bool,openEventId: freezed == openEventId ? _self.openEventId : openEventId // ignore: cast_nullable_to_non_nullable
as String?,cancelledOnJoin: null == cancelledOnJoin ? _self.cancelledOnJoin : cancelledOnJoin // ignore: cast_nullable_to_non_nullable
as bool,joinFailure: freezed == joinFailure ? _self.joinFailure : joinFailure // ignore: cast_nullable_to_non_nullable
as Failure?,joinFailureSerial: null == joinFailureSerial ? _self.joinFailureSerial : joinFailureSerial // ignore: cast_nullable_to_non_nullable
as int,
  ));
}

}



/// @nodoc


class _PrivateInviteState implements PrivateInviteState {
  const _PrivateInviteState({this.loading = true, this.preview, this.invalid = false, this.loadFailure, this.joining = false, this.openEventId, this.cancelledOnJoin = false, this.joinFailure, this.joinFailureSerial = 0});
  

@override@JsonKey() final  bool loading;
@override final  PrivateLinkPreview? preview;
/// The link no longer works (A3, AC5): no event data is shown.
@override@JsonKey() final  bool invalid;
/// The read failed for another reason (offline, server).
@override final  Failure? loadFailure;
/// "Join" is running.
@override@JsonKey() final  bool joining;
/// The event to open once the link was accepted.
@override final  String? openEventId;
/// The link of a cancelled event, found when joining.
@override@JsonKey() final  bool cancelledOnJoin;
@override final  Failure? joinFailure;
@override@JsonKey() final  int joinFailureSerial;

/// Create a copy of PrivateInviteState
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$PrivateInviteStateCopyWith<_PrivateInviteState> get copyWith => __$PrivateInviteStateCopyWithImpl<_PrivateInviteState>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _PrivateInviteState&&(identical(other.loading, loading) || other.loading == loading)&&(identical(other.preview, preview) || other.preview == preview)&&(identical(other.invalid, invalid) || other.invalid == invalid)&&(identical(other.loadFailure, loadFailure) || other.loadFailure == loadFailure)&&(identical(other.joining, joining) || other.joining == joining)&&(identical(other.openEventId, openEventId) || other.openEventId == openEventId)&&(identical(other.cancelledOnJoin, cancelledOnJoin) || other.cancelledOnJoin == cancelledOnJoin)&&(identical(other.joinFailure, joinFailure) || other.joinFailure == joinFailure)&&(identical(other.joinFailureSerial, joinFailureSerial) || other.joinFailureSerial == joinFailureSerial));
}


@override
int get hashCode {
    return Object.hash(runtimeType,loading,preview,invalid,loadFailure,joining,openEventId,cancelledOnJoin,joinFailure,joinFailureSerial);
}

@override
String toString() {
    return 'PrivateInviteState(loading: $loading, preview: $preview, invalid: $invalid, loadFailure: $loadFailure, joining: $joining, openEventId: $openEventId, cancelledOnJoin: $cancelledOnJoin, joinFailure: $joinFailure, joinFailureSerial: $joinFailureSerial)';
}


}

/// @nodoc
abstract mixin class _$PrivateInviteStateCopyWith<$Res> implements $PrivateInviteStateCopyWith<$Res> {
  factory _$PrivateInviteStateCopyWith(_PrivateInviteState value, $Res Function(_PrivateInviteState) _then) = __$PrivateInviteStateCopyWithImpl;
@override @useResult
$Res call({
 bool loading, PrivateLinkPreview? preview, bool invalid, Failure? loadFailure, bool joining, String? openEventId, bool cancelledOnJoin, Failure? joinFailure, int joinFailureSerial
});




}
/// @nodoc
class __$PrivateInviteStateCopyWithImpl<$Res>
    implements _$PrivateInviteStateCopyWith<$Res> {
  __$PrivateInviteStateCopyWithImpl(this._self, this._then);

  final _PrivateInviteState _self;
  final $Res Function(_PrivateInviteState) _then;

/// Create a copy of PrivateInviteState
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? loading = null,Object? preview = freezed,Object? invalid = null,Object? loadFailure = freezed,Object? joining = null,Object? openEventId = freezed,Object? cancelledOnJoin = null,Object? joinFailure = freezed,Object? joinFailureSerial = null,}) {
  return _then(_PrivateInviteState(
loading: null == loading ? _self.loading : loading // ignore: cast_nullable_to_non_nullable
as bool,preview: freezed == preview ? _self.preview : preview // ignore: cast_nullable_to_non_nullable
as PrivateLinkPreview?,invalid: null == invalid ? _self.invalid : invalid // ignore: cast_nullable_to_non_nullable
as bool,loadFailure: freezed == loadFailure ? _self.loadFailure : loadFailure // ignore: cast_nullable_to_non_nullable
as Failure?,joining: null == joining ? _self.joining : joining // ignore: cast_nullable_to_non_nullable
as bool,openEventId: freezed == openEventId ? _self.openEventId : openEventId // ignore: cast_nullable_to_non_nullable
as String?,cancelledOnJoin: null == cancelledOnJoin ? _self.cancelledOnJoin : cancelledOnJoin // ignore: cast_nullable_to_non_nullable
as bool,joinFailure: freezed == joinFailure ? _self.joinFailure : joinFailure // ignore: cast_nullable_to_non_nullable
as Failure?,joinFailureSerial: null == joinFailureSerial ? _self.joinFailureSerial : joinFailureSerial // ignore: cast_nullable_to_non_nullable
as int,
  ));
}


}

// dart format on
