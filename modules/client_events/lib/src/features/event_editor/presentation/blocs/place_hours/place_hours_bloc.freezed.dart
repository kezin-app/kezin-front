// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'place_hours_bloc.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format off
T _$identity<T>(T value) => value;
/// @nodoc
mixin _$PlaceHoursEvent {

 String? get placeId; DateTime? get startAt; DateTime? get endAt;
/// Create a copy of PlaceHoursEvent
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$PlaceHoursEventCopyWith<PlaceHoursEvent> get copyWith => _$PlaceHoursEventCopyWithImpl<PlaceHoursEvent>(this as PlaceHoursEvent, _$identity);



@override
bool operator ==(Object other) {
  final _this = this as PlaceHoursEvent;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is PlaceHoursEvent&&(identical(other.placeId, _this.placeId) || other.placeId == _this.placeId)&&(identical(other.startAt, _this.startAt) || other.startAt == _this.startAt)&&(identical(other.endAt, _this.endAt) || other.endAt == _this.endAt));
}


@override
int get hashCode {
  final _this = this as PlaceHoursEvent;
  return Object.hash(runtimeType,_this.placeId,_this.startAt,_this.endAt);
}

@override
String toString() {
  final _this = this as PlaceHoursEvent;
  return 'PlaceHoursEvent(placeId: ${_this.placeId}, startAt: ${_this.startAt}, endAt: ${_this.endAt})';
}


}

/// @nodoc
abstract mixin class $PlaceHoursEventCopyWith<$Res>  {
  factory $PlaceHoursEventCopyWith(PlaceHoursEvent value, $Res Function(PlaceHoursEvent) _then) = _$PlaceHoursEventCopyWithImpl;
@useResult
$Res call({
 String? placeId, DateTime? startAt, DateTime? endAt
});




}
/// @nodoc
class _$PlaceHoursEventCopyWithImpl<$Res>
    implements $PlaceHoursEventCopyWith<$Res> {
  _$PlaceHoursEventCopyWithImpl(this._self, this._then);

  final PlaceHoursEvent _self;
  final $Res Function(PlaceHoursEvent) _then;

/// Create a copy of PlaceHoursEvent
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? placeId = freezed,Object? startAt = freezed,Object? endAt = freezed,}) {
  return _then(PlaceHoursEvent.checked(
placeId: freezed == placeId ? _self.placeId : placeId // ignore: cast_nullable_to_non_nullable
as String?,startAt: freezed == startAt ? _self.startAt : startAt // ignore: cast_nullable_to_non_nullable
as DateTime?,endAt: freezed == endAt ? _self.endAt : endAt // ignore: cast_nullable_to_non_nullable
as DateTime?,
  ));
}

}



/// @nodoc


class _Checked implements PlaceHoursEvent {
  const _Checked({this.placeId, this.startAt, this.endAt});
  

@override final  String? placeId;
@override final  DateTime? startAt;
@override final  DateTime? endAt;

/// Create a copy of PlaceHoursEvent
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$CheckedCopyWith<_Checked> get copyWith => __$CheckedCopyWithImpl<_Checked>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _Checked&&(identical(other.placeId, placeId) || other.placeId == placeId)&&(identical(other.startAt, startAt) || other.startAt == startAt)&&(identical(other.endAt, endAt) || other.endAt == endAt));
}


@override
int get hashCode {
    return Object.hash(runtimeType,placeId,startAt,endAt);
}

@override
String toString() {
    return 'PlaceHoursEvent.checked(placeId: $placeId, startAt: $startAt, endAt: $endAt)';
}


}

/// @nodoc
abstract mixin class _$CheckedCopyWith<$Res> implements $PlaceHoursEventCopyWith<$Res> {
  factory _$CheckedCopyWith(_Checked value, $Res Function(_Checked) _then) = __$CheckedCopyWithImpl;
@override @useResult
$Res call({
 String? placeId, DateTime? startAt, DateTime? endAt
});




}
/// @nodoc
class __$CheckedCopyWithImpl<$Res>
    implements _$CheckedCopyWith<$Res> {
  __$CheckedCopyWithImpl(this._self, this._then);

  final _Checked _self;
  final $Res Function(_Checked) _then;

/// Create a copy of PlaceHoursEvent
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? placeId = freezed,Object? startAt = freezed,Object? endAt = freezed,}) {
  return _then(_Checked(
placeId: freezed == placeId ? _self.placeId : placeId // ignore: cast_nullable_to_non_nullable
as String?,startAt: freezed == startAt ? _self.startAt : startAt // ignore: cast_nullable_to_non_nullable
as DateTime?,endAt: freezed == endAt ? _self.endAt : endAt // ignore: cast_nullable_to_non_nullable
as DateTime?,
  ));
}


}

/// @nodoc
mixin _$PlaceHoursState {

/// The place, when it is closed at the event time or for the season.
 PlaceSummary? get closedPlace;
/// Create a copy of PlaceHoursState
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$PlaceHoursStateCopyWith<PlaceHoursState> get copyWith => _$PlaceHoursStateCopyWithImpl<PlaceHoursState>(this as PlaceHoursState, _$identity);



@override
bool operator ==(Object other) {
  final _this = this as PlaceHoursState;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is PlaceHoursState&&(identical(other.closedPlace, _this.closedPlace) || other.closedPlace == _this.closedPlace));
}


@override
int get hashCode {
  final _this = this as PlaceHoursState;
  return Object.hash(runtimeType,_this.closedPlace);
}

@override
String toString() {
  final _this = this as PlaceHoursState;
  return 'PlaceHoursState(closedPlace: ${_this.closedPlace})';
}


}

/// @nodoc
abstract mixin class $PlaceHoursStateCopyWith<$Res>  {
  factory $PlaceHoursStateCopyWith(PlaceHoursState value, $Res Function(PlaceHoursState) _then) = _$PlaceHoursStateCopyWithImpl;
@useResult
$Res call({
 PlaceSummary? closedPlace
});




}
/// @nodoc
class _$PlaceHoursStateCopyWithImpl<$Res>
    implements $PlaceHoursStateCopyWith<$Res> {
  _$PlaceHoursStateCopyWithImpl(this._self, this._then);

  final PlaceHoursState _self;
  final $Res Function(PlaceHoursState) _then;

/// Create a copy of PlaceHoursState
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? closedPlace = freezed,}) {
  return _then(PlaceHoursState(
closedPlace: freezed == closedPlace ? _self.closedPlace : closedPlace // ignore: cast_nullable_to_non_nullable
as PlaceSummary?,
  ));
}

}



/// @nodoc


class _PlaceHoursState implements PlaceHoursState {
  const _PlaceHoursState({this.closedPlace});
  

/// The place, when it is closed at the event time or for the season.
@override final  PlaceSummary? closedPlace;

/// Create a copy of PlaceHoursState
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$PlaceHoursStateCopyWith<_PlaceHoursState> get copyWith => __$PlaceHoursStateCopyWithImpl<_PlaceHoursState>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _PlaceHoursState&&(identical(other.closedPlace, closedPlace) || other.closedPlace == closedPlace));
}


@override
int get hashCode {
    return Object.hash(runtimeType,closedPlace);
}

@override
String toString() {
    return 'PlaceHoursState(closedPlace: $closedPlace)';
}


}

/// @nodoc
abstract mixin class _$PlaceHoursStateCopyWith<$Res> implements $PlaceHoursStateCopyWith<$Res> {
  factory _$PlaceHoursStateCopyWith(_PlaceHoursState value, $Res Function(_PlaceHoursState) _then) = __$PlaceHoursStateCopyWithImpl;
@override @useResult
$Res call({
 PlaceSummary? closedPlace
});




}
/// @nodoc
class __$PlaceHoursStateCopyWithImpl<$Res>
    implements _$PlaceHoursStateCopyWith<$Res> {
  __$PlaceHoursStateCopyWithImpl(this._self, this._then);

  final _PlaceHoursState _self;
  final $Res Function(_PlaceHoursState) _then;

/// Create a copy of PlaceHoursState
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? closedPlace = freezed,}) {
  return _then(_PlaceHoursState(
closedPlace: freezed == closedPlace ? _self.closedPlace : closedPlace // ignore: cast_nullable_to_non_nullable
as PlaceSummary?,
  ));
}


}

// dart format on
