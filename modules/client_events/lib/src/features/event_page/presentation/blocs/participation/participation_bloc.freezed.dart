// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'participation_bloc.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format off
T _$identity<T>(T value) => value;
/// @nodoc
mixin _$ParticipationEvent {





@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is ParticipationEvent);
}


@override
int get hashCode => runtimeType.hashCode;

@override
String toString() {
    return 'ParticipationEvent()';
}


}

/// @nodoc
class $ParticipationEventCopyWith<$Res>  {
$ParticipationEventCopyWith(ParticipationEvent _, $Res Function(ParticipationEvent) __);
}



/// @nodoc


class ParticipationLoaded implements ParticipationEvent {
  const ParticipationLoaded();
  






@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is ParticipationLoaded);
}


@override
int get hashCode => runtimeType.hashCode;

@override
String toString() {
    return 'ParticipationEvent.loaded()';
}


}




/// @nodoc


class ParticipationJoinPressed implements ParticipationEvent {
  const ParticipationJoinPressed({this.categoryId, this.eventType});
  

 final  String? categoryId;
 final  String? eventType;

/// Create a copy of ParticipationEvent
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$ParticipationJoinPressedCopyWith<ParticipationJoinPressed> get copyWith => _$ParticipationJoinPressedCopyWithImpl<ParticipationJoinPressed>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is ParticipationJoinPressed&&(identical(other.categoryId, categoryId) || other.categoryId == categoryId)&&(identical(other.eventType, eventType) || other.eventType == eventType));
}


@override
int get hashCode {
    return Object.hash(runtimeType,categoryId,eventType);
}

@override
String toString() {
    return 'ParticipationEvent.joinPressed(categoryId: $categoryId, eventType: $eventType)';
}


}

/// @nodoc
abstract mixin class $ParticipationJoinPressedCopyWith<$Res> implements $ParticipationEventCopyWith<$Res> {
  factory $ParticipationJoinPressedCopyWith(ParticipationJoinPressed value, $Res Function(ParticipationJoinPressed) _then) = _$ParticipationJoinPressedCopyWithImpl;
@useResult
$Res call({
 String? categoryId, String? eventType
});




}
/// @nodoc
class _$ParticipationJoinPressedCopyWithImpl<$Res>
    implements $ParticipationJoinPressedCopyWith<$Res> {
  _$ParticipationJoinPressedCopyWithImpl(this._self, this._then);

  final ParticipationJoinPressed _self;
  final $Res Function(ParticipationJoinPressed) _then;

/// Create a copy of ParticipationEvent
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') $Res call({Object? categoryId = freezed,Object? eventType = freezed,}) {
  return _then(ParticipationJoinPressed(
categoryId: freezed == categoryId ? _self.categoryId : categoryId // ignore: cast_nullable_to_non_nullable
as String?,eventType: freezed == eventType ? _self.eventType : eventType // ignore: cast_nullable_to_non_nullable
as String?,
  ));
}


}

/// @nodoc


class ParticipationWaitlistJoinPressed implements ParticipationEvent {
  const ParticipationWaitlistJoinPressed();
  






@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is ParticipationWaitlistJoinPressed);
}


@override
int get hashCode => runtimeType.hashCode;

@override
String toString() {
    return 'ParticipationEvent.waitlistJoinPressed()';
}


}




/// @nodoc


class ParticipationGenderChosen implements ParticipationEvent {
  const ParticipationGenderChosen(this.gender);
  

 final  UserGender gender;

/// Create a copy of ParticipationEvent
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$ParticipationGenderChosenCopyWith<ParticipationGenderChosen> get copyWith => _$ParticipationGenderChosenCopyWithImpl<ParticipationGenderChosen>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is ParticipationGenderChosen&&(identical(other.gender, gender) || other.gender == gender));
}


@override
int get hashCode {
    return Object.hash(runtimeType,gender);
}

@override
String toString() {
    return 'ParticipationEvent.genderChosen(gender: $gender)';
}


}

/// @nodoc
abstract mixin class $ParticipationGenderChosenCopyWith<$Res> implements $ParticipationEventCopyWith<$Res> {
  factory $ParticipationGenderChosenCopyWith(ParticipationGenderChosen value, $Res Function(ParticipationGenderChosen) _then) = _$ParticipationGenderChosenCopyWithImpl;
@useResult
$Res call({
 UserGender gender
});




}
/// @nodoc
class _$ParticipationGenderChosenCopyWithImpl<$Res>
    implements $ParticipationGenderChosenCopyWith<$Res> {
  _$ParticipationGenderChosenCopyWithImpl(this._self, this._then);

  final ParticipationGenderChosen _self;
  final $Res Function(ParticipationGenderChosen) _then;

/// Create a copy of ParticipationEvent
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') $Res call({Object? gender = null,}) {
  return _then(ParticipationGenderChosen(
null == gender ? _self.gender : gender // ignore: cast_nullable_to_non_nullable
as UserGender,
  ));
}


}

/// @nodoc


class ParticipationRequestCancelled implements ParticipationEvent {
  const ParticipationRequestCancelled();
  






@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is ParticipationRequestCancelled);
}


@override
int get hashCode => runtimeType.hashCode;

@override
String toString() {
    return 'ParticipationEvent.requestCancelled()';
}


}




/// @nodoc


class ParticipationWaitlistLeft implements ParticipationEvent {
  const ParticipationWaitlistLeft();
  






@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is ParticipationWaitlistLeft);
}


@override
int get hashCode => runtimeType.hashCode;

@override
String toString() {
    return 'ParticipationEvent.waitlistLeft()';
}


}




/// @nodoc


class ParticipationLeft implements ParticipationEvent {
  const ParticipationLeft();
  






@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is ParticipationLeft);
}


@override
int get hashCode => runtimeType.hashCode;

@override
String toString() {
    return 'ParticipationEvent.left()';
}


}




/// @nodoc


class ParticipationConfirmed implements ParticipationEvent {
  const ParticipationConfirmed();
  






@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is ParticipationConfirmed);
}


@override
int get hashCode => runtimeType.hashCode;

@override
String toString() {
    return 'ParticipationEvent.confirmed()';
}


}




/// @nodoc


class ParticipationNoticeShown implements ParticipationEvent {
  const ParticipationNoticeShown();
  






@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is ParticipationNoticeShown);
}


@override
int get hashCode => runtimeType.hashCode;

@override
String toString() {
    return 'ParticipationEvent.noticeShown()';
}


}




/// @nodoc
mixin _$ParticipationState {

/// The viewer's own participation; null until it is read (and for a
/// guest).
 MyParticipation? get mine; bool get loaded;/// The action in flight; its button shows the loading state.
 ParticipationAction? get running;/// The last refusal or failure; [failureSerial] changes with each one so
/// the same failure shows again.
 Failure? get failure; int get failureSerial;/// The action [failure] belongs to, so "Retry" can repeat it.
 ParticipationAction? get failedAction;/// Counts the successful actions (and the ones that found the state
/// moved on): the page reloads when it changes.
 int get changes;/// Counts the joins that ask for the confirmation right away (A9).
 int get confirmPrompts;/// Counts the times the server asked for the private gender.
 int get genderRequests;/// The gender question belongs to the waitlist join, not the join.
 bool get genderForWaitlist; String? get categoryId; String? get eventType;
/// Create a copy of ParticipationState
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$ParticipationStateCopyWith<ParticipationState> get copyWith => _$ParticipationStateCopyWithImpl<ParticipationState>(this as ParticipationState, _$identity);



@override
bool operator ==(Object other) {
  final _this = this as ParticipationState;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is ParticipationState&&(identical(other.mine, _this.mine) || other.mine == _this.mine)&&(identical(other.loaded, _this.loaded) || other.loaded == _this.loaded)&&(identical(other.running, _this.running) || other.running == _this.running)&&(identical(other.failure, _this.failure) || other.failure == _this.failure)&&(identical(other.failureSerial, _this.failureSerial) || other.failureSerial == _this.failureSerial)&&(identical(other.failedAction, _this.failedAction) || other.failedAction == _this.failedAction)&&(identical(other.changes, _this.changes) || other.changes == _this.changes)&&(identical(other.confirmPrompts, _this.confirmPrompts) || other.confirmPrompts == _this.confirmPrompts)&&(identical(other.genderRequests, _this.genderRequests) || other.genderRequests == _this.genderRequests)&&(identical(other.genderForWaitlist, _this.genderForWaitlist) || other.genderForWaitlist == _this.genderForWaitlist)&&(identical(other.categoryId, _this.categoryId) || other.categoryId == _this.categoryId)&&(identical(other.eventType, _this.eventType) || other.eventType == _this.eventType));
}


@override
int get hashCode {
  final _this = this as ParticipationState;
  return Object.hash(runtimeType,_this.mine,_this.loaded,_this.running,_this.failure,_this.failureSerial,_this.failedAction,_this.changes,_this.confirmPrompts,_this.genderRequests,_this.genderForWaitlist,_this.categoryId,_this.eventType);
}

@override
String toString() {
  final _this = this as ParticipationState;
  return 'ParticipationState(mine: ${_this.mine}, loaded: ${_this.loaded}, running: ${_this.running}, failure: ${_this.failure}, failureSerial: ${_this.failureSerial}, failedAction: ${_this.failedAction}, changes: ${_this.changes}, confirmPrompts: ${_this.confirmPrompts}, genderRequests: ${_this.genderRequests}, genderForWaitlist: ${_this.genderForWaitlist}, categoryId: ${_this.categoryId}, eventType: ${_this.eventType})';
}


}

/// @nodoc
abstract mixin class $ParticipationStateCopyWith<$Res>  {
  factory $ParticipationStateCopyWith(ParticipationState value, $Res Function(ParticipationState) _then) = _$ParticipationStateCopyWithImpl;
@useResult
$Res call({
 MyParticipation? mine, bool loaded, ParticipationAction? running, Failure? failure, int failureSerial, ParticipationAction? failedAction, int changes, int confirmPrompts, int genderRequests, bool genderForWaitlist, String? categoryId, String? eventType
});




}
/// @nodoc
class _$ParticipationStateCopyWithImpl<$Res>
    implements $ParticipationStateCopyWith<$Res> {
  _$ParticipationStateCopyWithImpl(this._self, this._then);

  final ParticipationState _self;
  final $Res Function(ParticipationState) _then;

/// Create a copy of ParticipationState
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? mine = freezed,Object? loaded = null,Object? running = freezed,Object? failure = freezed,Object? failureSerial = null,Object? failedAction = freezed,Object? changes = null,Object? confirmPrompts = null,Object? genderRequests = null,Object? genderForWaitlist = null,Object? categoryId = freezed,Object? eventType = freezed,}) {
  return _then(ParticipationState(
mine: freezed == mine ? _self.mine : mine // ignore: cast_nullable_to_non_nullable
as MyParticipation?,loaded: null == loaded ? _self.loaded : loaded // ignore: cast_nullable_to_non_nullable
as bool,running: freezed == running ? _self.running : running // ignore: cast_nullable_to_non_nullable
as ParticipationAction?,failure: freezed == failure ? _self.failure : failure // ignore: cast_nullable_to_non_nullable
as Failure?,failureSerial: null == failureSerial ? _self.failureSerial : failureSerial // ignore: cast_nullable_to_non_nullable
as int,failedAction: freezed == failedAction ? _self.failedAction : failedAction // ignore: cast_nullable_to_non_nullable
as ParticipationAction?,changes: null == changes ? _self.changes : changes // ignore: cast_nullable_to_non_nullable
as int,confirmPrompts: null == confirmPrompts ? _self.confirmPrompts : confirmPrompts // ignore: cast_nullable_to_non_nullable
as int,genderRequests: null == genderRequests ? _self.genderRequests : genderRequests // ignore: cast_nullable_to_non_nullable
as int,genderForWaitlist: null == genderForWaitlist ? _self.genderForWaitlist : genderForWaitlist // ignore: cast_nullable_to_non_nullable
as bool,categoryId: freezed == categoryId ? _self.categoryId : categoryId // ignore: cast_nullable_to_non_nullable
as String?,eventType: freezed == eventType ? _self.eventType : eventType // ignore: cast_nullable_to_non_nullable
as String?,
  ));
}

}



/// @nodoc


class _ParticipationState implements ParticipationState {
  const _ParticipationState({this.mine, this.loaded = false, this.running, this.failure, this.failureSerial = 0, this.failedAction, this.changes = 0, this.confirmPrompts = 0, this.genderRequests = 0, this.genderForWaitlist = false, this.categoryId, this.eventType});
  

/// The viewer's own participation; null until it is read (and for a
/// guest).
@override final  MyParticipation? mine;
@override@JsonKey() final  bool loaded;
/// The action in flight; its button shows the loading state.
@override final  ParticipationAction? running;
/// The last refusal or failure; [failureSerial] changes with each one so
/// the same failure shows again.
@override final  Failure? failure;
@override@JsonKey() final  int failureSerial;
/// The action [failure] belongs to, so "Retry" can repeat it.
@override final  ParticipationAction? failedAction;
/// Counts the successful actions (and the ones that found the state
/// moved on): the page reloads when it changes.
@override@JsonKey() final  int changes;
/// Counts the joins that ask for the confirmation right away (A9).
@override@JsonKey() final  int confirmPrompts;
/// Counts the times the server asked for the private gender.
@override@JsonKey() final  int genderRequests;
/// The gender question belongs to the waitlist join, not the join.
@override@JsonKey() final  bool genderForWaitlist;
@override final  String? categoryId;
@override final  String? eventType;

/// Create a copy of ParticipationState
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$ParticipationStateCopyWith<_ParticipationState> get copyWith => __$ParticipationStateCopyWithImpl<_ParticipationState>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _ParticipationState&&(identical(other.mine, mine) || other.mine == mine)&&(identical(other.loaded, loaded) || other.loaded == loaded)&&(identical(other.running, running) || other.running == running)&&(identical(other.failure, failure) || other.failure == failure)&&(identical(other.failureSerial, failureSerial) || other.failureSerial == failureSerial)&&(identical(other.failedAction, failedAction) || other.failedAction == failedAction)&&(identical(other.changes, changes) || other.changes == changes)&&(identical(other.confirmPrompts, confirmPrompts) || other.confirmPrompts == confirmPrompts)&&(identical(other.genderRequests, genderRequests) || other.genderRequests == genderRequests)&&(identical(other.genderForWaitlist, genderForWaitlist) || other.genderForWaitlist == genderForWaitlist)&&(identical(other.categoryId, categoryId) || other.categoryId == categoryId)&&(identical(other.eventType, eventType) || other.eventType == eventType));
}


@override
int get hashCode {
    return Object.hash(runtimeType,mine,loaded,running,failure,failureSerial,failedAction,changes,confirmPrompts,genderRequests,genderForWaitlist,categoryId,eventType);
}

@override
String toString() {
    return 'ParticipationState(mine: $mine, loaded: $loaded, running: $running, failure: $failure, failureSerial: $failureSerial, failedAction: $failedAction, changes: $changes, confirmPrompts: $confirmPrompts, genderRequests: $genderRequests, genderForWaitlist: $genderForWaitlist, categoryId: $categoryId, eventType: $eventType)';
}


}

/// @nodoc
abstract mixin class _$ParticipationStateCopyWith<$Res> implements $ParticipationStateCopyWith<$Res> {
  factory _$ParticipationStateCopyWith(_ParticipationState value, $Res Function(_ParticipationState) _then) = __$ParticipationStateCopyWithImpl;
@override @useResult
$Res call({
 MyParticipation? mine, bool loaded, ParticipationAction? running, Failure? failure, int failureSerial, ParticipationAction? failedAction, int changes, int confirmPrompts, int genderRequests, bool genderForWaitlist, String? categoryId, String? eventType
});




}
/// @nodoc
class __$ParticipationStateCopyWithImpl<$Res>
    implements _$ParticipationStateCopyWith<$Res> {
  __$ParticipationStateCopyWithImpl(this._self, this._then);

  final _ParticipationState _self;
  final $Res Function(_ParticipationState) _then;

/// Create a copy of ParticipationState
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? mine = freezed,Object? loaded = null,Object? running = freezed,Object? failure = freezed,Object? failureSerial = null,Object? failedAction = freezed,Object? changes = null,Object? confirmPrompts = null,Object? genderRequests = null,Object? genderForWaitlist = null,Object? categoryId = freezed,Object? eventType = freezed,}) {
  return _then(_ParticipationState(
mine: freezed == mine ? _self.mine : mine // ignore: cast_nullable_to_non_nullable
as MyParticipation?,loaded: null == loaded ? _self.loaded : loaded // ignore: cast_nullable_to_non_nullable
as bool,running: freezed == running ? _self.running : running // ignore: cast_nullable_to_non_nullable
as ParticipationAction?,failure: freezed == failure ? _self.failure : failure // ignore: cast_nullable_to_non_nullable
as Failure?,failureSerial: null == failureSerial ? _self.failureSerial : failureSerial // ignore: cast_nullable_to_non_nullable
as int,failedAction: freezed == failedAction ? _self.failedAction : failedAction // ignore: cast_nullable_to_non_nullable
as ParticipationAction?,changes: null == changes ? _self.changes : changes // ignore: cast_nullable_to_non_nullable
as int,confirmPrompts: null == confirmPrompts ? _self.confirmPrompts : confirmPrompts // ignore: cast_nullable_to_non_nullable
as int,genderRequests: null == genderRequests ? _self.genderRequests : genderRequests // ignore: cast_nullable_to_non_nullable
as int,genderForWaitlist: null == genderForWaitlist ? _self.genderForWaitlist : genderForWaitlist // ignore: cast_nullable_to_non_nullable
as bool,categoryId: freezed == categoryId ? _self.categoryId : categoryId // ignore: cast_nullable_to_non_nullable
as String?,eventType: freezed == eventType ? _self.eventType : eventType // ignore: cast_nullable_to_non_nullable
as String?,
  ));
}


}

// dart format on
