// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'popular_places_bloc.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format off
T _$identity<T>(T value) => value;
/// @nodoc
mixin _$PopularPlacesEvent {





@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is PopularPlacesEvent);
}


@override
int get hashCode => runtimeType.hashCode;

@override
String toString() {
    return 'PopularPlacesEvent()';
}


}

/// @nodoc
class $PopularPlacesEventCopyWith<$Res>  {
$PopularPlacesEventCopyWith(PopularPlacesEvent _, $Res Function(PopularPlacesEvent) __);
}



/// @nodoc


class _Started implements PopularPlacesEvent {
  const _Started();
  






@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _Started);
}


@override
int get hashCode => runtimeType.hashCode;

@override
String toString() {
    return 'PopularPlacesEvent.started()';
}


}




/// @nodoc
mixin _$PopularPlacesState {

 StateStatus get status; List<PopularPlace> get places;
/// Create a copy of PopularPlacesState
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$PopularPlacesStateCopyWith<PopularPlacesState> get copyWith => _$PopularPlacesStateCopyWithImpl<PopularPlacesState>(this as PopularPlacesState, _$identity);



@override
bool operator ==(Object other) {
  final _this = this as PopularPlacesState;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is PopularPlacesState&&(identical(other.status, _this.status) || other.status == _this.status)&&const DeepCollectionEquality().equals(other.places, _this.places));
}


@override
int get hashCode {
  final _this = this as PopularPlacesState;
  return Object.hash(runtimeType,_this.status,const DeepCollectionEquality().hash(_this.places));
}

@override
String toString() {
  final _this = this as PopularPlacesState;
  return 'PopularPlacesState(status: ${_this.status}, places: ${_this.places})';
}


}

/// @nodoc
abstract mixin class $PopularPlacesStateCopyWith<$Res>  {
  factory $PopularPlacesStateCopyWith(PopularPlacesState value, $Res Function(PopularPlacesState) _then) = _$PopularPlacesStateCopyWithImpl;
@useResult
$Res call({
 StateStatus status, List<PopularPlace> places
});


$StateStatusCopyWith<$Res> get status;

}
/// @nodoc
class _$PopularPlacesStateCopyWithImpl<$Res>
    implements $PopularPlacesStateCopyWith<$Res> {
  _$PopularPlacesStateCopyWithImpl(this._self, this._then);

  final PopularPlacesState _self;
  final $Res Function(PopularPlacesState) _then;

/// Create a copy of PopularPlacesState
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? status = null,Object? places = null,}) {
  return _then(PopularPlacesState(
status: null == status ? _self.status : status // ignore: cast_nullable_to_non_nullable
as StateStatus,places: null == places ? _self.places : places // ignore: cast_nullable_to_non_nullable
as List<PopularPlace>,
  ));
}
/// Create a copy of PopularPlacesState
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


class _PopularPlacesState implements PopularPlacesState {
  const _PopularPlacesState({this.status = const StateStatus.initial(),  List<PopularPlace> places = const <PopularPlace>[]}): _places = places;
  

@override@JsonKey() final  StateStatus status;
 final  List<PopularPlace> _places;
@override@JsonKey() List<PopularPlace> get places {
  if (_places is EqualUnmodifiableListView) return _places;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_places);
}


/// Create a copy of PopularPlacesState
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$PopularPlacesStateCopyWith<_PopularPlacesState> get copyWith => __$PopularPlacesStateCopyWithImpl<_PopularPlacesState>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _PopularPlacesState&&(identical(other.status, status) || other.status == status)&&const DeepCollectionEquality().equals(other.places, _places));
}


@override
int get hashCode {
    return Object.hash(runtimeType,status,const DeepCollectionEquality().hash(_places));
}

@override
String toString() {
    return 'PopularPlacesState(status: $status, places: $places)';
}


}

/// @nodoc
abstract mixin class _$PopularPlacesStateCopyWith<$Res> implements $PopularPlacesStateCopyWith<$Res> {
  factory _$PopularPlacesStateCopyWith(_PopularPlacesState value, $Res Function(_PopularPlacesState) _then) = __$PopularPlacesStateCopyWithImpl;
@override @useResult
$Res call({
 StateStatus status, List<PopularPlace> places
});


@override $StateStatusCopyWith<$Res> get status;

}
/// @nodoc
class __$PopularPlacesStateCopyWithImpl<$Res>
    implements _$PopularPlacesStateCopyWith<$Res> {
  __$PopularPlacesStateCopyWithImpl(this._self, this._then);

  final _PopularPlacesState _self;
  final $Res Function(_PopularPlacesState) _then;

/// Create a copy of PopularPlacesState
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? status = null,Object? places = null,}) {
  return _then(_PopularPlacesState(
status: null == status ? _self.status : status // ignore: cast_nullable_to_non_nullable
as StateStatus,places: null == places ? _self._places : places // ignore: cast_nullable_to_non_nullable
as List<PopularPlace>,
  ));
}

/// Create a copy of PopularPlacesState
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
