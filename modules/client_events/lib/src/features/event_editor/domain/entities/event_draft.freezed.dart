// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'event_draft.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format off
T _$identity<T>(T value) => value;
/// @nodoc
mixin _$DraftRestriction {

 int? get ageMin; int? get ageMax; DraftGender? get gender; DraftJustification? get justification;
/// Create a copy of DraftRestriction
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$DraftRestrictionCopyWith<DraftRestriction> get copyWith => _$DraftRestrictionCopyWithImpl<DraftRestriction>(this as DraftRestriction, _$identity);



@override
bool operator ==(Object other) {
  final _this = this as DraftRestriction;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is DraftRestriction&&(identical(other.ageMin, _this.ageMin) || other.ageMin == _this.ageMin)&&(identical(other.ageMax, _this.ageMax) || other.ageMax == _this.ageMax)&&(identical(other.gender, _this.gender) || other.gender == _this.gender)&&(identical(other.justification, _this.justification) || other.justification == _this.justification));
}


@override
int get hashCode {
  final _this = this as DraftRestriction;
  return Object.hash(runtimeType,_this.ageMin,_this.ageMax,_this.gender,_this.justification);
}

@override
String toString() {
  final _this = this as DraftRestriction;
  return 'DraftRestriction(ageMin: ${_this.ageMin}, ageMax: ${_this.ageMax}, gender: ${_this.gender}, justification: ${_this.justification})';
}


}

/// @nodoc
abstract mixin class $DraftRestrictionCopyWith<$Res>  {
  factory $DraftRestrictionCopyWith(DraftRestriction value, $Res Function(DraftRestriction) _then) = _$DraftRestrictionCopyWithImpl;
@useResult
$Res call({
 int? ageMin, int? ageMax, DraftGender? gender, DraftJustification? justification
});




}
/// @nodoc
class _$DraftRestrictionCopyWithImpl<$Res>
    implements $DraftRestrictionCopyWith<$Res> {
  _$DraftRestrictionCopyWithImpl(this._self, this._then);

  final DraftRestriction _self;
  final $Res Function(DraftRestriction) _then;

/// Create a copy of DraftRestriction
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? ageMin = freezed,Object? ageMax = freezed,Object? gender = freezed,Object? justification = freezed,}) {
  return _then(DraftRestriction(
ageMin: freezed == ageMin ? _self.ageMin : ageMin // ignore: cast_nullable_to_non_nullable
as int?,ageMax: freezed == ageMax ? _self.ageMax : ageMax // ignore: cast_nullable_to_non_nullable
as int?,gender: freezed == gender ? _self.gender : gender // ignore: cast_nullable_to_non_nullable
as DraftGender?,justification: freezed == justification ? _self.justification : justification // ignore: cast_nullable_to_non_nullable
as DraftJustification?,
  ));
}

}



/// @nodoc


class _DraftRestriction extends DraftRestriction {
  const _DraftRestriction({this.ageMin, this.ageMax, this.gender, this.justification}): super._();
  

@override final  int? ageMin;
@override final  int? ageMax;
@override final  DraftGender? gender;
@override final  DraftJustification? justification;

/// Create a copy of DraftRestriction
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$DraftRestrictionCopyWith<_DraftRestriction> get copyWith => __$DraftRestrictionCopyWithImpl<_DraftRestriction>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _DraftRestriction&&(identical(other.ageMin, ageMin) || other.ageMin == ageMin)&&(identical(other.ageMax, ageMax) || other.ageMax == ageMax)&&(identical(other.gender, gender) || other.gender == gender)&&(identical(other.justification, justification) || other.justification == justification));
}


@override
int get hashCode {
    return Object.hash(runtimeType,ageMin,ageMax,gender,justification);
}

@override
String toString() {
    return 'DraftRestriction(ageMin: $ageMin, ageMax: $ageMax, gender: $gender, justification: $justification)';
}


}

/// @nodoc
abstract mixin class _$DraftRestrictionCopyWith<$Res> implements $DraftRestrictionCopyWith<$Res> {
  factory _$DraftRestrictionCopyWith(_DraftRestriction value, $Res Function(_DraftRestriction) _then) = __$DraftRestrictionCopyWithImpl;
@override @useResult
$Res call({
 int? ageMin, int? ageMax, DraftGender? gender, DraftJustification? justification
});




}
/// @nodoc
class __$DraftRestrictionCopyWithImpl<$Res>
    implements _$DraftRestrictionCopyWith<$Res> {
  __$DraftRestrictionCopyWithImpl(this._self, this._then);

  final _DraftRestriction _self;
  final $Res Function(_DraftRestriction) _then;

/// Create a copy of DraftRestriction
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? ageMin = freezed,Object? ageMax = freezed,Object? gender = freezed,Object? justification = freezed,}) {
  return _then(_DraftRestriction(
ageMin: freezed == ageMin ? _self.ageMin : ageMin // ignore: cast_nullable_to_non_nullable
as int?,ageMax: freezed == ageMax ? _self.ageMax : ageMax // ignore: cast_nullable_to_non_nullable
as int?,gender: freezed == gender ? _self.gender : gender // ignore: cast_nullable_to_non_nullable
as DraftGender?,justification: freezed == justification ? _self.justification : justification // ignore: cast_nullable_to_non_nullable
as DraftJustification?,
  ));
}


}

/// @nodoc
mixin _$DraftLocation {

 String get address; String? get placeId; String? get placeName; double? get latitude; double? get longitude;
/// Create a copy of DraftLocation
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$DraftLocationCopyWith<DraftLocation> get copyWith => _$DraftLocationCopyWithImpl<DraftLocation>(this as DraftLocation, _$identity);



@override
bool operator ==(Object other) {
  final _this = this as DraftLocation;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is DraftLocation&&(identical(other.address, _this.address) || other.address == _this.address)&&(identical(other.placeId, _this.placeId) || other.placeId == _this.placeId)&&(identical(other.placeName, _this.placeName) || other.placeName == _this.placeName)&&(identical(other.latitude, _this.latitude) || other.latitude == _this.latitude)&&(identical(other.longitude, _this.longitude) || other.longitude == _this.longitude));
}


@override
int get hashCode {
  final _this = this as DraftLocation;
  return Object.hash(runtimeType,_this.address,_this.placeId,_this.placeName,_this.latitude,_this.longitude);
}

@override
String toString() {
  final _this = this as DraftLocation;
  return 'DraftLocation(address: ${_this.address}, placeId: ${_this.placeId}, placeName: ${_this.placeName}, latitude: ${_this.latitude}, longitude: ${_this.longitude})';
}


}

/// @nodoc
abstract mixin class $DraftLocationCopyWith<$Res>  {
  factory $DraftLocationCopyWith(DraftLocation value, $Res Function(DraftLocation) _then) = _$DraftLocationCopyWithImpl;
@useResult
$Res call({
 String address, String? placeId, String? placeName, double? latitude, double? longitude
});




}
/// @nodoc
class _$DraftLocationCopyWithImpl<$Res>
    implements $DraftLocationCopyWith<$Res> {
  _$DraftLocationCopyWithImpl(this._self, this._then);

  final DraftLocation _self;
  final $Res Function(DraftLocation) _then;

/// Create a copy of DraftLocation
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? address = null,Object? placeId = freezed,Object? placeName = freezed,Object? latitude = freezed,Object? longitude = freezed,}) {
  return _then(DraftLocation(
address: null == address ? _self.address : address // ignore: cast_nullable_to_non_nullable
as String,placeId: freezed == placeId ? _self.placeId : placeId // ignore: cast_nullable_to_non_nullable
as String?,placeName: freezed == placeName ? _self.placeName : placeName // ignore: cast_nullable_to_non_nullable
as String?,latitude: freezed == latitude ? _self.latitude : latitude // ignore: cast_nullable_to_non_nullable
as double?,longitude: freezed == longitude ? _self.longitude : longitude // ignore: cast_nullable_to_non_nullable
as double?,
  ));
}

}



/// @nodoc


class _DraftLocation extends DraftLocation {
  const _DraftLocation({required this.address, this.placeId, this.placeName, this.latitude, this.longitude}): super._();
  

@override final  String address;
@override final  String? placeId;
@override final  String? placeName;
@override final  double? latitude;
@override final  double? longitude;

/// Create a copy of DraftLocation
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$DraftLocationCopyWith<_DraftLocation> get copyWith => __$DraftLocationCopyWithImpl<_DraftLocation>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _DraftLocation&&(identical(other.address, address) || other.address == address)&&(identical(other.placeId, placeId) || other.placeId == placeId)&&(identical(other.placeName, placeName) || other.placeName == placeName)&&(identical(other.latitude, latitude) || other.latitude == latitude)&&(identical(other.longitude, longitude) || other.longitude == longitude));
}


@override
int get hashCode {
    return Object.hash(runtimeType,address,placeId,placeName,latitude,longitude);
}

@override
String toString() {
    return 'DraftLocation(address: $address, placeId: $placeId, placeName: $placeName, latitude: $latitude, longitude: $longitude)';
}


}

/// @nodoc
abstract mixin class _$DraftLocationCopyWith<$Res> implements $DraftLocationCopyWith<$Res> {
  factory _$DraftLocationCopyWith(_DraftLocation value, $Res Function(_DraftLocation) _then) = __$DraftLocationCopyWithImpl;
@override @useResult
$Res call({
 String address, String? placeId, String? placeName, double? latitude, double? longitude
});




}
/// @nodoc
class __$DraftLocationCopyWithImpl<$Res>
    implements _$DraftLocationCopyWith<$Res> {
  __$DraftLocationCopyWithImpl(this._self, this._then);

  final _DraftLocation _self;
  final $Res Function(_DraftLocation) _then;

/// Create a copy of DraftLocation
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? address = null,Object? placeId = freezed,Object? placeName = freezed,Object? latitude = freezed,Object? longitude = freezed,}) {
  return _then(_DraftLocation(
address: null == address ? _self.address : address // ignore: cast_nullable_to_non_nullable
as String,placeId: freezed == placeId ? _self.placeId : placeId // ignore: cast_nullable_to_non_nullable
as String?,placeName: freezed == placeName ? _self.placeName : placeName // ignore: cast_nullable_to_non_nullable
as String?,latitude: freezed == latitude ? _self.latitude : latitude // ignore: cast_nullable_to_non_nullable
as double?,longitude: freezed == longitude ? _self.longitude : longitude // ignore: cast_nullable_to_non_nullable
as double?,
  ));
}


}

/// @nodoc
mixin _$DraftMeetingPoint {

 String get address; double? get latitude; double? get longitude; String get note;
/// Create a copy of DraftMeetingPoint
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$DraftMeetingPointCopyWith<DraftMeetingPoint> get copyWith => _$DraftMeetingPointCopyWithImpl<DraftMeetingPoint>(this as DraftMeetingPoint, _$identity);



@override
bool operator ==(Object other) {
  final _this = this as DraftMeetingPoint;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is DraftMeetingPoint&&(identical(other.address, _this.address) || other.address == _this.address)&&(identical(other.latitude, _this.latitude) || other.latitude == _this.latitude)&&(identical(other.longitude, _this.longitude) || other.longitude == _this.longitude)&&(identical(other.note, _this.note) || other.note == _this.note));
}


@override
int get hashCode {
  final _this = this as DraftMeetingPoint;
  return Object.hash(runtimeType,_this.address,_this.latitude,_this.longitude,_this.note);
}

@override
String toString() {
  final _this = this as DraftMeetingPoint;
  return 'DraftMeetingPoint(address: ${_this.address}, latitude: ${_this.latitude}, longitude: ${_this.longitude}, note: ${_this.note})';
}


}

/// @nodoc
abstract mixin class $DraftMeetingPointCopyWith<$Res>  {
  factory $DraftMeetingPointCopyWith(DraftMeetingPoint value, $Res Function(DraftMeetingPoint) _then) = _$DraftMeetingPointCopyWithImpl;
@useResult
$Res call({
 String address, double? latitude, double? longitude, String note
});




}
/// @nodoc
class _$DraftMeetingPointCopyWithImpl<$Res>
    implements $DraftMeetingPointCopyWith<$Res> {
  _$DraftMeetingPointCopyWithImpl(this._self, this._then);

  final DraftMeetingPoint _self;
  final $Res Function(DraftMeetingPoint) _then;

/// Create a copy of DraftMeetingPoint
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? address = null,Object? latitude = freezed,Object? longitude = freezed,Object? note = null,}) {
  return _then(DraftMeetingPoint(
address: null == address ? _self.address : address // ignore: cast_nullable_to_non_nullable
as String,latitude: freezed == latitude ? _self.latitude : latitude // ignore: cast_nullable_to_non_nullable
as double?,longitude: freezed == longitude ? _self.longitude : longitude // ignore: cast_nullable_to_non_nullable
as double?,note: null == note ? _self.note : note // ignore: cast_nullable_to_non_nullable
as String,
  ));
}

}



/// @nodoc


class _DraftMeetingPoint implements DraftMeetingPoint {
  const _DraftMeetingPoint({required this.address, this.latitude, this.longitude, this.note = ''});
  

@override final  String address;
@override final  double? latitude;
@override final  double? longitude;
@override@JsonKey() final  String note;

/// Create a copy of DraftMeetingPoint
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$DraftMeetingPointCopyWith<_DraftMeetingPoint> get copyWith => __$DraftMeetingPointCopyWithImpl<_DraftMeetingPoint>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _DraftMeetingPoint&&(identical(other.address, address) || other.address == address)&&(identical(other.latitude, latitude) || other.latitude == latitude)&&(identical(other.longitude, longitude) || other.longitude == longitude)&&(identical(other.note, note) || other.note == note));
}


@override
int get hashCode {
    return Object.hash(runtimeType,address,latitude,longitude,note);
}

@override
String toString() {
    return 'DraftMeetingPoint(address: $address, latitude: $latitude, longitude: $longitude, note: $note)';
}


}

/// @nodoc
abstract mixin class _$DraftMeetingPointCopyWith<$Res> implements $DraftMeetingPointCopyWith<$Res> {
  factory _$DraftMeetingPointCopyWith(_DraftMeetingPoint value, $Res Function(_DraftMeetingPoint) _then) = __$DraftMeetingPointCopyWithImpl;
@override @useResult
$Res call({
 String address, double? latitude, double? longitude, String note
});




}
/// @nodoc
class __$DraftMeetingPointCopyWithImpl<$Res>
    implements _$DraftMeetingPointCopyWith<$Res> {
  __$DraftMeetingPointCopyWithImpl(this._self, this._then);

  final _DraftMeetingPoint _self;
  final $Res Function(_DraftMeetingPoint) _then;

/// Create a copy of DraftMeetingPoint
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? address = null,Object? latitude = freezed,Object? longitude = freezed,Object? note = null,}) {
  return _then(_DraftMeetingPoint(
address: null == address ? _self.address : address // ignore: cast_nullable_to_non_nullable
as String,latitude: freezed == latitude ? _self.latitude : latitude // ignore: cast_nullable_to_non_nullable
as double?,longitude: freezed == longitude ? _self.longitude : longitude // ignore: cast_nullable_to_non_nullable
as double?,note: null == note ? _self.note : note // ignore: cast_nullable_to_non_nullable
as String,
  ));
}


}

/// @nodoc
mixin _$EventDraft {

/// Idempotency key of the publication, assigned with the first save.
 String? get clientDraftId; DraftVisibility? get visibility; String get title; String get description; String? get categoryId; DateTime? get startAt; DateTime? get endAt; DraftLocation? get location; DraftMeetingPoint? get meetingPoint; int? get capacity; DraftJoinPolicy get joinPolicy;/// True while the policy was switched to Approval by rule A5, so the
/// form explains why.
 bool get joinPolicyAdjusted; Set<DraftLanguage> get languages; DraftRestriction? get restriction; DraftSkillLevel? get skillLevel; String get equipment;/// Up to 5 photos; the first is the cover (BRQ-04 R7).
 List<DraftPhoto> get photos;/// One optional description for all [photos], sent as the alt text of
/// each of them; empty means none (founder decision 2026-12-05, replaces
/// the per-photo description of BRQ-04 A17).
 String get photosAltText;
/// Create a copy of EventDraft
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$EventDraftCopyWith<EventDraft> get copyWith => _$EventDraftCopyWithImpl<EventDraft>(this as EventDraft, _$identity);



@override
bool operator ==(Object other) {
  final _this = this as EventDraft;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is EventDraft&&(identical(other.clientDraftId, _this.clientDraftId) || other.clientDraftId == _this.clientDraftId)&&(identical(other.visibility, _this.visibility) || other.visibility == _this.visibility)&&(identical(other.title, _this.title) || other.title == _this.title)&&(identical(other.description, _this.description) || other.description == _this.description)&&(identical(other.categoryId, _this.categoryId) || other.categoryId == _this.categoryId)&&(identical(other.startAt, _this.startAt) || other.startAt == _this.startAt)&&(identical(other.endAt, _this.endAt) || other.endAt == _this.endAt)&&(identical(other.location, _this.location) || other.location == _this.location)&&(identical(other.meetingPoint, _this.meetingPoint) || other.meetingPoint == _this.meetingPoint)&&(identical(other.capacity, _this.capacity) || other.capacity == _this.capacity)&&(identical(other.joinPolicy, _this.joinPolicy) || other.joinPolicy == _this.joinPolicy)&&(identical(other.joinPolicyAdjusted, _this.joinPolicyAdjusted) || other.joinPolicyAdjusted == _this.joinPolicyAdjusted)&&const DeepCollectionEquality().equals(other.languages, _this.languages)&&(identical(other.restriction, _this.restriction) || other.restriction == _this.restriction)&&(identical(other.skillLevel, _this.skillLevel) || other.skillLevel == _this.skillLevel)&&(identical(other.equipment, _this.equipment) || other.equipment == _this.equipment)&&const DeepCollectionEquality().equals(other.photos, _this.photos)&&(identical(other.photosAltText, _this.photosAltText) || other.photosAltText == _this.photosAltText));
}


@override
int get hashCode {
  final _this = this as EventDraft;
  return Object.hash(runtimeType,_this.clientDraftId,_this.visibility,_this.title,_this.description,_this.categoryId,_this.startAt,_this.endAt,_this.location,_this.meetingPoint,_this.capacity,_this.joinPolicy,_this.joinPolicyAdjusted,const DeepCollectionEquality().hash(_this.languages),_this.restriction,_this.skillLevel,_this.equipment,const DeepCollectionEquality().hash(_this.photos),_this.photosAltText);
}

@override
String toString() {
  final _this = this as EventDraft;
  return 'EventDraft(clientDraftId: ${_this.clientDraftId}, visibility: ${_this.visibility}, title: ${_this.title}, description: ${_this.description}, categoryId: ${_this.categoryId}, startAt: ${_this.startAt}, endAt: ${_this.endAt}, location: ${_this.location}, meetingPoint: ${_this.meetingPoint}, capacity: ${_this.capacity}, joinPolicy: ${_this.joinPolicy}, joinPolicyAdjusted: ${_this.joinPolicyAdjusted}, languages: ${_this.languages}, restriction: ${_this.restriction}, skillLevel: ${_this.skillLevel}, equipment: ${_this.equipment}, photos: ${_this.photos}, photosAltText: ${_this.photosAltText})';
}


}

/// @nodoc
abstract mixin class $EventDraftCopyWith<$Res>  {
  factory $EventDraftCopyWith(EventDraft value, $Res Function(EventDraft) _then) = _$EventDraftCopyWithImpl;
@useResult
$Res call({
 String? clientDraftId, DraftVisibility? visibility, String title, String description, String? categoryId, DateTime? startAt, DateTime? endAt, DraftLocation? location, DraftMeetingPoint? meetingPoint, int? capacity, DraftJoinPolicy joinPolicy, bool joinPolicyAdjusted, Set<DraftLanguage> languages, DraftRestriction? restriction, DraftSkillLevel? skillLevel, String equipment, List<DraftPhoto> photos, String photosAltText
});


$DraftLocationCopyWith<$Res>? get location;$DraftMeetingPointCopyWith<$Res>? get meetingPoint;$DraftRestrictionCopyWith<$Res>? get restriction;

}
/// @nodoc
class _$EventDraftCopyWithImpl<$Res>
    implements $EventDraftCopyWith<$Res> {
  _$EventDraftCopyWithImpl(this._self, this._then);

  final EventDraft _self;
  final $Res Function(EventDraft) _then;

/// Create a copy of EventDraft
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? clientDraftId = freezed,Object? visibility = freezed,Object? title = null,Object? description = null,Object? categoryId = freezed,Object? startAt = freezed,Object? endAt = freezed,Object? location = freezed,Object? meetingPoint = freezed,Object? capacity = freezed,Object? joinPolicy = null,Object? joinPolicyAdjusted = null,Object? languages = null,Object? restriction = freezed,Object? skillLevel = freezed,Object? equipment = null,Object? photos = null,Object? photosAltText = null,}) {
  return _then(EventDraft(
clientDraftId: freezed == clientDraftId ? _self.clientDraftId : clientDraftId // ignore: cast_nullable_to_non_nullable
as String?,visibility: freezed == visibility ? _self.visibility : visibility // ignore: cast_nullable_to_non_nullable
as DraftVisibility?,title: null == title ? _self.title : title // ignore: cast_nullable_to_non_nullable
as String,description: null == description ? _self.description : description // ignore: cast_nullable_to_non_nullable
as String,categoryId: freezed == categoryId ? _self.categoryId : categoryId // ignore: cast_nullable_to_non_nullable
as String?,startAt: freezed == startAt ? _self.startAt : startAt // ignore: cast_nullable_to_non_nullable
as DateTime?,endAt: freezed == endAt ? _self.endAt : endAt // ignore: cast_nullable_to_non_nullable
as DateTime?,location: freezed == location ? _self.location : location // ignore: cast_nullable_to_non_nullable
as DraftLocation?,meetingPoint: freezed == meetingPoint ? _self.meetingPoint : meetingPoint // ignore: cast_nullable_to_non_nullable
as DraftMeetingPoint?,capacity: freezed == capacity ? _self.capacity : capacity // ignore: cast_nullable_to_non_nullable
as int?,joinPolicy: null == joinPolicy ? _self.joinPolicy : joinPolicy // ignore: cast_nullable_to_non_nullable
as DraftJoinPolicy,joinPolicyAdjusted: null == joinPolicyAdjusted ? _self.joinPolicyAdjusted : joinPolicyAdjusted // ignore: cast_nullable_to_non_nullable
as bool,languages: null == languages ? _self.languages : languages // ignore: cast_nullable_to_non_nullable
as Set<DraftLanguage>,restriction: freezed == restriction ? _self.restriction : restriction // ignore: cast_nullable_to_non_nullable
as DraftRestriction?,skillLevel: freezed == skillLevel ? _self.skillLevel : skillLevel // ignore: cast_nullable_to_non_nullable
as DraftSkillLevel?,equipment: null == equipment ? _self.equipment : equipment // ignore: cast_nullable_to_non_nullable
as String,photos: null == photos ? _self.photos : photos // ignore: cast_nullable_to_non_nullable
as List<DraftPhoto>,photosAltText: null == photosAltText ? _self.photosAltText : photosAltText // ignore: cast_nullable_to_non_nullable
as String,
  ));
}
/// Create a copy of EventDraft
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$DraftLocationCopyWith<$Res>? get location {
    if (_self.location == null) {
    return null;
  }

  return $DraftLocationCopyWith<$Res>(_self.location!, (value) {
    return _then(_self.copyWith(location: value));
  });
}/// Create a copy of EventDraft
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$DraftMeetingPointCopyWith<$Res>? get meetingPoint {
    if (_self.meetingPoint == null) {
    return null;
  }

  return $DraftMeetingPointCopyWith<$Res>(_self.meetingPoint!, (value) {
    return _then(_self.copyWith(meetingPoint: value));
  });
}/// Create a copy of EventDraft
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$DraftRestrictionCopyWith<$Res>? get restriction {
    if (_self.restriction == null) {
    return null;
  }

  return $DraftRestrictionCopyWith<$Res>(_self.restriction!, (value) {
    return _then(_self.copyWith(restriction: value));
  });
}
}



/// @nodoc


class _EventDraft extends EventDraft {
  const _EventDraft({this.clientDraftId, this.visibility, this.title = '', this.description = '', this.categoryId, this.startAt, this.endAt, this.location, this.meetingPoint, this.capacity, this.joinPolicy = DraftJoinPolicy.open, this.joinPolicyAdjusted = false,  Set<DraftLanguage> languages = const <DraftLanguage>{}, this.restriction, this.skillLevel, this.equipment = '',  List<DraftPhoto> photos = const <DraftPhoto>[], this.photosAltText = ''}): _languages = languages,_photos = photos,super._();
  

/// Idempotency key of the publication, assigned with the first save.
@override final  String? clientDraftId;
@override final  DraftVisibility? visibility;
@override@JsonKey() final  String title;
@override@JsonKey() final  String description;
@override final  String? categoryId;
@override final  DateTime? startAt;
@override final  DateTime? endAt;
@override final  DraftLocation? location;
@override final  DraftMeetingPoint? meetingPoint;
@override final  int? capacity;
@override@JsonKey() final  DraftJoinPolicy joinPolicy;
/// True while the policy was switched to Approval by rule A5, so the
/// form explains why.
@override@JsonKey() final  bool joinPolicyAdjusted;
 final  Set<DraftLanguage> _languages;
@override@JsonKey() Set<DraftLanguage> get languages {
  if (_languages is EqualUnmodifiableSetView) return _languages;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableSetView(_languages);
}

@override final  DraftRestriction? restriction;
@override final  DraftSkillLevel? skillLevel;
@override@JsonKey() final  String equipment;
/// Up to 5 photos; the first is the cover (BRQ-04 R7).
 final  List<DraftPhoto> _photos;
/// Up to 5 photos; the first is the cover (BRQ-04 R7).
@override@JsonKey() List<DraftPhoto> get photos {
  if (_photos is EqualUnmodifiableListView) return _photos;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_photos);
}

/// One optional description for all [photos], sent as the alt text of
/// each of them; empty means none (founder decision 2026-12-05, replaces
/// the per-photo description of BRQ-04 A17).
@override@JsonKey() final  String photosAltText;

/// Create a copy of EventDraft
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$EventDraftCopyWith<_EventDraft> get copyWith => __$EventDraftCopyWithImpl<_EventDraft>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _EventDraft&&(identical(other.clientDraftId, clientDraftId) || other.clientDraftId == clientDraftId)&&(identical(other.visibility, visibility) || other.visibility == visibility)&&(identical(other.title, title) || other.title == title)&&(identical(other.description, description) || other.description == description)&&(identical(other.categoryId, categoryId) || other.categoryId == categoryId)&&(identical(other.startAt, startAt) || other.startAt == startAt)&&(identical(other.endAt, endAt) || other.endAt == endAt)&&(identical(other.location, location) || other.location == location)&&(identical(other.meetingPoint, meetingPoint) || other.meetingPoint == meetingPoint)&&(identical(other.capacity, capacity) || other.capacity == capacity)&&(identical(other.joinPolicy, joinPolicy) || other.joinPolicy == joinPolicy)&&(identical(other.joinPolicyAdjusted, joinPolicyAdjusted) || other.joinPolicyAdjusted == joinPolicyAdjusted)&&const DeepCollectionEquality().equals(other.languages, _languages)&&(identical(other.restriction, restriction) || other.restriction == restriction)&&(identical(other.skillLevel, skillLevel) || other.skillLevel == skillLevel)&&(identical(other.equipment, equipment) || other.equipment == equipment)&&const DeepCollectionEquality().equals(other.photos, _photos)&&(identical(other.photosAltText, photosAltText) || other.photosAltText == photosAltText));
}


@override
int get hashCode {
    return Object.hash(runtimeType,clientDraftId,visibility,title,description,categoryId,startAt,endAt,location,meetingPoint,capacity,joinPolicy,joinPolicyAdjusted,const DeepCollectionEquality().hash(_languages),restriction,skillLevel,equipment,const DeepCollectionEquality().hash(_photos),photosAltText);
}

@override
String toString() {
    return 'EventDraft(clientDraftId: $clientDraftId, visibility: $visibility, title: $title, description: $description, categoryId: $categoryId, startAt: $startAt, endAt: $endAt, location: $location, meetingPoint: $meetingPoint, capacity: $capacity, joinPolicy: $joinPolicy, joinPolicyAdjusted: $joinPolicyAdjusted, languages: $languages, restriction: $restriction, skillLevel: $skillLevel, equipment: $equipment, photos: $photos, photosAltText: $photosAltText)';
}


}

/// @nodoc
abstract mixin class _$EventDraftCopyWith<$Res> implements $EventDraftCopyWith<$Res> {
  factory _$EventDraftCopyWith(_EventDraft value, $Res Function(_EventDraft) _then) = __$EventDraftCopyWithImpl;
@override @useResult
$Res call({
 String? clientDraftId, DraftVisibility? visibility, String title, String description, String? categoryId, DateTime? startAt, DateTime? endAt, DraftLocation? location, DraftMeetingPoint? meetingPoint, int? capacity, DraftJoinPolicy joinPolicy, bool joinPolicyAdjusted, Set<DraftLanguage> languages, DraftRestriction? restriction, DraftSkillLevel? skillLevel, String equipment, List<DraftPhoto> photos, String photosAltText
});


@override $DraftLocationCopyWith<$Res>? get location;@override $DraftMeetingPointCopyWith<$Res>? get meetingPoint;@override $DraftRestrictionCopyWith<$Res>? get restriction;

}
/// @nodoc
class __$EventDraftCopyWithImpl<$Res>
    implements _$EventDraftCopyWith<$Res> {
  __$EventDraftCopyWithImpl(this._self, this._then);

  final _EventDraft _self;
  final $Res Function(_EventDraft) _then;

/// Create a copy of EventDraft
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? clientDraftId = freezed,Object? visibility = freezed,Object? title = null,Object? description = null,Object? categoryId = freezed,Object? startAt = freezed,Object? endAt = freezed,Object? location = freezed,Object? meetingPoint = freezed,Object? capacity = freezed,Object? joinPolicy = null,Object? joinPolicyAdjusted = null,Object? languages = null,Object? restriction = freezed,Object? skillLevel = freezed,Object? equipment = null,Object? photos = null,Object? photosAltText = null,}) {
  return _then(_EventDraft(
clientDraftId: freezed == clientDraftId ? _self.clientDraftId : clientDraftId // ignore: cast_nullable_to_non_nullable
as String?,visibility: freezed == visibility ? _self.visibility : visibility // ignore: cast_nullable_to_non_nullable
as DraftVisibility?,title: null == title ? _self.title : title // ignore: cast_nullable_to_non_nullable
as String,description: null == description ? _self.description : description // ignore: cast_nullable_to_non_nullable
as String,categoryId: freezed == categoryId ? _self.categoryId : categoryId // ignore: cast_nullable_to_non_nullable
as String?,startAt: freezed == startAt ? _self.startAt : startAt // ignore: cast_nullable_to_non_nullable
as DateTime?,endAt: freezed == endAt ? _self.endAt : endAt // ignore: cast_nullable_to_non_nullable
as DateTime?,location: freezed == location ? _self.location : location // ignore: cast_nullable_to_non_nullable
as DraftLocation?,meetingPoint: freezed == meetingPoint ? _self.meetingPoint : meetingPoint // ignore: cast_nullable_to_non_nullable
as DraftMeetingPoint?,capacity: freezed == capacity ? _self.capacity : capacity // ignore: cast_nullable_to_non_nullable
as int?,joinPolicy: null == joinPolicy ? _self.joinPolicy : joinPolicy // ignore: cast_nullable_to_non_nullable
as DraftJoinPolicy,joinPolicyAdjusted: null == joinPolicyAdjusted ? _self.joinPolicyAdjusted : joinPolicyAdjusted // ignore: cast_nullable_to_non_nullable
as bool,languages: null == languages ? _self._languages : languages // ignore: cast_nullable_to_non_nullable
as Set<DraftLanguage>,restriction: freezed == restriction ? _self.restriction : restriction // ignore: cast_nullable_to_non_nullable
as DraftRestriction?,skillLevel: freezed == skillLevel ? _self.skillLevel : skillLevel // ignore: cast_nullable_to_non_nullable
as DraftSkillLevel?,equipment: null == equipment ? _self.equipment : equipment // ignore: cast_nullable_to_non_nullable
as String,photos: null == photos ? _self._photos : photos // ignore: cast_nullable_to_non_nullable
as List<DraftPhoto>,photosAltText: null == photosAltText ? _self.photosAltText : photosAltText // ignore: cast_nullable_to_non_nullable
as String,
  ));
}

/// Create a copy of EventDraft
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$DraftLocationCopyWith<$Res>? get location {
    if (_self.location == null) {
    return null;
  }

  return $DraftLocationCopyWith<$Res>(_self.location!, (value) {
    return _then(_self.copyWith(location: value));
  });
}/// Create a copy of EventDraft
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$DraftMeetingPointCopyWith<$Res>? get meetingPoint {
    if (_self.meetingPoint == null) {
    return null;
  }

  return $DraftMeetingPointCopyWith<$Res>(_self.meetingPoint!, (value) {
    return _then(_self.copyWith(meetingPoint: value));
  });
}/// Create a copy of EventDraft
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$DraftRestrictionCopyWith<$Res>? get restriction {
    if (_self.restriction == null) {
    return null;
  }

  return $DraftRestrictionCopyWith<$Res>(_self.restriction!, (value) {
    return _then(_self.copyWith(restriction: value));
  });
}
}

// dart format on
