// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'invite_users_bloc.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format off
T _$identity<T>(T value) => value;
/// @nodoc
mixin _$InviteUsersEvent {





@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is InviteUsersEvent);
}


@override
int get hashCode => runtimeType.hashCode;

@override
String toString() {
    return 'InviteUsersEvent()';
}


}

/// @nodoc
class $InviteUsersEventCopyWith<$Res>  {
$InviteUsersEventCopyWith(InviteUsersEvent _, $Res Function(InviteUsersEvent) __);
}



/// @nodoc


class InviteUsersStarted implements InviteUsersEvent {
  const InviteUsersStarted();
  






@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is InviteUsersStarted);
}


@override
int get hashCode => runtimeType.hashCode;

@override
String toString() {
    return 'InviteUsersEvent.started()';
}


}




/// @nodoc


class InviteUsersQueryChanged implements InviteUsersEvent {
  const InviteUsersQueryChanged(this.query);
  

 final  String query;

/// Create a copy of InviteUsersEvent
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$InviteUsersQueryChangedCopyWith<InviteUsersQueryChanged> get copyWith => _$InviteUsersQueryChangedCopyWithImpl<InviteUsersQueryChanged>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is InviteUsersQueryChanged&&(identical(other.query, query) || other.query == query));
}


@override
int get hashCode {
    return Object.hash(runtimeType,query);
}

@override
String toString() {
    return 'InviteUsersEvent.queryChanged(query: $query)';
}


}

/// @nodoc
abstract mixin class $InviteUsersQueryChangedCopyWith<$Res> implements $InviteUsersEventCopyWith<$Res> {
  factory $InviteUsersQueryChangedCopyWith(InviteUsersQueryChanged value, $Res Function(InviteUsersQueryChanged) _then) = _$InviteUsersQueryChangedCopyWithImpl;
@useResult
$Res call({
 String query
});




}
/// @nodoc
class _$InviteUsersQueryChangedCopyWithImpl<$Res>
    implements $InviteUsersQueryChangedCopyWith<$Res> {
  _$InviteUsersQueryChangedCopyWithImpl(this._self, this._then);

  final InviteUsersQueryChanged _self;
  final $Res Function(InviteUsersQueryChanged) _then;

/// Create a copy of InviteUsersEvent
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') $Res call({Object? query = null,}) {
  return _then(InviteUsersQueryChanged(
null == query ? _self.query : query // ignore: cast_nullable_to_non_nullable
as String,
  ));
}


}

/// @nodoc


class InviteUsersToggled implements InviteUsersEvent {
  const InviteUsersToggled(this.userId);
  

 final  String userId;

/// Create a copy of InviteUsersEvent
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$InviteUsersToggledCopyWith<InviteUsersToggled> get copyWith => _$InviteUsersToggledCopyWithImpl<InviteUsersToggled>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is InviteUsersToggled&&(identical(other.userId, userId) || other.userId == userId));
}


@override
int get hashCode {
    return Object.hash(runtimeType,userId);
}

@override
String toString() {
    return 'InviteUsersEvent.toggled(userId: $userId)';
}


}

/// @nodoc
abstract mixin class $InviteUsersToggledCopyWith<$Res> implements $InviteUsersEventCopyWith<$Res> {
  factory $InviteUsersToggledCopyWith(InviteUsersToggled value, $Res Function(InviteUsersToggled) _then) = _$InviteUsersToggledCopyWithImpl;
@useResult
$Res call({
 String userId
});




}
/// @nodoc
class _$InviteUsersToggledCopyWithImpl<$Res>
    implements $InviteUsersToggledCopyWith<$Res> {
  _$InviteUsersToggledCopyWithImpl(this._self, this._then);

  final InviteUsersToggled _self;
  final $Res Function(InviteUsersToggled) _then;

/// Create a copy of InviteUsersEvent
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') $Res call({Object? userId = null,}) {
  return _then(InviteUsersToggled(
null == userId ? _self.userId : userId // ignore: cast_nullable_to_non_nullable
as String,
  ));
}


}

/// @nodoc


class InviteUsersSendPressed implements InviteUsersEvent {
  const InviteUsersSendPressed();
  






@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is InviteUsersSendPressed);
}


@override
int get hashCode => runtimeType.hashCode;

@override
String toString() {
    return 'InviteUsersEvent.sendPressed()';
}


}




/// @nodoc
mixin _$InviteUsersState {

 InvitationQuota? get quota; Failure? get quotaFailure; String get query; List<InvitationCandidate> get candidates; bool get searching; Failure? get searchFailure;/// The ticked people, in the order they were ticked.
 List<String> get selected; bool get sending;/// Counts the sent batches, so the screen confirms each one.
 int get sentSerial; Failure? get failure; int get failureSerial;/// Counts the taps on a person once the daily limit is reached.
 int get limitSerial;
/// Create a copy of InviteUsersState
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$InviteUsersStateCopyWith<InviteUsersState> get copyWith => _$InviteUsersStateCopyWithImpl<InviteUsersState>(this as InviteUsersState, _$identity);



@override
bool operator ==(Object other) {
  final _this = this as InviteUsersState;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is InviteUsersState&&(identical(other.quota, _this.quota) || other.quota == _this.quota)&&(identical(other.quotaFailure, _this.quotaFailure) || other.quotaFailure == _this.quotaFailure)&&(identical(other.query, _this.query) || other.query == _this.query)&&const DeepCollectionEquality().equals(other.candidates, _this.candidates)&&(identical(other.searching, _this.searching) || other.searching == _this.searching)&&(identical(other.searchFailure, _this.searchFailure) || other.searchFailure == _this.searchFailure)&&const DeepCollectionEquality().equals(other.selected, _this.selected)&&(identical(other.sending, _this.sending) || other.sending == _this.sending)&&(identical(other.sentSerial, _this.sentSerial) || other.sentSerial == _this.sentSerial)&&(identical(other.failure, _this.failure) || other.failure == _this.failure)&&(identical(other.failureSerial, _this.failureSerial) || other.failureSerial == _this.failureSerial)&&(identical(other.limitSerial, _this.limitSerial) || other.limitSerial == _this.limitSerial));
}


@override
int get hashCode {
  final _this = this as InviteUsersState;
  return Object.hash(runtimeType,_this.quota,_this.quotaFailure,_this.query,const DeepCollectionEquality().hash(_this.candidates),_this.searching,_this.searchFailure,const DeepCollectionEquality().hash(_this.selected),_this.sending,_this.sentSerial,_this.failure,_this.failureSerial,_this.limitSerial);
}

@override
String toString() {
  final _this = this as InviteUsersState;
  return 'InviteUsersState(quota: ${_this.quota}, quotaFailure: ${_this.quotaFailure}, query: ${_this.query}, candidates: ${_this.candidates}, searching: ${_this.searching}, searchFailure: ${_this.searchFailure}, selected: ${_this.selected}, sending: ${_this.sending}, sentSerial: ${_this.sentSerial}, failure: ${_this.failure}, failureSerial: ${_this.failureSerial}, limitSerial: ${_this.limitSerial})';
}


}

/// @nodoc
abstract mixin class $InviteUsersStateCopyWith<$Res>  {
  factory $InviteUsersStateCopyWith(InviteUsersState value, $Res Function(InviteUsersState) _then) = _$InviteUsersStateCopyWithImpl;
@useResult
$Res call({
 InvitationQuota? quota, Failure? quotaFailure, String query, List<InvitationCandidate> candidates, bool searching, Failure? searchFailure, List<String> selected, bool sending, int sentSerial, Failure? failure, int failureSerial, int limitSerial
});




}
/// @nodoc
class _$InviteUsersStateCopyWithImpl<$Res>
    implements $InviteUsersStateCopyWith<$Res> {
  _$InviteUsersStateCopyWithImpl(this._self, this._then);

  final InviteUsersState _self;
  final $Res Function(InviteUsersState) _then;

/// Create a copy of InviteUsersState
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? quota = freezed,Object? quotaFailure = freezed,Object? query = null,Object? candidates = null,Object? searching = null,Object? searchFailure = freezed,Object? selected = null,Object? sending = null,Object? sentSerial = null,Object? failure = freezed,Object? failureSerial = null,Object? limitSerial = null,}) {
  return _then(InviteUsersState(
quota: freezed == quota ? _self.quota : quota // ignore: cast_nullable_to_non_nullable
as InvitationQuota?,quotaFailure: freezed == quotaFailure ? _self.quotaFailure : quotaFailure // ignore: cast_nullable_to_non_nullable
as Failure?,query: null == query ? _self.query : query // ignore: cast_nullable_to_non_nullable
as String,candidates: null == candidates ? _self.candidates : candidates // ignore: cast_nullable_to_non_nullable
as List<InvitationCandidate>,searching: null == searching ? _self.searching : searching // ignore: cast_nullable_to_non_nullable
as bool,searchFailure: freezed == searchFailure ? _self.searchFailure : searchFailure // ignore: cast_nullable_to_non_nullable
as Failure?,selected: null == selected ? _self.selected : selected // ignore: cast_nullable_to_non_nullable
as List<String>,sending: null == sending ? _self.sending : sending // ignore: cast_nullable_to_non_nullable
as bool,sentSerial: null == sentSerial ? _self.sentSerial : sentSerial // ignore: cast_nullable_to_non_nullable
as int,failure: freezed == failure ? _self.failure : failure // ignore: cast_nullable_to_non_nullable
as Failure?,failureSerial: null == failureSerial ? _self.failureSerial : failureSerial // ignore: cast_nullable_to_non_nullable
as int,limitSerial: null == limitSerial ? _self.limitSerial : limitSerial // ignore: cast_nullable_to_non_nullable
as int,
  ));
}

}



/// @nodoc


class _InviteUsersState implements InviteUsersState {
  const _InviteUsersState({this.quota, this.quotaFailure, this.query = '',  List<InvitationCandidate> candidates = const <InvitationCandidate>[], this.searching = false, this.searchFailure,  List<String> selected = const <String>[], this.sending = false, this.sentSerial = 0, this.failure, this.failureSerial = 0, this.limitSerial = 0}): _candidates = candidates,_selected = selected;
  

@override final  InvitationQuota? quota;
@override final  Failure? quotaFailure;
@override@JsonKey() final  String query;
 final  List<InvitationCandidate> _candidates;
@override@JsonKey() List<InvitationCandidate> get candidates {
  if (_candidates is EqualUnmodifiableListView) return _candidates;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_candidates);
}

@override@JsonKey() final  bool searching;
@override final  Failure? searchFailure;
/// The ticked people, in the order they were ticked.
 final  List<String> _selected;
/// The ticked people, in the order they were ticked.
@override@JsonKey() List<String> get selected {
  if (_selected is EqualUnmodifiableListView) return _selected;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_selected);
}

@override@JsonKey() final  bool sending;
/// Counts the sent batches, so the screen confirms each one.
@override@JsonKey() final  int sentSerial;
@override final  Failure? failure;
@override@JsonKey() final  int failureSerial;
/// Counts the taps on a person once the daily limit is reached.
@override@JsonKey() final  int limitSerial;

/// Create a copy of InviteUsersState
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$InviteUsersStateCopyWith<_InviteUsersState> get copyWith => __$InviteUsersStateCopyWithImpl<_InviteUsersState>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _InviteUsersState&&(identical(other.quota, quota) || other.quota == quota)&&(identical(other.quotaFailure, quotaFailure) || other.quotaFailure == quotaFailure)&&(identical(other.query, query) || other.query == query)&&const DeepCollectionEquality().equals(other.candidates, _candidates)&&(identical(other.searching, searching) || other.searching == searching)&&(identical(other.searchFailure, searchFailure) || other.searchFailure == searchFailure)&&const DeepCollectionEquality().equals(other.selected, _selected)&&(identical(other.sending, sending) || other.sending == sending)&&(identical(other.sentSerial, sentSerial) || other.sentSerial == sentSerial)&&(identical(other.failure, failure) || other.failure == failure)&&(identical(other.failureSerial, failureSerial) || other.failureSerial == failureSerial)&&(identical(other.limitSerial, limitSerial) || other.limitSerial == limitSerial));
}


@override
int get hashCode {
    return Object.hash(runtimeType,quota,quotaFailure,query,const DeepCollectionEquality().hash(_candidates),searching,searchFailure,const DeepCollectionEquality().hash(_selected),sending,sentSerial,failure,failureSerial,limitSerial);
}

@override
String toString() {
    return 'InviteUsersState(quota: $quota, quotaFailure: $quotaFailure, query: $query, candidates: $candidates, searching: $searching, searchFailure: $searchFailure, selected: $selected, sending: $sending, sentSerial: $sentSerial, failure: $failure, failureSerial: $failureSerial, limitSerial: $limitSerial)';
}


}

/// @nodoc
abstract mixin class _$InviteUsersStateCopyWith<$Res> implements $InviteUsersStateCopyWith<$Res> {
  factory _$InviteUsersStateCopyWith(_InviteUsersState value, $Res Function(_InviteUsersState) _then) = __$InviteUsersStateCopyWithImpl;
@override @useResult
$Res call({
 InvitationQuota? quota, Failure? quotaFailure, String query, List<InvitationCandidate> candidates, bool searching, Failure? searchFailure, List<String> selected, bool sending, int sentSerial, Failure? failure, int failureSerial, int limitSerial
});




}
/// @nodoc
class __$InviteUsersStateCopyWithImpl<$Res>
    implements _$InviteUsersStateCopyWith<$Res> {
  __$InviteUsersStateCopyWithImpl(this._self, this._then);

  final _InviteUsersState _self;
  final $Res Function(_InviteUsersState) _then;

/// Create a copy of InviteUsersState
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? quota = freezed,Object? quotaFailure = freezed,Object? query = null,Object? candidates = null,Object? searching = null,Object? searchFailure = freezed,Object? selected = null,Object? sending = null,Object? sentSerial = null,Object? failure = freezed,Object? failureSerial = null,Object? limitSerial = null,}) {
  return _then(_InviteUsersState(
quota: freezed == quota ? _self.quota : quota // ignore: cast_nullable_to_non_nullable
as InvitationQuota?,quotaFailure: freezed == quotaFailure ? _self.quotaFailure : quotaFailure // ignore: cast_nullable_to_non_nullable
as Failure?,query: null == query ? _self.query : query // ignore: cast_nullable_to_non_nullable
as String,candidates: null == candidates ? _self._candidates : candidates // ignore: cast_nullable_to_non_nullable
as List<InvitationCandidate>,searching: null == searching ? _self.searching : searching // ignore: cast_nullable_to_non_nullable
as bool,searchFailure: freezed == searchFailure ? _self.searchFailure : searchFailure // ignore: cast_nullable_to_non_nullable
as Failure?,selected: null == selected ? _self._selected : selected // ignore: cast_nullable_to_non_nullable
as List<String>,sending: null == sending ? _self.sending : sending // ignore: cast_nullable_to_non_nullable
as bool,sentSerial: null == sentSerial ? _self.sentSerial : sentSerial // ignore: cast_nullable_to_non_nullable
as int,failure: freezed == failure ? _self.failure : failure // ignore: cast_nullable_to_non_nullable
as Failure?,failureSerial: null == failureSerial ? _self.failureSerial : failureSerial // ignore: cast_nullable_to_non_nullable
as int,limitSerial: null == limitSerial ? _self.limitSerial : limitSerial // ignore: cast_nullable_to_non_nullable
as int,
  ));
}


}

// dart format on
