// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'near_you_bloc.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format off
T _$identity<T>(T value) => value;
/// @nodoc
mixin _$NearYouEvent {





@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is NearYouEvent);
}


@override
int get hashCode => runtimeType.hashCode;

@override
String toString() {
    return 'NearYouEvent()';
}


}

/// @nodoc
class $NearYouEventCopyWith<$Res>  {
$NearYouEventCopyWith(NearYouEvent _, $Res Function(NearYouEvent) __);
}



/// @nodoc


class _Started implements NearYouEvent {
  const _Started();
  






@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _Started);
}


@override
int get hashCode => runtimeType.hashCode;

@override
String toString() {
    return 'NearYouEvent.started()';
}


}




/// @nodoc


class _Tapped implements NearYouEvent {
  const _Tapped();
  






@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _Tapped);
}


@override
int get hashCode => runtimeType.hashCode;

@override
String toString() {
    return 'NearYouEvent.tapped()';
}


}




/// @nodoc


class _Resumed implements NearYouEvent {
  const _Resumed();
  






@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _Resumed);
}


@override
int get hashCode => runtimeType.hashCode;

@override
String toString() {
    return 'NearYouEvent.resumed()';
}


}




/// @nodoc


class _ExplanationAccepted implements NearYouEvent {
  const _ExplanationAccepted();
  






@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _ExplanationAccepted);
}


@override
int get hashCode => runtimeType.hashCode;

@override
String toString() {
    return 'NearYouEvent.explanationAccepted()';
}


}




/// @nodoc


class _ExplanationDismissed implements NearYouEvent {
  const _ExplanationDismissed();
  






@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _ExplanationDismissed);
}


@override
int get hashCode => runtimeType.hashCode;

@override
String toString() {
    return 'NearYouEvent.explanationDismissed()';
}


}




/// @nodoc


class _DistrictPicked implements NearYouEvent {
  const _DistrictPicked(this.district);
  

 final  NearYouDistrict district;

/// Create a copy of NearYouEvent
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$DistrictPickedCopyWith<_DistrictPicked> get copyWith => __$DistrictPickedCopyWithImpl<_DistrictPicked>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _DistrictPicked&&(identical(other.district, district) || other.district == district));
}


@override
int get hashCode {
    return Object.hash(runtimeType,district);
}

@override
String toString() {
    return 'NearYouEvent.districtPicked(district: $district)';
}


}

/// @nodoc
abstract mixin class _$DistrictPickedCopyWith<$Res> implements $NearYouEventCopyWith<$Res> {
  factory _$DistrictPickedCopyWith(_DistrictPicked value, $Res Function(_DistrictPicked) _then) = __$DistrictPickedCopyWithImpl;
@useResult
$Res call({
 NearYouDistrict district
});




}
/// @nodoc
class __$DistrictPickedCopyWithImpl<$Res>
    implements _$DistrictPickedCopyWith<$Res> {
  __$DistrictPickedCopyWithImpl(this._self, this._then);

  final _DistrictPicked _self;
  final $Res Function(_DistrictPicked) _then;

/// Create a copy of NearYouEvent
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') $Res call({Object? district = null,}) {
  return _then(_DistrictPicked(
null == district ? _self.district : district // ignore: cast_nullable_to_non_nullable
as NearYouDistrict,
  ));
}


}

/// @nodoc


class _DistrictChangeRequested implements NearYouEvent {
  const _DistrictChangeRequested();
  






@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _DistrictChangeRequested);
}


@override
int get hashCode => runtimeType.hashCode;

@override
String toString() {
    return 'NearYouEvent.districtChangeRequested()';
}


}




/// @nodoc


class _PickerDismissed implements NearYouEvent {
  const _PickerDismissed();
  






@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _PickerDismissed);
}


@override
int get hashCode => runtimeType.hashCode;

@override
String toString() {
    return 'NearYouEvent.pickerDismissed()';
}


}




/// @nodoc


class _LanguageChanged implements NearYouEvent {
  const _LanguageChanged({required this.cityId, required this.languageCode});
  

 final  String cityId;
 final  String languageCode;

/// Create a copy of NearYouEvent
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$LanguageChangedCopyWith<_LanguageChanged> get copyWith => __$LanguageChangedCopyWithImpl<_LanguageChanged>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _LanguageChanged&&(identical(other.cityId, cityId) || other.cityId == cityId)&&(identical(other.languageCode, languageCode) || other.languageCode == languageCode));
}


@override
int get hashCode {
    return Object.hash(runtimeType,cityId,languageCode);
}

@override
String toString() {
    return 'NearYouEvent.languageChanged(cityId: $cityId, languageCode: $languageCode)';
}


}

/// @nodoc
abstract mixin class _$LanguageChangedCopyWith<$Res> implements $NearYouEventCopyWith<$Res> {
  factory _$LanguageChangedCopyWith(_LanguageChanged value, $Res Function(_LanguageChanged) _then) = __$LanguageChangedCopyWithImpl;
@useResult
$Res call({
 String cityId, String languageCode
});




}
/// @nodoc
class __$LanguageChangedCopyWithImpl<$Res>
    implements _$LanguageChangedCopyWith<$Res> {
  __$LanguageChangedCopyWithImpl(this._self, this._then);

  final _LanguageChanged _self;
  final $Res Function(_LanguageChanged) _then;

/// Create a copy of NearYouEvent
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') $Res call({Object? cityId = null,Object? languageCode = null,}) {
  return _then(_LanguageChanged(
cityId: null == cityId ? _self.cityId : cityId // ignore: cast_nullable_to_non_nullable
as String,languageCode: null == languageCode ? _self.languageCode : languageCode // ignore: cast_nullable_to_non_nullable
as String,
  ));
}


}

/// @nodoc


class _SettingsRequested implements NearYouEvent {
  const _SettingsRequested();
  






@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _SettingsRequested);
}


@override
int get hashCode => runtimeType.hashCode;

@override
String toString() {
    return 'NearYouEvent.settingsRequested()';
}


}




/// @nodoc
mixin _$NearYouState {

/// The approximate position, in memory only.
 ApproximateLocation? get location;/// The district chosen by the person, kept on the device.
 NearYouDistrict? get district; NearYouPrompt get prompt;/// Denied permanently: the banner "Open settings" shows.
 bool get settingsNeeded;/// The permission or the position is being asked for.
 bool get working;
/// Create a copy of NearYouState
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$NearYouStateCopyWith<NearYouState> get copyWith => _$NearYouStateCopyWithImpl<NearYouState>(this as NearYouState, _$identity);



@override
bool operator ==(Object other) {
  final _this = this as NearYouState;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is NearYouState&&(identical(other.location, _this.location) || other.location == _this.location)&&(identical(other.district, _this.district) || other.district == _this.district)&&(identical(other.prompt, _this.prompt) || other.prompt == _this.prompt)&&(identical(other.settingsNeeded, _this.settingsNeeded) || other.settingsNeeded == _this.settingsNeeded)&&(identical(other.working, _this.working) || other.working == _this.working));
}


@override
int get hashCode {
  final _this = this as NearYouState;
  return Object.hash(runtimeType,_this.location,_this.district,_this.prompt,_this.settingsNeeded,_this.working);
}

@override
String toString() {
  final _this = this as NearYouState;
  return 'NearYouState(location: ${_this.location}, district: ${_this.district}, prompt: ${_this.prompt}, settingsNeeded: ${_this.settingsNeeded}, working: ${_this.working})';
}


}

/// @nodoc
abstract mixin class $NearYouStateCopyWith<$Res>  {
  factory $NearYouStateCopyWith(NearYouState value, $Res Function(NearYouState) _then) = _$NearYouStateCopyWithImpl;
@useResult
$Res call({
 ApproximateLocation? location, NearYouDistrict? district, NearYouPrompt prompt, bool settingsNeeded, bool working
});




}
/// @nodoc
class _$NearYouStateCopyWithImpl<$Res>
    implements $NearYouStateCopyWith<$Res> {
  _$NearYouStateCopyWithImpl(this._self, this._then);

  final NearYouState _self;
  final $Res Function(NearYouState) _then;

/// Create a copy of NearYouState
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? location = freezed,Object? district = freezed,Object? prompt = null,Object? settingsNeeded = null,Object? working = null,}) {
  return _then(NearYouState(
location: freezed == location ? _self.location : location // ignore: cast_nullable_to_non_nullable
as ApproximateLocation?,district: freezed == district ? _self.district : district // ignore: cast_nullable_to_non_nullable
as NearYouDistrict?,prompt: null == prompt ? _self.prompt : prompt // ignore: cast_nullable_to_non_nullable
as NearYouPrompt,settingsNeeded: null == settingsNeeded ? _self.settingsNeeded : settingsNeeded // ignore: cast_nullable_to_non_nullable
as bool,working: null == working ? _self.working : working // ignore: cast_nullable_to_non_nullable
as bool,
  ));
}

}



/// @nodoc


class _NearYouState extends NearYouState {
  const _NearYouState({this.location, this.district, this.prompt = NearYouPrompt.none, this.settingsNeeded = false, this.working = false}): super._();
  

/// The approximate position, in memory only.
@override final  ApproximateLocation? location;
/// The district chosen by the person, kept on the device.
@override final  NearYouDistrict? district;
@override@JsonKey() final  NearYouPrompt prompt;
/// Denied permanently: the banner "Open settings" shows.
@override@JsonKey() final  bool settingsNeeded;
/// The permission or the position is being asked for.
@override@JsonKey() final  bool working;

/// Create a copy of NearYouState
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$NearYouStateCopyWith<_NearYouState> get copyWith => __$NearYouStateCopyWithImpl<_NearYouState>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _NearYouState&&(identical(other.location, location) || other.location == location)&&(identical(other.district, district) || other.district == district)&&(identical(other.prompt, prompt) || other.prompt == prompt)&&(identical(other.settingsNeeded, settingsNeeded) || other.settingsNeeded == settingsNeeded)&&(identical(other.working, working) || other.working == working));
}


@override
int get hashCode {
    return Object.hash(runtimeType,location,district,prompt,settingsNeeded,working);
}

@override
String toString() {
    return 'NearYouState(location: $location, district: $district, prompt: $prompt, settingsNeeded: $settingsNeeded, working: $working)';
}


}

/// @nodoc
abstract mixin class _$NearYouStateCopyWith<$Res> implements $NearYouStateCopyWith<$Res> {
  factory _$NearYouStateCopyWith(_NearYouState value, $Res Function(_NearYouState) _then) = __$NearYouStateCopyWithImpl;
@override @useResult
$Res call({
 ApproximateLocation? location, NearYouDistrict? district, NearYouPrompt prompt, bool settingsNeeded, bool working
});




}
/// @nodoc
class __$NearYouStateCopyWithImpl<$Res>
    implements _$NearYouStateCopyWith<$Res> {
  __$NearYouStateCopyWithImpl(this._self, this._then);

  final _NearYouState _self;
  final $Res Function(_NearYouState) _then;

/// Create a copy of NearYouState
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? location = freezed,Object? district = freezed,Object? prompt = null,Object? settingsNeeded = null,Object? working = null,}) {
  return _then(_NearYouState(
location: freezed == location ? _self.location : location // ignore: cast_nullable_to_non_nullable
as ApproximateLocation?,district: freezed == district ? _self.district : district // ignore: cast_nullable_to_non_nullable
as NearYouDistrict?,prompt: null == prompt ? _self.prompt : prompt // ignore: cast_nullable_to_non_nullable
as NearYouPrompt,settingsNeeded: null == settingsNeeded ? _self.settingsNeeded : settingsNeeded // ignore: cast_nullable_to_non_nullable
as bool,working: null == working ? _self.working : working // ignore: cast_nullable_to_non_nullable
as bool,
  ));
}


}

// dart format on
