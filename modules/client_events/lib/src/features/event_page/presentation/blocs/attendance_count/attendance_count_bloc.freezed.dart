// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'attendance_count_bloc.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format off
T _$identity<T>(T value) => value;
/// @nodoc
mixin _$AttendanceCountEvent {





@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is AttendanceCountEvent);
}


@override
int get hashCode => runtimeType.hashCode;

@override
String toString() {
    return 'AttendanceCountEvent()';
}


}

/// @nodoc
class $AttendanceCountEventCopyWith<$Res>  {
$AttendanceCountEventCopyWith(AttendanceCountEvent _, $Res Function(AttendanceCountEvent) __);
}



/// @nodoc


class AttendanceCountStarted implements AttendanceCountEvent {
  const AttendanceCountStarted();
  






@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is AttendanceCountStarted);
}


@override
int get hashCode => runtimeType.hashCode;

@override
String toString() {
    return 'AttendanceCountEvent.started()';
}


}




/// @nodoc
mixin _$AttendanceCountState {

/// Set only when the counters were read.
 AttendanceCount? get count;
/// Create a copy of AttendanceCountState
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$AttendanceCountStateCopyWith<AttendanceCountState> get copyWith => _$AttendanceCountStateCopyWithImpl<AttendanceCountState>(this as AttendanceCountState, _$identity);



@override
bool operator ==(Object other) {
  final _this = this as AttendanceCountState;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is AttendanceCountState&&(identical(other.count, _this.count) || other.count == _this.count));
}


@override
int get hashCode {
  final _this = this as AttendanceCountState;
  return Object.hash(runtimeType,_this.count);
}

@override
String toString() {
  final _this = this as AttendanceCountState;
  return 'AttendanceCountState(count: ${_this.count})';
}


}

/// @nodoc
abstract mixin class $AttendanceCountStateCopyWith<$Res>  {
  factory $AttendanceCountStateCopyWith(AttendanceCountState value, $Res Function(AttendanceCountState) _then) = _$AttendanceCountStateCopyWithImpl;
@useResult
$Res call({
 AttendanceCount? count
});




}
/// @nodoc
class _$AttendanceCountStateCopyWithImpl<$Res>
    implements $AttendanceCountStateCopyWith<$Res> {
  _$AttendanceCountStateCopyWithImpl(this._self, this._then);

  final AttendanceCountState _self;
  final $Res Function(AttendanceCountState) _then;

/// Create a copy of AttendanceCountState
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? count = freezed,}) {
  return _then(AttendanceCountState(
count: freezed == count ? _self.count : count // ignore: cast_nullable_to_non_nullable
as AttendanceCount?,
  ));
}

}



/// @nodoc


class _AttendanceCountState implements AttendanceCountState {
  const _AttendanceCountState({this.count});
  

/// Set only when the counters were read.
@override final  AttendanceCount? count;

/// Create a copy of AttendanceCountState
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$AttendanceCountStateCopyWith<_AttendanceCountState> get copyWith => __$AttendanceCountStateCopyWithImpl<_AttendanceCountState>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _AttendanceCountState&&(identical(other.count, count) || other.count == count));
}


@override
int get hashCode {
    return Object.hash(runtimeType,count);
}

@override
String toString() {
    return 'AttendanceCountState(count: $count)';
}


}

/// @nodoc
abstract mixin class _$AttendanceCountStateCopyWith<$Res> implements $AttendanceCountStateCopyWith<$Res> {
  factory _$AttendanceCountStateCopyWith(_AttendanceCountState value, $Res Function(_AttendanceCountState) _then) = __$AttendanceCountStateCopyWithImpl;
@override @useResult
$Res call({
 AttendanceCount? count
});




}
/// @nodoc
class __$AttendanceCountStateCopyWithImpl<$Res>
    implements _$AttendanceCountStateCopyWith<$Res> {
  __$AttendanceCountStateCopyWithImpl(this._self, this._then);

  final _AttendanceCountState _self;
  final $Res Function(_AttendanceCountState) _then;

/// Create a copy of AttendanceCountState
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? count = freezed,}) {
  return _then(_AttendanceCountState(
count: freezed == count ? _self.count : count // ignore: cast_nullable_to_non_nullable
as AttendanceCount?,
  ));
}


}

// dart format on
