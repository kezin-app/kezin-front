// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'feed_filters_bloc.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format off
T _$identity<T>(T value) => value;
/// @nodoc
mixin _$FeedFiltersEvent {





@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is FeedFiltersEvent);
}


@override
int get hashCode => runtimeType.hashCode;

@override
String toString() {
    return 'FeedFiltersEvent()';
}


}

/// @nodoc
class $FeedFiltersEventCopyWith<$Res>  {
$FeedFiltersEventCopyWith(FeedFiltersEvent _, $Res Function(FeedFiltersEvent) __);
}



/// @nodoc


class _Started implements FeedFiltersEvent {
  const _Started();
  






@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _Started);
}


@override
int get hashCode => runtimeType.hashCode;

@override
String toString() {
    return 'FeedFiltersEvent.started()';
}


}




/// @nodoc


class _Applied implements FeedFiltersEvent {
  const _Applied(this.filters);
  

 final  FeedFilters filters;

/// Create a copy of FeedFiltersEvent
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$AppliedCopyWith<_Applied> get copyWith => __$AppliedCopyWithImpl<_Applied>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _Applied&&(identical(other.filters, filters) || other.filters == filters));
}


@override
int get hashCode {
    return Object.hash(runtimeType,filters);
}

@override
String toString() {
    return 'FeedFiltersEvent.applied(filters: $filters)';
}


}

/// @nodoc
abstract mixin class _$AppliedCopyWith<$Res> implements $FeedFiltersEventCopyWith<$Res> {
  factory _$AppliedCopyWith(_Applied value, $Res Function(_Applied) _then) = __$AppliedCopyWithImpl;
@useResult
$Res call({
 FeedFilters filters
});




}
/// @nodoc
class __$AppliedCopyWithImpl<$Res>
    implements _$AppliedCopyWith<$Res> {
  __$AppliedCopyWithImpl(this._self, this._then);

  final _Applied _self;
  final $Res Function(_Applied) _then;

/// Create a copy of FeedFiltersEvent
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') $Res call({Object? filters = null,}) {
  return _then(_Applied(
null == filters ? _self.filters : filters // ignore: cast_nullable_to_non_nullable
as FeedFilters,
  ));
}


}

/// @nodoc
mixin _$FeedFiltersState {

 FeedFilters get filters;/// Why the last apply failed; the previous filters stay.
 Failure? get failure;/// Counts failures so each one is shown once.
 int get failureSerial;/// Counts applied changes: the feed and the search reload on each.
 int get appliedSerial;
/// Create a copy of FeedFiltersState
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$FeedFiltersStateCopyWith<FeedFiltersState> get copyWith => _$FeedFiltersStateCopyWithImpl<FeedFiltersState>(this as FeedFiltersState, _$identity);



@override
bool operator ==(Object other) {
  final _this = this as FeedFiltersState;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is FeedFiltersState&&(identical(other.filters, _this.filters) || other.filters == _this.filters)&&(identical(other.failure, _this.failure) || other.failure == _this.failure)&&(identical(other.failureSerial, _this.failureSerial) || other.failureSerial == _this.failureSerial)&&(identical(other.appliedSerial, _this.appliedSerial) || other.appliedSerial == _this.appliedSerial));
}


@override
int get hashCode {
  final _this = this as FeedFiltersState;
  return Object.hash(runtimeType,_this.filters,_this.failure,_this.failureSerial,_this.appliedSerial);
}

@override
String toString() {
  final _this = this as FeedFiltersState;
  return 'FeedFiltersState(filters: ${_this.filters}, failure: ${_this.failure}, failureSerial: ${_this.failureSerial}, appliedSerial: ${_this.appliedSerial})';
}


}

/// @nodoc
abstract mixin class $FeedFiltersStateCopyWith<$Res>  {
  factory $FeedFiltersStateCopyWith(FeedFiltersState value, $Res Function(FeedFiltersState) _then) = _$FeedFiltersStateCopyWithImpl;
@useResult
$Res call({
 FeedFilters filters, Failure? failure, int failureSerial, int appliedSerial
});




}
/// @nodoc
class _$FeedFiltersStateCopyWithImpl<$Res>
    implements $FeedFiltersStateCopyWith<$Res> {
  _$FeedFiltersStateCopyWithImpl(this._self, this._then);

  final FeedFiltersState _self;
  final $Res Function(FeedFiltersState) _then;

/// Create a copy of FeedFiltersState
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? filters = null,Object? failure = freezed,Object? failureSerial = null,Object? appliedSerial = null,}) {
  return _then(FeedFiltersState(
filters: null == filters ? _self.filters : filters // ignore: cast_nullable_to_non_nullable
as FeedFilters,failure: freezed == failure ? _self.failure : failure // ignore: cast_nullable_to_non_nullable
as Failure?,failureSerial: null == failureSerial ? _self.failureSerial : failureSerial // ignore: cast_nullable_to_non_nullable
as int,appliedSerial: null == appliedSerial ? _self.appliedSerial : appliedSerial // ignore: cast_nullable_to_non_nullable
as int,
  ));
}

}



/// @nodoc


class _FeedFiltersState implements FeedFiltersState {
  const _FeedFiltersState({this.filters = FeedFilters.empty, this.failure, this.failureSerial = 0, this.appliedSerial = 0});
  

@override@JsonKey() final  FeedFilters filters;
/// Why the last apply failed; the previous filters stay.
@override final  Failure? failure;
/// Counts failures so each one is shown once.
@override@JsonKey() final  int failureSerial;
/// Counts applied changes: the feed and the search reload on each.
@override@JsonKey() final  int appliedSerial;

/// Create a copy of FeedFiltersState
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$FeedFiltersStateCopyWith<_FeedFiltersState> get copyWith => __$FeedFiltersStateCopyWithImpl<_FeedFiltersState>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _FeedFiltersState&&(identical(other.filters, filters) || other.filters == filters)&&(identical(other.failure, failure) || other.failure == failure)&&(identical(other.failureSerial, failureSerial) || other.failureSerial == failureSerial)&&(identical(other.appliedSerial, appliedSerial) || other.appliedSerial == appliedSerial));
}


@override
int get hashCode {
    return Object.hash(runtimeType,filters,failure,failureSerial,appliedSerial);
}

@override
String toString() {
    return 'FeedFiltersState(filters: $filters, failure: $failure, failureSerial: $failureSerial, appliedSerial: $appliedSerial)';
}


}

/// @nodoc
abstract mixin class _$FeedFiltersStateCopyWith<$Res> implements $FeedFiltersStateCopyWith<$Res> {
  factory _$FeedFiltersStateCopyWith(_FeedFiltersState value, $Res Function(_FeedFiltersState) _then) = __$FeedFiltersStateCopyWithImpl;
@override @useResult
$Res call({
 FeedFilters filters, Failure? failure, int failureSerial, int appliedSerial
});




}
/// @nodoc
class __$FeedFiltersStateCopyWithImpl<$Res>
    implements _$FeedFiltersStateCopyWith<$Res> {
  __$FeedFiltersStateCopyWithImpl(this._self, this._then);

  final _FeedFiltersState _self;
  final $Res Function(_FeedFiltersState) _then;

/// Create a copy of FeedFiltersState
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? filters = null,Object? failure = freezed,Object? failureSerial = null,Object? appliedSerial = null,}) {
  return _then(_FeedFiltersState(
filters: null == filters ? _self.filters : filters // ignore: cast_nullable_to_non_nullable
as FeedFilters,failure: freezed == failure ? _self.failure : failure // ignore: cast_nullable_to_non_nullable
as Failure?,failureSerial: null == failureSerial ? _self.failureSerial : failureSerial // ignore: cast_nullable_to_non_nullable
as int,appliedSerial: null == appliedSerial ? _self.appliedSerial : appliedSerial // ignore: cast_nullable_to_non_nullable
as int,
  ));
}


}

// dart format on
