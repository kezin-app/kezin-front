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
mixin _$EventDraft {

 DraftVisibility? get visibility; String get title; String get description; String? get categoryId; DateTime? get startAt; DateTime? get endAt; int? get capacity; DraftJoinPolicy get joinPolicy;/// True while the policy was switched to Approval by rule A5, so the
/// form explains why.
 bool get joinPolicyAdjusted; Set<DraftLanguage> get languages; DraftRestriction? get restriction; DraftSkillLevel? get skillLevel; String get equipment;
/// Create a copy of EventDraft
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$EventDraftCopyWith<EventDraft> get copyWith => _$EventDraftCopyWithImpl<EventDraft>(this as EventDraft, _$identity);



@override
bool operator ==(Object other) {
  final _this = this as EventDraft;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is EventDraft&&(identical(other.visibility, _this.visibility) || other.visibility == _this.visibility)&&(identical(other.title, _this.title) || other.title == _this.title)&&(identical(other.description, _this.description) || other.description == _this.description)&&(identical(other.categoryId, _this.categoryId) || other.categoryId == _this.categoryId)&&(identical(other.startAt, _this.startAt) || other.startAt == _this.startAt)&&(identical(other.endAt, _this.endAt) || other.endAt == _this.endAt)&&(identical(other.capacity, _this.capacity) || other.capacity == _this.capacity)&&(identical(other.joinPolicy, _this.joinPolicy) || other.joinPolicy == _this.joinPolicy)&&(identical(other.joinPolicyAdjusted, _this.joinPolicyAdjusted) || other.joinPolicyAdjusted == _this.joinPolicyAdjusted)&&const DeepCollectionEquality().equals(other.languages, _this.languages)&&(identical(other.restriction, _this.restriction) || other.restriction == _this.restriction)&&(identical(other.skillLevel, _this.skillLevel) || other.skillLevel == _this.skillLevel)&&(identical(other.equipment, _this.equipment) || other.equipment == _this.equipment));
}


@override
int get hashCode {
  final _this = this as EventDraft;
  return Object.hash(runtimeType,_this.visibility,_this.title,_this.description,_this.categoryId,_this.startAt,_this.endAt,_this.capacity,_this.joinPolicy,_this.joinPolicyAdjusted,const DeepCollectionEquality().hash(_this.languages),_this.restriction,_this.skillLevel,_this.equipment);
}

@override
String toString() {
  final _this = this as EventDraft;
  return 'EventDraft(visibility: ${_this.visibility}, title: ${_this.title}, description: ${_this.description}, categoryId: ${_this.categoryId}, startAt: ${_this.startAt}, endAt: ${_this.endAt}, capacity: ${_this.capacity}, joinPolicy: ${_this.joinPolicy}, joinPolicyAdjusted: ${_this.joinPolicyAdjusted}, languages: ${_this.languages}, restriction: ${_this.restriction}, skillLevel: ${_this.skillLevel}, equipment: ${_this.equipment})';
}


}

/// @nodoc
abstract mixin class $EventDraftCopyWith<$Res>  {
  factory $EventDraftCopyWith(EventDraft value, $Res Function(EventDraft) _then) = _$EventDraftCopyWithImpl;
@useResult
$Res call({
 DraftVisibility? visibility, String title, String description, String? categoryId, DateTime? startAt, DateTime? endAt, int? capacity, DraftJoinPolicy joinPolicy, bool joinPolicyAdjusted, Set<DraftLanguage> languages, DraftRestriction? restriction, DraftSkillLevel? skillLevel, String equipment
});


$DraftRestrictionCopyWith<$Res>? get restriction;

}
/// @nodoc
class _$EventDraftCopyWithImpl<$Res>
    implements $EventDraftCopyWith<$Res> {
  _$EventDraftCopyWithImpl(this._self, this._then);

  final EventDraft _self;
  final $Res Function(EventDraft) _then;

/// Create a copy of EventDraft
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? visibility = freezed,Object? title = null,Object? description = null,Object? categoryId = freezed,Object? startAt = freezed,Object? endAt = freezed,Object? capacity = freezed,Object? joinPolicy = null,Object? joinPolicyAdjusted = null,Object? languages = null,Object? restriction = freezed,Object? skillLevel = freezed,Object? equipment = null,}) {
  return _then(EventDraft(
visibility: freezed == visibility ? _self.visibility : visibility // ignore: cast_nullable_to_non_nullable
as DraftVisibility?,title: null == title ? _self.title : title // ignore: cast_nullable_to_non_nullable
as String,description: null == description ? _self.description : description // ignore: cast_nullable_to_non_nullable
as String,categoryId: freezed == categoryId ? _self.categoryId : categoryId // ignore: cast_nullable_to_non_nullable
as String?,startAt: freezed == startAt ? _self.startAt : startAt // ignore: cast_nullable_to_non_nullable
as DateTime?,endAt: freezed == endAt ? _self.endAt : endAt // ignore: cast_nullable_to_non_nullable
as DateTime?,capacity: freezed == capacity ? _self.capacity : capacity // ignore: cast_nullable_to_non_nullable
as int?,joinPolicy: null == joinPolicy ? _self.joinPolicy : joinPolicy // ignore: cast_nullable_to_non_nullable
as DraftJoinPolicy,joinPolicyAdjusted: null == joinPolicyAdjusted ? _self.joinPolicyAdjusted : joinPolicyAdjusted // ignore: cast_nullable_to_non_nullable
as bool,languages: null == languages ? _self.languages : languages // ignore: cast_nullable_to_non_nullable
as Set<DraftLanguage>,restriction: freezed == restriction ? _self.restriction : restriction // ignore: cast_nullable_to_non_nullable
as DraftRestriction?,skillLevel: freezed == skillLevel ? _self.skillLevel : skillLevel // ignore: cast_nullable_to_non_nullable
as DraftSkillLevel?,equipment: null == equipment ? _self.equipment : equipment // ignore: cast_nullable_to_non_nullable
as String,
  ));
}
/// Create a copy of EventDraft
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
  const _EventDraft({this.visibility, this.title = '', this.description = '', this.categoryId, this.startAt, this.endAt, this.capacity, this.joinPolicy = DraftJoinPolicy.open, this.joinPolicyAdjusted = false,  Set<DraftLanguage> languages = const <DraftLanguage>{}, this.restriction, this.skillLevel, this.equipment = ''}): _languages = languages,super._();
  

@override final  DraftVisibility? visibility;
@override@JsonKey() final  String title;
@override@JsonKey() final  String description;
@override final  String? categoryId;
@override final  DateTime? startAt;
@override final  DateTime? endAt;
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

/// Create a copy of EventDraft
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$EventDraftCopyWith<_EventDraft> get copyWith => __$EventDraftCopyWithImpl<_EventDraft>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _EventDraft&&(identical(other.visibility, visibility) || other.visibility == visibility)&&(identical(other.title, title) || other.title == title)&&(identical(other.description, description) || other.description == description)&&(identical(other.categoryId, categoryId) || other.categoryId == categoryId)&&(identical(other.startAt, startAt) || other.startAt == startAt)&&(identical(other.endAt, endAt) || other.endAt == endAt)&&(identical(other.capacity, capacity) || other.capacity == capacity)&&(identical(other.joinPolicy, joinPolicy) || other.joinPolicy == joinPolicy)&&(identical(other.joinPolicyAdjusted, joinPolicyAdjusted) || other.joinPolicyAdjusted == joinPolicyAdjusted)&&const DeepCollectionEquality().equals(other.languages, _languages)&&(identical(other.restriction, restriction) || other.restriction == restriction)&&(identical(other.skillLevel, skillLevel) || other.skillLevel == skillLevel)&&(identical(other.equipment, equipment) || other.equipment == equipment));
}


@override
int get hashCode {
    return Object.hash(runtimeType,visibility,title,description,categoryId,startAt,endAt,capacity,joinPolicy,joinPolicyAdjusted,const DeepCollectionEquality().hash(_languages),restriction,skillLevel,equipment);
}

@override
String toString() {
    return 'EventDraft(visibility: $visibility, title: $title, description: $description, categoryId: $categoryId, startAt: $startAt, endAt: $endAt, capacity: $capacity, joinPolicy: $joinPolicy, joinPolicyAdjusted: $joinPolicyAdjusted, languages: $languages, restriction: $restriction, skillLevel: $skillLevel, equipment: $equipment)';
}


}

/// @nodoc
abstract mixin class _$EventDraftCopyWith<$Res> implements $EventDraftCopyWith<$Res> {
  factory _$EventDraftCopyWith(_EventDraft value, $Res Function(_EventDraft) _then) = __$EventDraftCopyWithImpl;
@override @useResult
$Res call({
 DraftVisibility? visibility, String title, String description, String? categoryId, DateTime? startAt, DateTime? endAt, int? capacity, DraftJoinPolicy joinPolicy, bool joinPolicyAdjusted, Set<DraftLanguage> languages, DraftRestriction? restriction, DraftSkillLevel? skillLevel, String equipment
});


@override $DraftRestrictionCopyWith<$Res>? get restriction;

}
/// @nodoc
class __$EventDraftCopyWithImpl<$Res>
    implements _$EventDraftCopyWith<$Res> {
  __$EventDraftCopyWithImpl(this._self, this._then);

  final _EventDraft _self;
  final $Res Function(_EventDraft) _then;

/// Create a copy of EventDraft
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? visibility = freezed,Object? title = null,Object? description = null,Object? categoryId = freezed,Object? startAt = freezed,Object? endAt = freezed,Object? capacity = freezed,Object? joinPolicy = null,Object? joinPolicyAdjusted = null,Object? languages = null,Object? restriction = freezed,Object? skillLevel = freezed,Object? equipment = null,}) {
  return _then(_EventDraft(
visibility: freezed == visibility ? _self.visibility : visibility // ignore: cast_nullable_to_non_nullable
as DraftVisibility?,title: null == title ? _self.title : title // ignore: cast_nullable_to_non_nullable
as String,description: null == description ? _self.description : description // ignore: cast_nullable_to_non_nullable
as String,categoryId: freezed == categoryId ? _self.categoryId : categoryId // ignore: cast_nullable_to_non_nullable
as String?,startAt: freezed == startAt ? _self.startAt : startAt // ignore: cast_nullable_to_non_nullable
as DateTime?,endAt: freezed == endAt ? _self.endAt : endAt // ignore: cast_nullable_to_non_nullable
as DateTime?,capacity: freezed == capacity ? _self.capacity : capacity // ignore: cast_nullable_to_non_nullable
as int?,joinPolicy: null == joinPolicy ? _self.joinPolicy : joinPolicy // ignore: cast_nullable_to_non_nullable
as DraftJoinPolicy,joinPolicyAdjusted: null == joinPolicyAdjusted ? _self.joinPolicyAdjusted : joinPolicyAdjusted // ignore: cast_nullable_to_non_nullable
as bool,languages: null == languages ? _self._languages : languages // ignore: cast_nullable_to_non_nullable
as Set<DraftLanguage>,restriction: freezed == restriction ? _self.restriction : restriction // ignore: cast_nullable_to_non_nullable
as DraftRestriction?,skillLevel: freezed == skillLevel ? _self.skillLevel : skillLevel // ignore: cast_nullable_to_non_nullable
as DraftSkillLevel?,equipment: null == equipment ? _self.equipment : equipment // ignore: cast_nullable_to_non_nullable
as String,
  ));
}

/// Create a copy of EventDraft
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
