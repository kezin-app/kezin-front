// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'event_members_bloc.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format off
T _$identity<T>(T value) => value;
/// @nodoc
mixin _$EventMembersEvent {





@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is EventMembersEvent);
}


@override
int get hashCode => runtimeType.hashCode;

@override
String toString() {
    return 'EventMembersEvent()';
}


}

/// @nodoc
class $EventMembersEventCopyWith<$Res>  {
$EventMembersEventCopyWith(EventMembersEvent _, $Res Function(EventMembersEvent) __);
}



/// @nodoc


class EventMembersStarted implements EventMembersEvent {
  const EventMembersStarted();
  






@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is EventMembersStarted);
}


@override
int get hashCode => runtimeType.hashCode;

@override
String toString() {
    return 'EventMembersEvent.started()';
}


}




/// @nodoc


class EventMembersMoreRequested implements EventMembersEvent {
  const EventMembersMoreRequested();
  






@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is EventMembersMoreRequested);
}


@override
int get hashCode => runtimeType.hashCode;

@override
String toString() {
    return 'EventMembersEvent.moreRequested()';
}


}




/// @nodoc
mixin _$EventMembersState {

 StateStatus get status; List<EventMember> get members; bool get hasNext; int get page;
/// Create a copy of EventMembersState
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$EventMembersStateCopyWith<EventMembersState> get copyWith => _$EventMembersStateCopyWithImpl<EventMembersState>(this as EventMembersState, _$identity);



@override
bool operator ==(Object other) {
  final _this = this as EventMembersState;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is EventMembersState&&(identical(other.status, _this.status) || other.status == _this.status)&&const DeepCollectionEquality().equals(other.members, _this.members)&&(identical(other.hasNext, _this.hasNext) || other.hasNext == _this.hasNext)&&(identical(other.page, _this.page) || other.page == _this.page));
}


@override
int get hashCode {
  final _this = this as EventMembersState;
  return Object.hash(runtimeType,_this.status,const DeepCollectionEquality().hash(_this.members),_this.hasNext,_this.page);
}

@override
String toString() {
  final _this = this as EventMembersState;
  return 'EventMembersState(status: ${_this.status}, members: ${_this.members}, hasNext: ${_this.hasNext}, page: ${_this.page})';
}


}

/// @nodoc
abstract mixin class $EventMembersStateCopyWith<$Res>  {
  factory $EventMembersStateCopyWith(EventMembersState value, $Res Function(EventMembersState) _then) = _$EventMembersStateCopyWithImpl;
@useResult
$Res call({
 StateStatus status, List<EventMember> members, bool hasNext, int page
});


$StateStatusCopyWith<$Res> get status;

}
/// @nodoc
class _$EventMembersStateCopyWithImpl<$Res>
    implements $EventMembersStateCopyWith<$Res> {
  _$EventMembersStateCopyWithImpl(this._self, this._then);

  final EventMembersState _self;
  final $Res Function(EventMembersState) _then;

/// Create a copy of EventMembersState
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? status = null,Object? members = null,Object? hasNext = null,Object? page = null,}) {
  return _then(EventMembersState(
status: null == status ? _self.status : status // ignore: cast_nullable_to_non_nullable
as StateStatus,members: null == members ? _self.members : members // ignore: cast_nullable_to_non_nullable
as List<EventMember>,hasNext: null == hasNext ? _self.hasNext : hasNext // ignore: cast_nullable_to_non_nullable
as bool,page: null == page ? _self.page : page // ignore: cast_nullable_to_non_nullable
as int,
  ));
}
/// Create a copy of EventMembersState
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


class _EventMembersState implements EventMembersState {
  const _EventMembersState({this.status = const StateStatus.initial(),  List<EventMember> members = const <EventMember>[], this.hasNext = false, this.page = 0}): _members = members;
  

@override@JsonKey() final  StateStatus status;
 final  List<EventMember> _members;
@override@JsonKey() List<EventMember> get members {
  if (_members is EqualUnmodifiableListView) return _members;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_members);
}

@override@JsonKey() final  bool hasNext;
@override@JsonKey() final  int page;

/// Create a copy of EventMembersState
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$EventMembersStateCopyWith<_EventMembersState> get copyWith => __$EventMembersStateCopyWithImpl<_EventMembersState>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _EventMembersState&&(identical(other.status, status) || other.status == status)&&const DeepCollectionEquality().equals(other.members, _members)&&(identical(other.hasNext, hasNext) || other.hasNext == hasNext)&&(identical(other.page, page) || other.page == page));
}


@override
int get hashCode {
    return Object.hash(runtimeType,status,const DeepCollectionEquality().hash(_members),hasNext,page);
}

@override
String toString() {
    return 'EventMembersState(status: $status, members: $members, hasNext: $hasNext, page: $page)';
}


}

/// @nodoc
abstract mixin class _$EventMembersStateCopyWith<$Res> implements $EventMembersStateCopyWith<$Res> {
  factory _$EventMembersStateCopyWith(_EventMembersState value, $Res Function(_EventMembersState) _then) = __$EventMembersStateCopyWithImpl;
@override @useResult
$Res call({
 StateStatus status, List<EventMember> members, bool hasNext, int page
});


@override $StateStatusCopyWith<$Res> get status;

}
/// @nodoc
class __$EventMembersStateCopyWithImpl<$Res>
    implements _$EventMembersStateCopyWith<$Res> {
  __$EventMembersStateCopyWithImpl(this._self, this._then);

  final _EventMembersState _self;
  final $Res Function(_EventMembersState) _then;

/// Create a copy of EventMembersState
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? status = null,Object? members = null,Object? hasNext = null,Object? page = null,}) {
  return _then(_EventMembersState(
status: null == status ? _self.status : status // ignore: cast_nullable_to_non_nullable
as StateStatus,members: null == members ? _self._members : members // ignore: cast_nullable_to_non_nullable
as List<EventMember>,hasNext: null == hasNext ? _self.hasNext : hasNext // ignore: cast_nullable_to_non_nullable
as bool,page: null == page ? _self.page : page // ignore: cast_nullable_to_non_nullable
as int,
  ));
}

/// Create a copy of EventMembersState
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
