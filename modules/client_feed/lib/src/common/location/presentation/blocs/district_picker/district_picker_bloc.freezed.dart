// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'district_picker_bloc.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format off
T _$identity<T>(T value) => value;
/// @nodoc
mixin _$DistrictPickerEvent {

 String get cityId; String get languageCode;
/// Create a copy of DistrictPickerEvent
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$DistrictPickerEventCopyWith<DistrictPickerEvent> get copyWith => _$DistrictPickerEventCopyWithImpl<DistrictPickerEvent>(this as DistrictPickerEvent, _$identity);



@override
bool operator ==(Object other) {
  final _this = this as DistrictPickerEvent;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is DistrictPickerEvent&&(identical(other.cityId, _this.cityId) || other.cityId == _this.cityId)&&(identical(other.languageCode, _this.languageCode) || other.languageCode == _this.languageCode));
}


@override
int get hashCode {
  final _this = this as DistrictPickerEvent;
  return Object.hash(runtimeType,_this.cityId,_this.languageCode);
}

@override
String toString() {
  final _this = this as DistrictPickerEvent;
  return 'DistrictPickerEvent(cityId: ${_this.cityId}, languageCode: ${_this.languageCode})';
}


}

/// @nodoc
abstract mixin class $DistrictPickerEventCopyWith<$Res>  {
  factory $DistrictPickerEventCopyWith(DistrictPickerEvent value, $Res Function(DistrictPickerEvent) _then) = _$DistrictPickerEventCopyWithImpl;
@useResult
$Res call({
 String cityId, String languageCode
});




}
/// @nodoc
class _$DistrictPickerEventCopyWithImpl<$Res>
    implements $DistrictPickerEventCopyWith<$Res> {
  _$DistrictPickerEventCopyWithImpl(this._self, this._then);

  final DistrictPickerEvent _self;
  final $Res Function(DistrictPickerEvent) _then;

/// Create a copy of DistrictPickerEvent
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? cityId = null,Object? languageCode = null,}) {
  return _then(DistrictPickerEvent.started(
cityId: null == cityId ? _self.cityId : cityId // ignore: cast_nullable_to_non_nullable
as String,languageCode: null == languageCode ? _self.languageCode : languageCode // ignore: cast_nullable_to_non_nullable
as String,
  ));
}

}



/// @nodoc


class _Started implements DistrictPickerEvent {
  const _Started({required this.cityId, required this.languageCode});
  

@override final  String cityId;
@override final  String languageCode;

/// Create a copy of DistrictPickerEvent
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$StartedCopyWith<_Started> get copyWith => __$StartedCopyWithImpl<_Started>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _Started&&(identical(other.cityId, cityId) || other.cityId == cityId)&&(identical(other.languageCode, languageCode) || other.languageCode == languageCode));
}


@override
int get hashCode {
    return Object.hash(runtimeType,cityId,languageCode);
}

@override
String toString() {
    return 'DistrictPickerEvent.started(cityId: $cityId, languageCode: $languageCode)';
}


}

/// @nodoc
abstract mixin class _$StartedCopyWith<$Res> implements $DistrictPickerEventCopyWith<$Res> {
  factory _$StartedCopyWith(_Started value, $Res Function(_Started) _then) = __$StartedCopyWithImpl;
@override @useResult
$Res call({
 String cityId, String languageCode
});




}
/// @nodoc
class __$StartedCopyWithImpl<$Res>
    implements _$StartedCopyWith<$Res> {
  __$StartedCopyWithImpl(this._self, this._then);

  final _Started _self;
  final $Res Function(_Started) _then;

/// Create a copy of DistrictPickerEvent
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? cityId = null,Object? languageCode = null,}) {
  return _then(_Started(
cityId: null == cityId ? _self.cityId : cityId // ignore: cast_nullable_to_non_nullable
as String,languageCode: null == languageCode ? _self.languageCode : languageCode // ignore: cast_nullable_to_non_nullable
as String,
  ));
}


}

/// @nodoc
mixin _$DistrictPickerState {

 StateStatus get status;/// A retry after an error runs: the error stays on screen and its Retry
/// button shows the loading state.
 bool get isRetrying; List<NearYouDistrict> get districts;
/// Create a copy of DistrictPickerState
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$DistrictPickerStateCopyWith<DistrictPickerState> get copyWith => _$DistrictPickerStateCopyWithImpl<DistrictPickerState>(this as DistrictPickerState, _$identity);



@override
bool operator ==(Object other) {
  final _this = this as DistrictPickerState;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is DistrictPickerState&&(identical(other.status, _this.status) || other.status == _this.status)&&(identical(other.isRetrying, _this.isRetrying) || other.isRetrying == _this.isRetrying)&&const DeepCollectionEquality().equals(other.districts, _this.districts));
}


@override
int get hashCode {
  final _this = this as DistrictPickerState;
  return Object.hash(runtimeType,_this.status,_this.isRetrying,const DeepCollectionEquality().hash(_this.districts));
}

@override
String toString() {
  final _this = this as DistrictPickerState;
  return 'DistrictPickerState(status: ${_this.status}, isRetrying: ${_this.isRetrying}, districts: ${_this.districts})';
}


}

/// @nodoc
abstract mixin class $DistrictPickerStateCopyWith<$Res>  {
  factory $DistrictPickerStateCopyWith(DistrictPickerState value, $Res Function(DistrictPickerState) _then) = _$DistrictPickerStateCopyWithImpl;
@useResult
$Res call({
 StateStatus status, bool isRetrying, List<NearYouDistrict> districts
});


$StateStatusCopyWith<$Res> get status;

}
/// @nodoc
class _$DistrictPickerStateCopyWithImpl<$Res>
    implements $DistrictPickerStateCopyWith<$Res> {
  _$DistrictPickerStateCopyWithImpl(this._self, this._then);

  final DistrictPickerState _self;
  final $Res Function(DistrictPickerState) _then;

/// Create a copy of DistrictPickerState
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? status = null,Object? isRetrying = null,Object? districts = null,}) {
  return _then(DistrictPickerState(
status: null == status ? _self.status : status // ignore: cast_nullable_to_non_nullable
as StateStatus,isRetrying: null == isRetrying ? _self.isRetrying : isRetrying // ignore: cast_nullable_to_non_nullable
as bool,districts: null == districts ? _self.districts : districts // ignore: cast_nullable_to_non_nullable
as List<NearYouDistrict>,
  ));
}
/// Create a copy of DistrictPickerState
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


class _DistrictPickerState implements DistrictPickerState {
  const _DistrictPickerState({this.status = const StateStatus.initial(), this.isRetrying = false,  List<NearYouDistrict> districts = const <NearYouDistrict>[]}): _districts = districts;
  

@override@JsonKey() final  StateStatus status;
/// A retry after an error runs: the error stays on screen and its Retry
/// button shows the loading state.
@override@JsonKey() final  bool isRetrying;
 final  List<NearYouDistrict> _districts;
@override@JsonKey() List<NearYouDistrict> get districts {
  if (_districts is EqualUnmodifiableListView) return _districts;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_districts);
}


/// Create a copy of DistrictPickerState
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$DistrictPickerStateCopyWith<_DistrictPickerState> get copyWith => __$DistrictPickerStateCopyWithImpl<_DistrictPickerState>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _DistrictPickerState&&(identical(other.status, status) || other.status == status)&&(identical(other.isRetrying, isRetrying) || other.isRetrying == isRetrying)&&const DeepCollectionEquality().equals(other.districts, _districts));
}


@override
int get hashCode {
    return Object.hash(runtimeType,status,isRetrying,const DeepCollectionEquality().hash(_districts));
}

@override
String toString() {
    return 'DistrictPickerState(status: $status, isRetrying: $isRetrying, districts: $districts)';
}


}

/// @nodoc
abstract mixin class _$DistrictPickerStateCopyWith<$Res> implements $DistrictPickerStateCopyWith<$Res> {
  factory _$DistrictPickerStateCopyWith(_DistrictPickerState value, $Res Function(_DistrictPickerState) _then) = __$DistrictPickerStateCopyWithImpl;
@override @useResult
$Res call({
 StateStatus status, bool isRetrying, List<NearYouDistrict> districts
});


@override $StateStatusCopyWith<$Res> get status;

}
/// @nodoc
class __$DistrictPickerStateCopyWithImpl<$Res>
    implements _$DistrictPickerStateCopyWith<$Res> {
  __$DistrictPickerStateCopyWithImpl(this._self, this._then);

  final _DistrictPickerState _self;
  final $Res Function(_DistrictPickerState) _then;

/// Create a copy of DistrictPickerState
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? status = null,Object? isRetrying = null,Object? districts = null,}) {
  return _then(_DistrictPickerState(
status: null == status ? _self.status : status // ignore: cast_nullable_to_non_nullable
as StateStatus,isRetrying: null == isRetrying ? _self.isRetrying : isRetrying // ignore: cast_nullable_to_non_nullable
as bool,districts: null == districts ? _self._districts : districts // ignore: cast_nullable_to_non_nullable
as List<NearYouDistrict>,
  ));
}

/// Create a copy of DistrictPickerState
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
