// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'onboarding_bloc.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format off
T _$identity<T>(T value) => value;
/// @nodoc
mixin _$OnboardingEvent {





@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is OnboardingEvent);
}


@override
int get hashCode => runtimeType.hashCode;

@override
String toString() {
    return 'OnboardingEvent()';
}


}

/// @nodoc
class $OnboardingEventCopyWith<$Res>  {
$OnboardingEventCopyWith(OnboardingEvent _, $Res Function(OnboardingEvent) __);
}



/// @nodoc


class _Started implements OnboardingEvent {
  const _Started({required this.languageCode});
  

 final  String languageCode;

/// Create a copy of OnboardingEvent
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$StartedCopyWith<_Started> get copyWith => __$StartedCopyWithImpl<_Started>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _Started&&(identical(other.languageCode, languageCode) || other.languageCode == languageCode));
}


@override
int get hashCode {
    return Object.hash(runtimeType,languageCode);
}

@override
String toString() {
    return 'OnboardingEvent.started(languageCode: $languageCode)';
}


}

/// @nodoc
abstract mixin class _$StartedCopyWith<$Res> implements $OnboardingEventCopyWith<$Res> {
  factory _$StartedCopyWith(_Started value, $Res Function(_Started) _then) = __$StartedCopyWithImpl;
@useResult
$Res call({
 String languageCode
});




}
/// @nodoc
class __$StartedCopyWithImpl<$Res>
    implements _$StartedCopyWith<$Res> {
  __$StartedCopyWithImpl(this._self, this._then);

  final _Started _self;
  final $Res Function(_Started) _then;

/// Create a copy of OnboardingEvent
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') $Res call({Object? languageCode = null,}) {
  return _then(_Started(
languageCode: null == languageCode ? _self.languageCode : languageCode // ignore: cast_nullable_to_non_nullable
as String,
  ));
}


}

/// @nodoc


class _CityChanged implements OnboardingEvent {
  const _CityChanged(this.cityId);
  

 final  String cityId;

/// Create a copy of OnboardingEvent
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$CityChangedCopyWith<_CityChanged> get copyWith => __$CityChangedCopyWithImpl<_CityChanged>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _CityChanged&&(identical(other.cityId, cityId) || other.cityId == cityId));
}


@override
int get hashCode {
    return Object.hash(runtimeType,cityId);
}

@override
String toString() {
    return 'OnboardingEvent.cityChanged(cityId: $cityId)';
}


}

/// @nodoc
abstract mixin class _$CityChangedCopyWith<$Res> implements $OnboardingEventCopyWith<$Res> {
  factory _$CityChangedCopyWith(_CityChanged value, $Res Function(_CityChanged) _then) = __$CityChangedCopyWithImpl;
@useResult
$Res call({
 String cityId
});




}
/// @nodoc
class __$CityChangedCopyWithImpl<$Res>
    implements _$CityChangedCopyWith<$Res> {
  __$CityChangedCopyWithImpl(this._self, this._then);

  final _CityChanged _self;
  final $Res Function(_CityChanged) _then;

/// Create a copy of OnboardingEvent
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') $Res call({Object? cityId = null,}) {
  return _then(_CityChanged(
null == cityId ? _self.cityId : cityId // ignore: cast_nullable_to_non_nullable
as String,
  ));
}


}

/// @nodoc


class _InterestToggled implements OnboardingEvent {
  const _InterestToggled({required this.id, required this.selected});
  

 final  String id;
 final  bool selected;

/// Create a copy of OnboardingEvent
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$InterestToggledCopyWith<_InterestToggled> get copyWith => __$InterestToggledCopyWithImpl<_InterestToggled>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _InterestToggled&&(identical(other.id, id) || other.id == id)&&(identical(other.selected, selected) || other.selected == selected));
}


@override
int get hashCode {
    return Object.hash(runtimeType,id,selected);
}

@override
String toString() {
    return 'OnboardingEvent.interestToggled(id: $id, selected: $selected)';
}


}

/// @nodoc
abstract mixin class _$InterestToggledCopyWith<$Res> implements $OnboardingEventCopyWith<$Res> {
  factory _$InterestToggledCopyWith(_InterestToggled value, $Res Function(_InterestToggled) _then) = __$InterestToggledCopyWithImpl;
@useResult
$Res call({
 String id, bool selected
});




}
/// @nodoc
class __$InterestToggledCopyWithImpl<$Res>
    implements _$InterestToggledCopyWith<$Res> {
  __$InterestToggledCopyWithImpl(this._self, this._then);

  final _InterestToggled _self;
  final $Res Function(_InterestToggled) _then;

/// Create a copy of OnboardingEvent
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') $Res call({Object? id = null,Object? selected = null,}) {
  return _then(_InterestToggled(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String,selected: null == selected ? _self.selected : selected // ignore: cast_nullable_to_non_nullable
as bool,
  ));
}


}

/// @nodoc


class _Continued implements OnboardingEvent {
  const _Continued();
  






@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _Continued);
}


@override
int get hashCode => runtimeType.hashCode;

@override
String toString() {
    return 'OnboardingEvent.continued()';
}


}




/// @nodoc


class _Skipped implements OnboardingEvent {
  const _Skipped();
  






@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _Skipped);
}


@override
int get hashCode => runtimeType.hashCode;

@override
String toString() {
    return 'OnboardingEvent.skipped()';
}


}




/// @nodoc
mixin _$OnboardingState {

 StateStatus get status;/// A retry after an error runs: the error stays on screen and its Retry
/// button shows the loading state.
 bool get isRetrying;/// The cities and interests; null until loaded.
 OnboardingData? get data;/// The city on screen.
 String? get cityId;/// The interests on screen.
 List<String> get interestIds;/// Saving the choices.
 StateStatus get finishStatus;
/// Create a copy of OnboardingState
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$OnboardingStateCopyWith<OnboardingState> get copyWith => _$OnboardingStateCopyWithImpl<OnboardingState>(this as OnboardingState, _$identity);



@override
bool operator ==(Object other) {
  final _this = this as OnboardingState;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is OnboardingState&&(identical(other.status, _this.status) || other.status == _this.status)&&(identical(other.isRetrying, _this.isRetrying) || other.isRetrying == _this.isRetrying)&&(identical(other.data, _this.data) || other.data == _this.data)&&(identical(other.cityId, _this.cityId) || other.cityId == _this.cityId)&&const DeepCollectionEquality().equals(other.interestIds, _this.interestIds)&&(identical(other.finishStatus, _this.finishStatus) || other.finishStatus == _this.finishStatus));
}


@override
int get hashCode {
  final _this = this as OnboardingState;
  return Object.hash(runtimeType,_this.status,_this.isRetrying,_this.data,_this.cityId,const DeepCollectionEquality().hash(_this.interestIds),_this.finishStatus);
}

@override
String toString() {
  final _this = this as OnboardingState;
  return 'OnboardingState(status: ${_this.status}, isRetrying: ${_this.isRetrying}, data: ${_this.data}, cityId: ${_this.cityId}, interestIds: ${_this.interestIds}, finishStatus: ${_this.finishStatus})';
}


}

/// @nodoc
abstract mixin class $OnboardingStateCopyWith<$Res>  {
  factory $OnboardingStateCopyWith(OnboardingState value, $Res Function(OnboardingState) _then) = _$OnboardingStateCopyWithImpl;
@useResult
$Res call({
 StateStatus status, bool isRetrying, OnboardingData? data, String? cityId, List<String> interestIds, StateStatus finishStatus
});


$StateStatusCopyWith<$Res> get status;$StateStatusCopyWith<$Res> get finishStatus;

}
/// @nodoc
class _$OnboardingStateCopyWithImpl<$Res>
    implements $OnboardingStateCopyWith<$Res> {
  _$OnboardingStateCopyWithImpl(this._self, this._then);

  final OnboardingState _self;
  final $Res Function(OnboardingState) _then;

/// Create a copy of OnboardingState
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? status = null,Object? isRetrying = null,Object? data = freezed,Object? cityId = freezed,Object? interestIds = null,Object? finishStatus = null,}) {
  return _then(OnboardingState(
status: null == status ? _self.status : status // ignore: cast_nullable_to_non_nullable
as StateStatus,isRetrying: null == isRetrying ? _self.isRetrying : isRetrying // ignore: cast_nullable_to_non_nullable
as bool,data: freezed == data ? _self.data : data // ignore: cast_nullable_to_non_nullable
as OnboardingData?,cityId: freezed == cityId ? _self.cityId : cityId // ignore: cast_nullable_to_non_nullable
as String?,interestIds: null == interestIds ? _self.interestIds : interestIds // ignore: cast_nullable_to_non_nullable
as List<String>,finishStatus: null == finishStatus ? _self.finishStatus : finishStatus // ignore: cast_nullable_to_non_nullable
as StateStatus,
  ));
}
/// Create a copy of OnboardingState
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$StateStatusCopyWith<$Res> get status {
  
  return $StateStatusCopyWith<$Res>(_self.status, (value) {
    return _then(_self.copyWith(status: value));
  });
}/// Create a copy of OnboardingState
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$StateStatusCopyWith<$Res> get finishStatus {
  
  return $StateStatusCopyWith<$Res>(_self.finishStatus, (value) {
    return _then(_self.copyWith(finishStatus: value));
  });
}
}



/// @nodoc


class _OnboardingState implements OnboardingState {
  const _OnboardingState({this.status = const StateStatus.initial(), this.isRetrying = false, this.data, this.cityId,  List<String> interestIds = const <String>[], this.finishStatus = const StateStatus.initial()}): _interestIds = interestIds;
  

@override@JsonKey() final  StateStatus status;
/// A retry after an error runs: the error stays on screen and its Retry
/// button shows the loading state.
@override@JsonKey() final  bool isRetrying;
/// The cities and interests; null until loaded.
@override final  OnboardingData? data;
/// The city on screen.
@override final  String? cityId;
/// The interests on screen.
 final  List<String> _interestIds;
/// The interests on screen.
@override@JsonKey() List<String> get interestIds {
  if (_interestIds is EqualUnmodifiableListView) return _interestIds;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_interestIds);
}

/// Saving the choices.
@override@JsonKey() final  StateStatus finishStatus;

/// Create a copy of OnboardingState
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$OnboardingStateCopyWith<_OnboardingState> get copyWith => __$OnboardingStateCopyWithImpl<_OnboardingState>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _OnboardingState&&(identical(other.status, status) || other.status == status)&&(identical(other.isRetrying, isRetrying) || other.isRetrying == isRetrying)&&(identical(other.data, data) || other.data == data)&&(identical(other.cityId, cityId) || other.cityId == cityId)&&const DeepCollectionEquality().equals(other.interestIds, _interestIds)&&(identical(other.finishStatus, finishStatus) || other.finishStatus == finishStatus));
}


@override
int get hashCode {
    return Object.hash(runtimeType,status,isRetrying,data,cityId,const DeepCollectionEquality().hash(_interestIds),finishStatus);
}

@override
String toString() {
    return 'OnboardingState(status: $status, isRetrying: $isRetrying, data: $data, cityId: $cityId, interestIds: $interestIds, finishStatus: $finishStatus)';
}


}

/// @nodoc
abstract mixin class _$OnboardingStateCopyWith<$Res> implements $OnboardingStateCopyWith<$Res> {
  factory _$OnboardingStateCopyWith(_OnboardingState value, $Res Function(_OnboardingState) _then) = __$OnboardingStateCopyWithImpl;
@override @useResult
$Res call({
 StateStatus status, bool isRetrying, OnboardingData? data, String? cityId, List<String> interestIds, StateStatus finishStatus
});


@override $StateStatusCopyWith<$Res> get status;@override $StateStatusCopyWith<$Res> get finishStatus;

}
/// @nodoc
class __$OnboardingStateCopyWithImpl<$Res>
    implements _$OnboardingStateCopyWith<$Res> {
  __$OnboardingStateCopyWithImpl(this._self, this._then);

  final _OnboardingState _self;
  final $Res Function(_OnboardingState) _then;

/// Create a copy of OnboardingState
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? status = null,Object? isRetrying = null,Object? data = freezed,Object? cityId = freezed,Object? interestIds = null,Object? finishStatus = null,}) {
  return _then(_OnboardingState(
status: null == status ? _self.status : status // ignore: cast_nullable_to_non_nullable
as StateStatus,isRetrying: null == isRetrying ? _self.isRetrying : isRetrying // ignore: cast_nullable_to_non_nullable
as bool,data: freezed == data ? _self.data : data // ignore: cast_nullable_to_non_nullable
as OnboardingData?,cityId: freezed == cityId ? _self.cityId : cityId // ignore: cast_nullable_to_non_nullable
as String?,interestIds: null == interestIds ? _self._interestIds : interestIds // ignore: cast_nullable_to_non_nullable
as List<String>,finishStatus: null == finishStatus ? _self.finishStatus : finishStatus // ignore: cast_nullable_to_non_nullable
as StateStatus,
  ));
}

/// Create a copy of OnboardingState
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$StateStatusCopyWith<$Res> get status {
  
  return $StateStatusCopyWith<$Res>(_self.status, (value) {
    return _then(_self.copyWith(status: value));
  });
}/// Create a copy of OnboardingState
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$StateStatusCopyWith<$Res> get finishStatus {
  
  return $StateStatusCopyWith<$Res>(_self.finishStatus, (value) {
    return _then(_self.copyWith(finishStatus: value));
  });
}
}

// dart format on
