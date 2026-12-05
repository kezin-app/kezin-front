// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'place_detail_bloc.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format off
T _$identity<T>(T value) => value;
/// @nodoc
mixin _$PlaceDetailEvent {





@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is PlaceDetailEvent);
}


@override
int get hashCode => runtimeType.hashCode;

@override
String toString() {
    return 'PlaceDetailEvent()';
}


}

/// @nodoc
class $PlaceDetailEventCopyWith<$Res>  {
$PlaceDetailEventCopyWith(PlaceDetailEvent _, $Res Function(PlaceDetailEvent) __);
}



/// @nodoc


class _Started implements PlaceDetailEvent {
  const _Started();
  






@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _Started);
}


@override
int get hashCode => runtimeType.hashCode;

@override
String toString() {
    return 'PlaceDetailEvent.started()';
}


}




/// @nodoc
mixin _$PlaceDetailState {

 StateStatus get status; PlaceDetails? get place;/// A retry after an error runs: the error stays on screen and its Retry
/// button shows its loading state.
 bool get retrying;
/// Create a copy of PlaceDetailState
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$PlaceDetailStateCopyWith<PlaceDetailState> get copyWith => _$PlaceDetailStateCopyWithImpl<PlaceDetailState>(this as PlaceDetailState, _$identity);



@override
bool operator ==(Object other) {
  final _this = this as PlaceDetailState;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is PlaceDetailState&&(identical(other.status, _this.status) || other.status == _this.status)&&(identical(other.place, _this.place) || other.place == _this.place)&&(identical(other.retrying, _this.retrying) || other.retrying == _this.retrying));
}


@override
int get hashCode {
  final _this = this as PlaceDetailState;
  return Object.hash(runtimeType,_this.status,_this.place,_this.retrying);
}

@override
String toString() {
  final _this = this as PlaceDetailState;
  return 'PlaceDetailState(status: ${_this.status}, place: ${_this.place}, retrying: ${_this.retrying})';
}


}

/// @nodoc
abstract mixin class $PlaceDetailStateCopyWith<$Res>  {
  factory $PlaceDetailStateCopyWith(PlaceDetailState value, $Res Function(PlaceDetailState) _then) = _$PlaceDetailStateCopyWithImpl;
@useResult
$Res call({
 StateStatus status, PlaceDetails? place, bool retrying
});


$StateStatusCopyWith<$Res> get status;

}
/// @nodoc
class _$PlaceDetailStateCopyWithImpl<$Res>
    implements $PlaceDetailStateCopyWith<$Res> {
  _$PlaceDetailStateCopyWithImpl(this._self, this._then);

  final PlaceDetailState _self;
  final $Res Function(PlaceDetailState) _then;

/// Create a copy of PlaceDetailState
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? status = null,Object? place = freezed,Object? retrying = null,}) {
  return _then(PlaceDetailState(
status: null == status ? _self.status : status // ignore: cast_nullable_to_non_nullable
as StateStatus,place: freezed == place ? _self.place : place // ignore: cast_nullable_to_non_nullable
as PlaceDetails?,retrying: null == retrying ? _self.retrying : retrying // ignore: cast_nullable_to_non_nullable
as bool,
  ));
}
/// Create a copy of PlaceDetailState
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


class _PlaceDetailState implements PlaceDetailState {
  const _PlaceDetailState({this.status = const StateStatus.initial(), this.place, this.retrying = false});
  

@override@JsonKey() final  StateStatus status;
@override final  PlaceDetails? place;
/// A retry after an error runs: the error stays on screen and its Retry
/// button shows its loading state.
@override@JsonKey() final  bool retrying;

/// Create a copy of PlaceDetailState
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$PlaceDetailStateCopyWith<_PlaceDetailState> get copyWith => __$PlaceDetailStateCopyWithImpl<_PlaceDetailState>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _PlaceDetailState&&(identical(other.status, status) || other.status == status)&&(identical(other.place, place) || other.place == place)&&(identical(other.retrying, retrying) || other.retrying == retrying));
}


@override
int get hashCode {
    return Object.hash(runtimeType,status,place,retrying);
}

@override
String toString() {
    return 'PlaceDetailState(status: $status, place: $place, retrying: $retrying)';
}


}

/// @nodoc
abstract mixin class _$PlaceDetailStateCopyWith<$Res> implements $PlaceDetailStateCopyWith<$Res> {
  factory _$PlaceDetailStateCopyWith(_PlaceDetailState value, $Res Function(_PlaceDetailState) _then) = __$PlaceDetailStateCopyWithImpl;
@override @useResult
$Res call({
 StateStatus status, PlaceDetails? place, bool retrying
});


@override $StateStatusCopyWith<$Res> get status;

}
/// @nodoc
class __$PlaceDetailStateCopyWithImpl<$Res>
    implements _$PlaceDetailStateCopyWith<$Res> {
  __$PlaceDetailStateCopyWithImpl(this._self, this._then);

  final _PlaceDetailState _self;
  final $Res Function(_PlaceDetailState) _then;

/// Create a copy of PlaceDetailState
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? status = null,Object? place = freezed,Object? retrying = null,}) {
  return _then(_PlaceDetailState(
status: null == status ? _self.status : status // ignore: cast_nullable_to_non_nullable
as StateStatus,place: freezed == place ? _self.place : place // ignore: cast_nullable_to_non_nullable
as PlaceDetails?,retrying: null == retrying ? _self.retrying : retrying // ignore: cast_nullable_to_non_nullable
as bool,
  ));
}

/// Create a copy of PlaceDetailState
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
