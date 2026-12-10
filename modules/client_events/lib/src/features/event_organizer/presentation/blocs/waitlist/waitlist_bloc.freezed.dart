// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'waitlist_bloc.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format off
T _$identity<T>(T value) => value;
/// @nodoc
mixin _$WaitlistEvent {





@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is WaitlistEvent);
}


@override
int get hashCode => runtimeType.hashCode;

@override
String toString() {
    return 'WaitlistEvent()';
}


}

/// @nodoc
class $WaitlistEventCopyWith<$Res>  {
$WaitlistEventCopyWith(WaitlistEvent _, $Res Function(WaitlistEvent) __);
}



/// @nodoc


class _Started implements WaitlistEvent {
  const _Started();
  






@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _Started);
}


@override
int get hashCode => runtimeType.hashCode;

@override
String toString() {
    return 'WaitlistEvent.started()';
}


}




/// @nodoc


class _Promoted implements WaitlistEvent {
  const _Promoted(this.entry);
  

 final  WaitlistEntry entry;

/// Create a copy of WaitlistEvent
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$PromotedCopyWith<_Promoted> get copyWith => __$PromotedCopyWithImpl<_Promoted>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _Promoted&&(identical(other.entry, entry) || other.entry == entry));
}


@override
int get hashCode {
    return Object.hash(runtimeType,entry);
}

@override
String toString() {
    return 'WaitlistEvent.promoted(entry: $entry)';
}


}

/// @nodoc
abstract mixin class _$PromotedCopyWith<$Res> implements $WaitlistEventCopyWith<$Res> {
  factory _$PromotedCopyWith(_Promoted value, $Res Function(_Promoted) _then) = __$PromotedCopyWithImpl;
@useResult
$Res call({
 WaitlistEntry entry
});




}
/// @nodoc
class __$PromotedCopyWithImpl<$Res>
    implements _$PromotedCopyWith<$Res> {
  __$PromotedCopyWithImpl(this._self, this._then);

  final _Promoted _self;
  final $Res Function(_Promoted) _then;

/// Create a copy of WaitlistEvent
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') $Res call({Object? entry = null,}) {
  return _then(_Promoted(
null == entry ? _self.entry : entry // ignore: cast_nullable_to_non_nullable
as WaitlistEntry,
  ));
}


}

/// @nodoc
mixin _$WaitlistState {

 StateStatus get status; List<WaitlistEntry> get entries; StateStatus get promoteStatus;/// The entry whose promotion is on its way (its More shows the loading
/// state).
 String? get promotingEntryId;/// The name of the person just promoted.
 String? get promotedName;
/// Create a copy of WaitlistState
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$WaitlistStateCopyWith<WaitlistState> get copyWith => _$WaitlistStateCopyWithImpl<WaitlistState>(this as WaitlistState, _$identity);



@override
bool operator ==(Object other) {
  final _this = this as WaitlistState;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is WaitlistState&&(identical(other.status, _this.status) || other.status == _this.status)&&const DeepCollectionEquality().equals(other.entries, _this.entries)&&(identical(other.promoteStatus, _this.promoteStatus) || other.promoteStatus == _this.promoteStatus)&&(identical(other.promotingEntryId, _this.promotingEntryId) || other.promotingEntryId == _this.promotingEntryId)&&(identical(other.promotedName, _this.promotedName) || other.promotedName == _this.promotedName));
}


@override
int get hashCode {
  final _this = this as WaitlistState;
  return Object.hash(runtimeType,_this.status,const DeepCollectionEquality().hash(_this.entries),_this.promoteStatus,_this.promotingEntryId,_this.promotedName);
}

@override
String toString() {
  final _this = this as WaitlistState;
  return 'WaitlistState(status: ${_this.status}, entries: ${_this.entries}, promoteStatus: ${_this.promoteStatus}, promotingEntryId: ${_this.promotingEntryId}, promotedName: ${_this.promotedName})';
}


}

/// @nodoc
abstract mixin class $WaitlistStateCopyWith<$Res>  {
  factory $WaitlistStateCopyWith(WaitlistState value, $Res Function(WaitlistState) _then) = _$WaitlistStateCopyWithImpl;
@useResult
$Res call({
 StateStatus status, List<WaitlistEntry> entries, StateStatus promoteStatus, String? promotingEntryId, String? promotedName
});


$StateStatusCopyWith<$Res> get status;$StateStatusCopyWith<$Res> get promoteStatus;

}
/// @nodoc
class _$WaitlistStateCopyWithImpl<$Res>
    implements $WaitlistStateCopyWith<$Res> {
  _$WaitlistStateCopyWithImpl(this._self, this._then);

  final WaitlistState _self;
  final $Res Function(WaitlistState) _then;

/// Create a copy of WaitlistState
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? status = null,Object? entries = null,Object? promoteStatus = null,Object? promotingEntryId = freezed,Object? promotedName = freezed,}) {
  return _then(WaitlistState(
status: null == status ? _self.status : status // ignore: cast_nullable_to_non_nullable
as StateStatus,entries: null == entries ? _self.entries : entries // ignore: cast_nullable_to_non_nullable
as List<WaitlistEntry>,promoteStatus: null == promoteStatus ? _self.promoteStatus : promoteStatus // ignore: cast_nullable_to_non_nullable
as StateStatus,promotingEntryId: freezed == promotingEntryId ? _self.promotingEntryId : promotingEntryId // ignore: cast_nullable_to_non_nullable
as String?,promotedName: freezed == promotedName ? _self.promotedName : promotedName // ignore: cast_nullable_to_non_nullable
as String?,
  ));
}
/// Create a copy of WaitlistState
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$StateStatusCopyWith<$Res> get status {
  
  return $StateStatusCopyWith<$Res>(_self.status, (value) {
    return _then(_self.copyWith(status: value));
  });
}/// Create a copy of WaitlistState
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$StateStatusCopyWith<$Res> get promoteStatus {
  
  return $StateStatusCopyWith<$Res>(_self.promoteStatus, (value) {
    return _then(_self.copyWith(promoteStatus: value));
  });
}
}



/// @nodoc


class _WaitlistState implements WaitlistState {
  const _WaitlistState({this.status = const StateStatus.initial(),  List<WaitlistEntry> entries = const <WaitlistEntry>[], this.promoteStatus = const StateStatus.initial(), this.promotingEntryId, this.promotedName}): _entries = entries;
  

@override@JsonKey() final  StateStatus status;
 final  List<WaitlistEntry> _entries;
@override@JsonKey() List<WaitlistEntry> get entries {
  if (_entries is EqualUnmodifiableListView) return _entries;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_entries);
}

@override@JsonKey() final  StateStatus promoteStatus;
/// The entry whose promotion is on its way (its More shows the loading
/// state).
@override final  String? promotingEntryId;
/// The name of the person just promoted.
@override final  String? promotedName;

/// Create a copy of WaitlistState
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$WaitlistStateCopyWith<_WaitlistState> get copyWith => __$WaitlistStateCopyWithImpl<_WaitlistState>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _WaitlistState&&(identical(other.status, status) || other.status == status)&&const DeepCollectionEquality().equals(other.entries, _entries)&&(identical(other.promoteStatus, promoteStatus) || other.promoteStatus == promoteStatus)&&(identical(other.promotingEntryId, promotingEntryId) || other.promotingEntryId == promotingEntryId)&&(identical(other.promotedName, promotedName) || other.promotedName == promotedName));
}


@override
int get hashCode {
    return Object.hash(runtimeType,status,const DeepCollectionEquality().hash(_entries),promoteStatus,promotingEntryId,promotedName);
}

@override
String toString() {
    return 'WaitlistState(status: $status, entries: $entries, promoteStatus: $promoteStatus, promotingEntryId: $promotingEntryId, promotedName: $promotedName)';
}


}

/// @nodoc
abstract mixin class _$WaitlistStateCopyWith<$Res> implements $WaitlistStateCopyWith<$Res> {
  factory _$WaitlistStateCopyWith(_WaitlistState value, $Res Function(_WaitlistState) _then) = __$WaitlistStateCopyWithImpl;
@override @useResult
$Res call({
 StateStatus status, List<WaitlistEntry> entries, StateStatus promoteStatus, String? promotingEntryId, String? promotedName
});


@override $StateStatusCopyWith<$Res> get status;@override $StateStatusCopyWith<$Res> get promoteStatus;

}
/// @nodoc
class __$WaitlistStateCopyWithImpl<$Res>
    implements _$WaitlistStateCopyWith<$Res> {
  __$WaitlistStateCopyWithImpl(this._self, this._then);

  final _WaitlistState _self;
  final $Res Function(_WaitlistState) _then;

/// Create a copy of WaitlistState
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? status = null,Object? entries = null,Object? promoteStatus = null,Object? promotingEntryId = freezed,Object? promotedName = freezed,}) {
  return _then(_WaitlistState(
status: null == status ? _self.status : status // ignore: cast_nullable_to_non_nullable
as StateStatus,entries: null == entries ? _self._entries : entries // ignore: cast_nullable_to_non_nullable
as List<WaitlistEntry>,promoteStatus: null == promoteStatus ? _self.promoteStatus : promoteStatus // ignore: cast_nullable_to_non_nullable
as StateStatus,promotingEntryId: freezed == promotingEntryId ? _self.promotingEntryId : promotingEntryId // ignore: cast_nullable_to_non_nullable
as String?,promotedName: freezed == promotedName ? _self.promotedName : promotedName // ignore: cast_nullable_to_non_nullable
as String?,
  ));
}

/// Create a copy of WaitlistState
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$StateStatusCopyWith<$Res> get status {
  
  return $StateStatusCopyWith<$Res>(_self.status, (value) {
    return _then(_self.copyWith(status: value));
  });
}/// Create a copy of WaitlistState
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$StateStatusCopyWith<$Res> get promoteStatus {
  
  return $StateStatusCopyWith<$Res>(_self.promoteStatus, (value) {
    return _then(_self.copyWith(promoteStatus: value));
  });
}
}

// dart format on
