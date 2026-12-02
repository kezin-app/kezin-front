// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'private_link_bloc.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format off
T _$identity<T>(T value) => value;
/// @nodoc
mixin _$PrivateLinkEvent {





@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is PrivateLinkEvent);
}


@override
int get hashCode => runtimeType.hashCode;

@override
String toString() {
    return 'PrivateLinkEvent()';
}


}

/// @nodoc
class $PrivateLinkEventCopyWith<$Res>  {
$PrivateLinkEventCopyWith(PrivateLinkEvent _, $Res Function(PrivateLinkEvent) __);
}



/// @nodoc


class PrivateLinkStarted implements PrivateLinkEvent {
  const PrivateLinkStarted();
  






@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is PrivateLinkStarted);
}


@override
int get hashCode => runtimeType.hashCode;

@override
String toString() {
    return 'PrivateLinkEvent.started()';
}


}




/// @nodoc


class PrivateLinkCreatePressed implements PrivateLinkEvent {
  const PrivateLinkCreatePressed();
  






@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is PrivateLinkCreatePressed);
}


@override
int get hashCode => runtimeType.hashCode;

@override
String toString() {
    return 'PrivateLinkEvent.createPressed()';
}


}




/// @nodoc


class PrivateLinkLimitsSaved implements PrivateLinkEvent {
  const PrivateLinkLimitsSaved(this.limits);
  

 final  PrivateLinkLimits limits;

/// Create a copy of PrivateLinkEvent
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$PrivateLinkLimitsSavedCopyWith<PrivateLinkLimitsSaved> get copyWith => _$PrivateLinkLimitsSavedCopyWithImpl<PrivateLinkLimitsSaved>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is PrivateLinkLimitsSaved&&(identical(other.limits, limits) || other.limits == limits));
}


@override
int get hashCode {
    return Object.hash(runtimeType,limits);
}

@override
String toString() {
    return 'PrivateLinkEvent.limitsSaved(limits: $limits)';
}


}

/// @nodoc
abstract mixin class $PrivateLinkLimitsSavedCopyWith<$Res> implements $PrivateLinkEventCopyWith<$Res> {
  factory $PrivateLinkLimitsSavedCopyWith(PrivateLinkLimitsSaved value, $Res Function(PrivateLinkLimitsSaved) _then) = _$PrivateLinkLimitsSavedCopyWithImpl;
@useResult
$Res call({
 PrivateLinkLimits limits
});




}
/// @nodoc
class _$PrivateLinkLimitsSavedCopyWithImpl<$Res>
    implements $PrivateLinkLimitsSavedCopyWith<$Res> {
  _$PrivateLinkLimitsSavedCopyWithImpl(this._self, this._then);

  final PrivateLinkLimitsSaved _self;
  final $Res Function(PrivateLinkLimitsSaved) _then;

/// Create a copy of PrivateLinkEvent
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') $Res call({Object? limits = null,}) {
  return _then(PrivateLinkLimitsSaved(
null == limits ? _self.limits : limits // ignore: cast_nullable_to_non_nullable
as PrivateLinkLimits,
  ));
}


}

/// @nodoc


class PrivateLinkRegenerated implements PrivateLinkEvent {
  const PrivateLinkRegenerated();
  






@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is PrivateLinkRegenerated);
}


@override
int get hashCode => runtimeType.hashCode;

@override
String toString() {
    return 'PrivateLinkEvent.regenerated()';
}


}




/// @nodoc


class PrivateLinkRevoked implements PrivateLinkEvent {
  const PrivateLinkRevoked();
  






@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is PrivateLinkRevoked);
}


@override
int get hashCode => runtimeType.hashCode;

@override
String toString() {
    return 'PrivateLinkEvent.revoked()';
}


}




/// @nodoc
mixin _$PrivateLinkState {

 bool get loading;/// The active link; null when there is none.
 PrivateLink? get link;/// The read of the link failed.
 Failure? get loadFailure;/// The action in flight; its button shows the loading state.
 PrivateLinkAction? get running;/// The last refusal of an action; [failureSerial] changes with each one
/// so the same failure shows again.
 Failure? get failure; int get failureSerial;/// Counts the successful actions, so the screen can say what happened.
 int get doneSerial; PrivateLinkAction? get done;
/// Create a copy of PrivateLinkState
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$PrivateLinkStateCopyWith<PrivateLinkState> get copyWith => _$PrivateLinkStateCopyWithImpl<PrivateLinkState>(this as PrivateLinkState, _$identity);



@override
bool operator ==(Object other) {
  final _this = this as PrivateLinkState;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is PrivateLinkState&&(identical(other.loading, _this.loading) || other.loading == _this.loading)&&(identical(other.link, _this.link) || other.link == _this.link)&&(identical(other.loadFailure, _this.loadFailure) || other.loadFailure == _this.loadFailure)&&(identical(other.running, _this.running) || other.running == _this.running)&&(identical(other.failure, _this.failure) || other.failure == _this.failure)&&(identical(other.failureSerial, _this.failureSerial) || other.failureSerial == _this.failureSerial)&&(identical(other.doneSerial, _this.doneSerial) || other.doneSerial == _this.doneSerial)&&(identical(other.done, _this.done) || other.done == _this.done));
}


@override
int get hashCode {
  final _this = this as PrivateLinkState;
  return Object.hash(runtimeType,_this.loading,_this.link,_this.loadFailure,_this.running,_this.failure,_this.failureSerial,_this.doneSerial,_this.done);
}

@override
String toString() {
  final _this = this as PrivateLinkState;
  return 'PrivateLinkState(loading: ${_this.loading}, link: ${_this.link}, loadFailure: ${_this.loadFailure}, running: ${_this.running}, failure: ${_this.failure}, failureSerial: ${_this.failureSerial}, doneSerial: ${_this.doneSerial}, done: ${_this.done})';
}


}

/// @nodoc
abstract mixin class $PrivateLinkStateCopyWith<$Res>  {
  factory $PrivateLinkStateCopyWith(PrivateLinkState value, $Res Function(PrivateLinkState) _then) = _$PrivateLinkStateCopyWithImpl;
@useResult
$Res call({
 bool loading, PrivateLink? link, Failure? loadFailure, PrivateLinkAction? running, Failure? failure, int failureSerial, int doneSerial, PrivateLinkAction? done
});




}
/// @nodoc
class _$PrivateLinkStateCopyWithImpl<$Res>
    implements $PrivateLinkStateCopyWith<$Res> {
  _$PrivateLinkStateCopyWithImpl(this._self, this._then);

  final PrivateLinkState _self;
  final $Res Function(PrivateLinkState) _then;

/// Create a copy of PrivateLinkState
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? loading = null,Object? link = freezed,Object? loadFailure = freezed,Object? running = freezed,Object? failure = freezed,Object? failureSerial = null,Object? doneSerial = null,Object? done = freezed,}) {
  return _then(PrivateLinkState(
loading: null == loading ? _self.loading : loading // ignore: cast_nullable_to_non_nullable
as bool,link: freezed == link ? _self.link : link // ignore: cast_nullable_to_non_nullable
as PrivateLink?,loadFailure: freezed == loadFailure ? _self.loadFailure : loadFailure // ignore: cast_nullable_to_non_nullable
as Failure?,running: freezed == running ? _self.running : running // ignore: cast_nullable_to_non_nullable
as PrivateLinkAction?,failure: freezed == failure ? _self.failure : failure // ignore: cast_nullable_to_non_nullable
as Failure?,failureSerial: null == failureSerial ? _self.failureSerial : failureSerial // ignore: cast_nullable_to_non_nullable
as int,doneSerial: null == doneSerial ? _self.doneSerial : doneSerial // ignore: cast_nullable_to_non_nullable
as int,done: freezed == done ? _self.done : done // ignore: cast_nullable_to_non_nullable
as PrivateLinkAction?,
  ));
}

}



/// @nodoc


class _PrivateLinkState implements PrivateLinkState {
  const _PrivateLinkState({this.loading = true, this.link, this.loadFailure, this.running, this.failure, this.failureSerial = 0, this.doneSerial = 0, this.done});
  

@override@JsonKey() final  bool loading;
/// The active link; null when there is none.
@override final  PrivateLink? link;
/// The read of the link failed.
@override final  Failure? loadFailure;
/// The action in flight; its button shows the loading state.
@override final  PrivateLinkAction? running;
/// The last refusal of an action; [failureSerial] changes with each one
/// so the same failure shows again.
@override final  Failure? failure;
@override@JsonKey() final  int failureSerial;
/// Counts the successful actions, so the screen can say what happened.
@override@JsonKey() final  int doneSerial;
@override final  PrivateLinkAction? done;

/// Create a copy of PrivateLinkState
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$PrivateLinkStateCopyWith<_PrivateLinkState> get copyWith => __$PrivateLinkStateCopyWithImpl<_PrivateLinkState>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _PrivateLinkState&&(identical(other.loading, loading) || other.loading == loading)&&(identical(other.link, link) || other.link == link)&&(identical(other.loadFailure, loadFailure) || other.loadFailure == loadFailure)&&(identical(other.running, running) || other.running == running)&&(identical(other.failure, failure) || other.failure == failure)&&(identical(other.failureSerial, failureSerial) || other.failureSerial == failureSerial)&&(identical(other.doneSerial, doneSerial) || other.doneSerial == doneSerial)&&(identical(other.done, done) || other.done == done));
}


@override
int get hashCode {
    return Object.hash(runtimeType,loading,link,loadFailure,running,failure,failureSerial,doneSerial,done);
}

@override
String toString() {
    return 'PrivateLinkState(loading: $loading, link: $link, loadFailure: $loadFailure, running: $running, failure: $failure, failureSerial: $failureSerial, doneSerial: $doneSerial, done: $done)';
}


}

/// @nodoc
abstract mixin class _$PrivateLinkStateCopyWith<$Res> implements $PrivateLinkStateCopyWith<$Res> {
  factory _$PrivateLinkStateCopyWith(_PrivateLinkState value, $Res Function(_PrivateLinkState) _then) = __$PrivateLinkStateCopyWithImpl;
@override @useResult
$Res call({
 bool loading, PrivateLink? link, Failure? loadFailure, PrivateLinkAction? running, Failure? failure, int failureSerial, int doneSerial, PrivateLinkAction? done
});




}
/// @nodoc
class __$PrivateLinkStateCopyWithImpl<$Res>
    implements _$PrivateLinkStateCopyWith<$Res> {
  __$PrivateLinkStateCopyWithImpl(this._self, this._then);

  final _PrivateLinkState _self;
  final $Res Function(_PrivateLinkState) _then;

/// Create a copy of PrivateLinkState
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? loading = null,Object? link = freezed,Object? loadFailure = freezed,Object? running = freezed,Object? failure = freezed,Object? failureSerial = null,Object? doneSerial = null,Object? done = freezed,}) {
  return _then(_PrivateLinkState(
loading: null == loading ? _self.loading : loading // ignore: cast_nullable_to_non_nullable
as bool,link: freezed == link ? _self.link : link // ignore: cast_nullable_to_non_nullable
as PrivateLink?,loadFailure: freezed == loadFailure ? _self.loadFailure : loadFailure // ignore: cast_nullable_to_non_nullable
as Failure?,running: freezed == running ? _self.running : running // ignore: cast_nullable_to_non_nullable
as PrivateLinkAction?,failure: freezed == failure ? _self.failure : failure // ignore: cast_nullable_to_non_nullable
as Failure?,failureSerial: null == failureSerial ? _self.failureSerial : failureSerial // ignore: cast_nullable_to_non_nullable
as int,doneSerial: null == doneSerial ? _self.doneSerial : doneSerial // ignore: cast_nullable_to_non_nullable
as int,done: freezed == done ? _self.done : done // ignore: cast_nullable_to_non_nullable
as PrivateLinkAction?,
  ));
}


}

// dart format on
