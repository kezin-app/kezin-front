// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'blocked_users_bloc.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format off
T _$identity<T>(T value) => value;
/// @nodoc
mixin _$BlockedUsersEvent {





@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is BlockedUsersEvent);
}


@override
int get hashCode => runtimeType.hashCode;

@override
String toString() {
    return 'BlockedUsersEvent()';
}


}

/// @nodoc
class $BlockedUsersEventCopyWith<$Res>  {
$BlockedUsersEventCopyWith(BlockedUsersEvent _, $Res Function(BlockedUsersEvent) __);
}



/// @nodoc


class BlockedUsersStarted implements BlockedUsersEvent {
  const BlockedUsersStarted();
  






@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is BlockedUsersStarted);
}


@override
int get hashCode => runtimeType.hashCode;

@override
String toString() {
    return 'BlockedUsersEvent.started()';
}


}




/// @nodoc


class BlockedUsersUnblocked implements BlockedUsersEvent {
  const BlockedUsersUnblocked(this.userId);
  

 final  String userId;

/// Create a copy of BlockedUsersEvent
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$BlockedUsersUnblockedCopyWith<BlockedUsersUnblocked> get copyWith => _$BlockedUsersUnblockedCopyWithImpl<BlockedUsersUnblocked>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is BlockedUsersUnblocked&&(identical(other.userId, userId) || other.userId == userId));
}


@override
int get hashCode {
    return Object.hash(runtimeType,userId);
}

@override
String toString() {
    return 'BlockedUsersEvent.unblocked(userId: $userId)';
}


}

/// @nodoc
abstract mixin class $BlockedUsersUnblockedCopyWith<$Res> implements $BlockedUsersEventCopyWith<$Res> {
  factory $BlockedUsersUnblockedCopyWith(BlockedUsersUnblocked value, $Res Function(BlockedUsersUnblocked) _then) = _$BlockedUsersUnblockedCopyWithImpl;
@useResult
$Res call({
 String userId
});




}
/// @nodoc
class _$BlockedUsersUnblockedCopyWithImpl<$Res>
    implements $BlockedUsersUnblockedCopyWith<$Res> {
  _$BlockedUsersUnblockedCopyWithImpl(this._self, this._then);

  final BlockedUsersUnblocked _self;
  final $Res Function(BlockedUsersUnblocked) _then;

/// Create a copy of BlockedUsersEvent
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') $Res call({Object? userId = null,}) {
  return _then(BlockedUsersUnblocked(
null == userId ? _self.userId : userId // ignore: cast_nullable_to_non_nullable
as String,
  ));
}


}

/// @nodoc


class BlockedUsersNoticeShown implements BlockedUsersEvent {
  const BlockedUsersNoticeShown();
  






@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is BlockedUsersNoticeShown);
}


@override
int get hashCode => runtimeType.hashCode;

@override
String toString() {
    return 'BlockedUsersEvent.noticeShown()';
}


}




/// @nodoc
mixin _$BlockedUsersState {

 StateStatus get status;/// Retry after a failed load is running: the error stays on screen
/// with its Retry button loading.
 bool get retrying; List<BlockedUser> get users;/// The person whose "Unblock" is running.
 String? get unblocking;/// The failure of the last "Unblock", shown once.
 Failure? get failure;
/// Create a copy of BlockedUsersState
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$BlockedUsersStateCopyWith<BlockedUsersState> get copyWith => _$BlockedUsersStateCopyWithImpl<BlockedUsersState>(this as BlockedUsersState, _$identity);



@override
bool operator ==(Object other) {
  final _this = this as BlockedUsersState;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is BlockedUsersState&&(identical(other.status, _this.status) || other.status == _this.status)&&(identical(other.retrying, _this.retrying) || other.retrying == _this.retrying)&&const DeepCollectionEquality().equals(other.users, _this.users)&&(identical(other.unblocking, _this.unblocking) || other.unblocking == _this.unblocking)&&(identical(other.failure, _this.failure) || other.failure == _this.failure));
}


@override
int get hashCode {
  final _this = this as BlockedUsersState;
  return Object.hash(runtimeType,_this.status,_this.retrying,const DeepCollectionEquality().hash(_this.users),_this.unblocking,_this.failure);
}

@override
String toString() {
  final _this = this as BlockedUsersState;
  return 'BlockedUsersState(status: ${_this.status}, retrying: ${_this.retrying}, users: ${_this.users}, unblocking: ${_this.unblocking}, failure: ${_this.failure})';
}


}

/// @nodoc
abstract mixin class $BlockedUsersStateCopyWith<$Res>  {
  factory $BlockedUsersStateCopyWith(BlockedUsersState value, $Res Function(BlockedUsersState) _then) = _$BlockedUsersStateCopyWithImpl;
@useResult
$Res call({
 StateStatus status, bool retrying, List<BlockedUser> users, String? unblocking, Failure? failure
});


$StateStatusCopyWith<$Res> get status;

}
/// @nodoc
class _$BlockedUsersStateCopyWithImpl<$Res>
    implements $BlockedUsersStateCopyWith<$Res> {
  _$BlockedUsersStateCopyWithImpl(this._self, this._then);

  final BlockedUsersState _self;
  final $Res Function(BlockedUsersState) _then;

/// Create a copy of BlockedUsersState
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? status = null,Object? retrying = null,Object? users = null,Object? unblocking = freezed,Object? failure = freezed,}) {
  return _then(BlockedUsersState(
status: null == status ? _self.status : status // ignore: cast_nullable_to_non_nullable
as StateStatus,retrying: null == retrying ? _self.retrying : retrying // ignore: cast_nullable_to_non_nullable
as bool,users: null == users ? _self.users : users // ignore: cast_nullable_to_non_nullable
as List<BlockedUser>,unblocking: freezed == unblocking ? _self.unblocking : unblocking // ignore: cast_nullable_to_non_nullable
as String?,failure: freezed == failure ? _self.failure : failure // ignore: cast_nullable_to_non_nullable
as Failure?,
  ));
}
/// Create a copy of BlockedUsersState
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


class _BlockedUsersState implements BlockedUsersState {
  const _BlockedUsersState({this.status = const StateStatus.initial(), this.retrying = false,  List<BlockedUser> users = const [], this.unblocking, this.failure}): _users = users;
  

@override@JsonKey() final  StateStatus status;
/// Retry after a failed load is running: the error stays on screen
/// with its Retry button loading.
@override@JsonKey() final  bool retrying;
 final  List<BlockedUser> _users;
@override@JsonKey() List<BlockedUser> get users {
  if (_users is EqualUnmodifiableListView) return _users;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_users);
}

/// The person whose "Unblock" is running.
@override final  String? unblocking;
/// The failure of the last "Unblock", shown once.
@override final  Failure? failure;

/// Create a copy of BlockedUsersState
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$BlockedUsersStateCopyWith<_BlockedUsersState> get copyWith => __$BlockedUsersStateCopyWithImpl<_BlockedUsersState>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _BlockedUsersState&&(identical(other.status, status) || other.status == status)&&(identical(other.retrying, retrying) || other.retrying == retrying)&&const DeepCollectionEquality().equals(other.users, _users)&&(identical(other.unblocking, unblocking) || other.unblocking == unblocking)&&(identical(other.failure, failure) || other.failure == failure));
}


@override
int get hashCode {
    return Object.hash(runtimeType,status,retrying,const DeepCollectionEquality().hash(_users),unblocking,failure);
}

@override
String toString() {
    return 'BlockedUsersState(status: $status, retrying: $retrying, users: $users, unblocking: $unblocking, failure: $failure)';
}


}

/// @nodoc
abstract mixin class _$BlockedUsersStateCopyWith<$Res> implements $BlockedUsersStateCopyWith<$Res> {
  factory _$BlockedUsersStateCopyWith(_BlockedUsersState value, $Res Function(_BlockedUsersState) _then) = __$BlockedUsersStateCopyWithImpl;
@override @useResult
$Res call({
 StateStatus status, bool retrying, List<BlockedUser> users, String? unblocking, Failure? failure
});


@override $StateStatusCopyWith<$Res> get status;

}
/// @nodoc
class __$BlockedUsersStateCopyWithImpl<$Res>
    implements _$BlockedUsersStateCopyWith<$Res> {
  __$BlockedUsersStateCopyWithImpl(this._self, this._then);

  final _BlockedUsersState _self;
  final $Res Function(_BlockedUsersState) _then;

/// Create a copy of BlockedUsersState
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? status = null,Object? retrying = null,Object? users = null,Object? unblocking = freezed,Object? failure = freezed,}) {
  return _then(_BlockedUsersState(
status: null == status ? _self.status : status // ignore: cast_nullable_to_non_nullable
as StateStatus,retrying: null == retrying ? _self.retrying : retrying // ignore: cast_nullable_to_non_nullable
as bool,users: null == users ? _self._users : users // ignore: cast_nullable_to_non_nullable
as List<BlockedUser>,unblocking: freezed == unblocking ? _self.unblocking : unblocking // ignore: cast_nullable_to_non_nullable
as String?,failure: freezed == failure ? _self.failure : failure // ignore: cast_nullable_to_non_nullable
as Failure?,
  ));
}

/// Create a copy of BlockedUsersState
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
