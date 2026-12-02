// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'block_confirmation_bloc.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format off
T _$identity<T>(T value) => value;
/// @nodoc
mixin _$BlockConfirmationEvent {





@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is BlockConfirmationEvent);
}


@override
int get hashCode => runtimeType.hashCode;

@override
String toString() {
    return 'BlockConfirmationEvent()';
}


}

/// @nodoc
class $BlockConfirmationEventCopyWith<$Res>  {
$BlockConfirmationEventCopyWith(BlockConfirmationEvent _, $Res Function(BlockConfirmationEvent) __);
}



/// @nodoc


class BlockConfirmed implements BlockConfirmationEvent {
  const BlockConfirmed();
  






@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is BlockConfirmed);
}


@override
int get hashCode => runtimeType.hashCode;

@override
String toString() {
    return 'BlockConfirmationEvent.confirmed()';
}


}




/// @nodoc


class BlockUndone implements BlockConfirmationEvent {
  const BlockUndone();
  






@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is BlockUndone);
}


@override
int get hashCode => runtimeType.hashCode;

@override
String toString() {
    return 'BlockConfirmationEvent.undone()';
}


}




/// @nodoc
mixin _$BlockConfirmationState {

 StateStatus get status;/// The block applied.
 bool get blocked;/// The block was taken back with Undo.
 bool get undone;
/// Create a copy of BlockConfirmationState
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$BlockConfirmationStateCopyWith<BlockConfirmationState> get copyWith => _$BlockConfirmationStateCopyWithImpl<BlockConfirmationState>(this as BlockConfirmationState, _$identity);



@override
bool operator ==(Object other) {
  final _this = this as BlockConfirmationState;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is BlockConfirmationState&&(identical(other.status, _this.status) || other.status == _this.status)&&(identical(other.blocked, _this.blocked) || other.blocked == _this.blocked)&&(identical(other.undone, _this.undone) || other.undone == _this.undone));
}


@override
int get hashCode {
  final _this = this as BlockConfirmationState;
  return Object.hash(runtimeType,_this.status,_this.blocked,_this.undone);
}

@override
String toString() {
  final _this = this as BlockConfirmationState;
  return 'BlockConfirmationState(status: ${_this.status}, blocked: ${_this.blocked}, undone: ${_this.undone})';
}


}

/// @nodoc
abstract mixin class $BlockConfirmationStateCopyWith<$Res>  {
  factory $BlockConfirmationStateCopyWith(BlockConfirmationState value, $Res Function(BlockConfirmationState) _then) = _$BlockConfirmationStateCopyWithImpl;
@useResult
$Res call({
 StateStatus status, bool blocked, bool undone
});


$StateStatusCopyWith<$Res> get status;

}
/// @nodoc
class _$BlockConfirmationStateCopyWithImpl<$Res>
    implements $BlockConfirmationStateCopyWith<$Res> {
  _$BlockConfirmationStateCopyWithImpl(this._self, this._then);

  final BlockConfirmationState _self;
  final $Res Function(BlockConfirmationState) _then;

/// Create a copy of BlockConfirmationState
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? status = null,Object? blocked = null,Object? undone = null,}) {
  return _then(BlockConfirmationState(
status: null == status ? _self.status : status // ignore: cast_nullable_to_non_nullable
as StateStatus,blocked: null == blocked ? _self.blocked : blocked // ignore: cast_nullable_to_non_nullable
as bool,undone: null == undone ? _self.undone : undone // ignore: cast_nullable_to_non_nullable
as bool,
  ));
}
/// Create a copy of BlockConfirmationState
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


class _BlockConfirmationState implements BlockConfirmationState {
  const _BlockConfirmationState({this.status = const StateStatus.initial(), this.blocked = false, this.undone = false});
  

@override@JsonKey() final  StateStatus status;
/// The block applied.
@override@JsonKey() final  bool blocked;
/// The block was taken back with Undo.
@override@JsonKey() final  bool undone;

/// Create a copy of BlockConfirmationState
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$BlockConfirmationStateCopyWith<_BlockConfirmationState> get copyWith => __$BlockConfirmationStateCopyWithImpl<_BlockConfirmationState>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _BlockConfirmationState&&(identical(other.status, status) || other.status == status)&&(identical(other.blocked, blocked) || other.blocked == blocked)&&(identical(other.undone, undone) || other.undone == undone));
}


@override
int get hashCode {
    return Object.hash(runtimeType,status,blocked,undone);
}

@override
String toString() {
    return 'BlockConfirmationState(status: $status, blocked: $blocked, undone: $undone)';
}


}

/// @nodoc
abstract mixin class _$BlockConfirmationStateCopyWith<$Res> implements $BlockConfirmationStateCopyWith<$Res> {
  factory _$BlockConfirmationStateCopyWith(_BlockConfirmationState value, $Res Function(_BlockConfirmationState) _then) = __$BlockConfirmationStateCopyWithImpl;
@override @useResult
$Res call({
 StateStatus status, bool blocked, bool undone
});


@override $StateStatusCopyWith<$Res> get status;

}
/// @nodoc
class __$BlockConfirmationStateCopyWithImpl<$Res>
    implements _$BlockConfirmationStateCopyWith<$Res> {
  __$BlockConfirmationStateCopyWithImpl(this._self, this._then);

  final _BlockConfirmationState _self;
  final $Res Function(_BlockConfirmationState) _then;

/// Create a copy of BlockConfirmationState
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? status = null,Object? blocked = null,Object? undone = null,}) {
  return _then(_BlockConfirmationState(
status: null == status ? _self.status : status // ignore: cast_nullable_to_non_nullable
as StateStatus,blocked: null == blocked ? _self.blocked : blocked // ignore: cast_nullable_to_non_nullable
as bool,undone: null == undone ? _self.undone : undone // ignore: cast_nullable_to_non_nullable
as bool,
  ));
}

/// Create a copy of BlockConfirmationState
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
