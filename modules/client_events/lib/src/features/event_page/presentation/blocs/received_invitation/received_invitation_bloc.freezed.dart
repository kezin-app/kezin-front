// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'received_invitation_bloc.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format off
T _$identity<T>(T value) => value;
/// @nodoc
mixin _$ReceivedInvitationEvent {





@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is ReceivedInvitationEvent);
}


@override
int get hashCode => runtimeType.hashCode;

@override
String toString() {
    return 'ReceivedInvitationEvent()';
}


}

/// @nodoc
class $ReceivedInvitationEventCopyWith<$Res>  {
$ReceivedInvitationEventCopyWith(ReceivedInvitationEvent _, $Res Function(ReceivedInvitationEvent) __);
}



/// @nodoc


class ReceivedInvitationLoaded implements ReceivedInvitationEvent {
  const ReceivedInvitationLoaded();
  






@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is ReceivedInvitationLoaded);
}


@override
int get hashCode => runtimeType.hashCode;

@override
String toString() {
    return 'ReceivedInvitationEvent.loaded()';
}


}




/// @nodoc


class ReceivedInvitationDeclinePressed implements ReceivedInvitationEvent {
  const ReceivedInvitationDeclinePressed();
  






@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is ReceivedInvitationDeclinePressed);
}


@override
int get hashCode => runtimeType.hashCode;

@override
String toString() {
    return 'ReceivedInvitationEvent.declinePressed()';
}


}




/// @nodoc


class ReceivedInvitationReportPressed implements ReceivedInvitationEvent {
  const ReceivedInvitationReportPressed();
  






@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is ReceivedInvitationReportPressed);
}


@override
int get hashCode => runtimeType.hashCode;

@override
String toString() {
    return 'ReceivedInvitationEvent.reportPressed()';
}


}




/// @nodoc
mixin _$ReceivedInvitationState {

/// The invitation to this event; null when there is none (or it is gone).
 ReceivedInvitation? get invitation;/// The action in flight; its button shows the loading state.
 ReceivedInvitationAction? get running; Failure? get failure; int get failureSerial;/// The case number of the last spam report, shown once; changes with each
/// report through [reportSerial].
 String? get caseNumber; int get reportSerial;/// The sender of the last reported invitation, to offer blocking them
/// (BRQ-07 S4 step 4, R10).
 ReceivedInvitation? get reportedInvitation;
/// Create a copy of ReceivedInvitationState
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$ReceivedInvitationStateCopyWith<ReceivedInvitationState> get copyWith => _$ReceivedInvitationStateCopyWithImpl<ReceivedInvitationState>(this as ReceivedInvitationState, _$identity);



@override
bool operator ==(Object other) {
  final _this = this as ReceivedInvitationState;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is ReceivedInvitationState&&(identical(other.invitation, _this.invitation) || other.invitation == _this.invitation)&&(identical(other.running, _this.running) || other.running == _this.running)&&(identical(other.failure, _this.failure) || other.failure == _this.failure)&&(identical(other.failureSerial, _this.failureSerial) || other.failureSerial == _this.failureSerial)&&(identical(other.caseNumber, _this.caseNumber) || other.caseNumber == _this.caseNumber)&&(identical(other.reportSerial, _this.reportSerial) || other.reportSerial == _this.reportSerial)&&(identical(other.reportedInvitation, _this.reportedInvitation) || other.reportedInvitation == _this.reportedInvitation));
}


@override
int get hashCode {
  final _this = this as ReceivedInvitationState;
  return Object.hash(runtimeType,_this.invitation,_this.running,_this.failure,_this.failureSerial,_this.caseNumber,_this.reportSerial,_this.reportedInvitation);
}

@override
String toString() {
  final _this = this as ReceivedInvitationState;
  return 'ReceivedInvitationState(invitation: ${_this.invitation}, running: ${_this.running}, failure: ${_this.failure}, failureSerial: ${_this.failureSerial}, caseNumber: ${_this.caseNumber}, reportSerial: ${_this.reportSerial}, reportedInvitation: ${_this.reportedInvitation})';
}


}

/// @nodoc
abstract mixin class $ReceivedInvitationStateCopyWith<$Res>  {
  factory $ReceivedInvitationStateCopyWith(ReceivedInvitationState value, $Res Function(ReceivedInvitationState) _then) = _$ReceivedInvitationStateCopyWithImpl;
@useResult
$Res call({
 ReceivedInvitation? invitation, ReceivedInvitationAction? running, Failure? failure, int failureSerial, String? caseNumber, int reportSerial, ReceivedInvitation? reportedInvitation
});




}
/// @nodoc
class _$ReceivedInvitationStateCopyWithImpl<$Res>
    implements $ReceivedInvitationStateCopyWith<$Res> {
  _$ReceivedInvitationStateCopyWithImpl(this._self, this._then);

  final ReceivedInvitationState _self;
  final $Res Function(ReceivedInvitationState) _then;

/// Create a copy of ReceivedInvitationState
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? invitation = freezed,Object? running = freezed,Object? failure = freezed,Object? failureSerial = null,Object? caseNumber = freezed,Object? reportSerial = null,Object? reportedInvitation = freezed,}) {
  return _then(ReceivedInvitationState(
invitation: freezed == invitation ? _self.invitation : invitation // ignore: cast_nullable_to_non_nullable
as ReceivedInvitation?,running: freezed == running ? _self.running : running // ignore: cast_nullable_to_non_nullable
as ReceivedInvitationAction?,failure: freezed == failure ? _self.failure : failure // ignore: cast_nullable_to_non_nullable
as Failure?,failureSerial: null == failureSerial ? _self.failureSerial : failureSerial // ignore: cast_nullable_to_non_nullable
as int,caseNumber: freezed == caseNumber ? _self.caseNumber : caseNumber // ignore: cast_nullable_to_non_nullable
as String?,reportSerial: null == reportSerial ? _self.reportSerial : reportSerial // ignore: cast_nullable_to_non_nullable
as int,reportedInvitation: freezed == reportedInvitation ? _self.reportedInvitation : reportedInvitation // ignore: cast_nullable_to_non_nullable
as ReceivedInvitation?,
  ));
}

}



/// @nodoc


class _ReceivedInvitationState implements ReceivedInvitationState {
  const _ReceivedInvitationState({this.invitation, this.running, this.failure, this.failureSerial = 0, this.caseNumber, this.reportSerial = 0, this.reportedInvitation});
  

/// The invitation to this event; null when there is none (or it is gone).
@override final  ReceivedInvitation? invitation;
/// The action in flight; its button shows the loading state.
@override final  ReceivedInvitationAction? running;
@override final  Failure? failure;
@override@JsonKey() final  int failureSerial;
/// The case number of the last spam report, shown once; changes with each
/// report through [reportSerial].
@override final  String? caseNumber;
@override@JsonKey() final  int reportSerial;
/// The sender of the last reported invitation, to offer blocking them
/// (BRQ-07 S4 step 4, R10).
@override final  ReceivedInvitation? reportedInvitation;

/// Create a copy of ReceivedInvitationState
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$ReceivedInvitationStateCopyWith<_ReceivedInvitationState> get copyWith => __$ReceivedInvitationStateCopyWithImpl<_ReceivedInvitationState>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _ReceivedInvitationState&&(identical(other.invitation, invitation) || other.invitation == invitation)&&(identical(other.running, running) || other.running == running)&&(identical(other.failure, failure) || other.failure == failure)&&(identical(other.failureSerial, failureSerial) || other.failureSerial == failureSerial)&&(identical(other.caseNumber, caseNumber) || other.caseNumber == caseNumber)&&(identical(other.reportSerial, reportSerial) || other.reportSerial == reportSerial)&&(identical(other.reportedInvitation, reportedInvitation) || other.reportedInvitation == reportedInvitation));
}


@override
int get hashCode {
    return Object.hash(runtimeType,invitation,running,failure,failureSerial,caseNumber,reportSerial,reportedInvitation);
}

@override
String toString() {
    return 'ReceivedInvitationState(invitation: $invitation, running: $running, failure: $failure, failureSerial: $failureSerial, caseNumber: $caseNumber, reportSerial: $reportSerial, reportedInvitation: $reportedInvitation)';
}


}

/// @nodoc
abstract mixin class _$ReceivedInvitationStateCopyWith<$Res> implements $ReceivedInvitationStateCopyWith<$Res> {
  factory _$ReceivedInvitationStateCopyWith(_ReceivedInvitationState value, $Res Function(_ReceivedInvitationState) _then) = __$ReceivedInvitationStateCopyWithImpl;
@override @useResult
$Res call({
 ReceivedInvitation? invitation, ReceivedInvitationAction? running, Failure? failure, int failureSerial, String? caseNumber, int reportSerial, ReceivedInvitation? reportedInvitation
});




}
/// @nodoc
class __$ReceivedInvitationStateCopyWithImpl<$Res>
    implements _$ReceivedInvitationStateCopyWith<$Res> {
  __$ReceivedInvitationStateCopyWithImpl(this._self, this._then);

  final _ReceivedInvitationState _self;
  final $Res Function(_ReceivedInvitationState) _then;

/// Create a copy of ReceivedInvitationState
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? invitation = freezed,Object? running = freezed,Object? failure = freezed,Object? failureSerial = null,Object? caseNumber = freezed,Object? reportSerial = null,Object? reportedInvitation = freezed,}) {
  return _then(_ReceivedInvitationState(
invitation: freezed == invitation ? _self.invitation : invitation // ignore: cast_nullable_to_non_nullable
as ReceivedInvitation?,running: freezed == running ? _self.running : running // ignore: cast_nullable_to_non_nullable
as ReceivedInvitationAction?,failure: freezed == failure ? _self.failure : failure // ignore: cast_nullable_to_non_nullable
as Failure?,failureSerial: null == failureSerial ? _self.failureSerial : failureSerial // ignore: cast_nullable_to_non_nullable
as int,caseNumber: freezed == caseNumber ? _self.caseNumber : caseNumber // ignore: cast_nullable_to_non_nullable
as String?,reportSerial: null == reportSerial ? _self.reportSerial : reportSerial // ignore: cast_nullable_to_non_nullable
as int,reportedInvitation: freezed == reportedInvitation ? _self.reportedInvitation : reportedInvitation // ignore: cast_nullable_to_non_nullable
as ReceivedInvitation?,
  ));
}


}

// dart format on
