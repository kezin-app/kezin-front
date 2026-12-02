// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'event_editor_bloc.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format off
T _$identity<T>(T value) => value;
/// @nodoc
mixin _$EventEditorEvent {





@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is EventEditorEvent);
}


@override
int get hashCode => runtimeType.hashCode;

@override
String toString() {
    return 'EventEditorEvent()';
}


}

/// @nodoc
class $EventEditorEventCopyWith<$Res>  {
$EventEditorEventCopyWith(EventEditorEvent _, $Res Function(EventEditorEvent) __);
}



/// @nodoc


class _Started implements EventEditorEvent {
  const _Started({required this.languageCode, this.placeId});
  

 final  String languageCode;
 final  String? placeId;

/// Create a copy of EventEditorEvent
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$StartedCopyWith<_Started> get copyWith => __$StartedCopyWithImpl<_Started>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _Started&&(identical(other.languageCode, languageCode) || other.languageCode == languageCode)&&(identical(other.placeId, placeId) || other.placeId == placeId));
}


@override
int get hashCode {
    return Object.hash(runtimeType,languageCode,placeId);
}

@override
String toString() {
    return 'EventEditorEvent.started(languageCode: $languageCode, placeId: $placeId)';
}


}

/// @nodoc
abstract mixin class _$StartedCopyWith<$Res> implements $EventEditorEventCopyWith<$Res> {
  factory _$StartedCopyWith(_Started value, $Res Function(_Started) _then) = __$StartedCopyWithImpl;
@useResult
$Res call({
 String languageCode, String? placeId
});




}
/// @nodoc
class __$StartedCopyWithImpl<$Res>
    implements _$StartedCopyWith<$Res> {
  __$StartedCopyWithImpl(this._self, this._then);

  final _Started _self;
  final $Res Function(_Started) _then;

/// Create a copy of EventEditorEvent
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') $Res call({Object? languageCode = null,Object? placeId = freezed,}) {
  return _then(_Started(
languageCode: null == languageCode ? _self.languageCode : languageCode // ignore: cast_nullable_to_non_nullable
as String,placeId: freezed == placeId ? _self.placeId : placeId // ignore: cast_nullable_to_non_nullable
as String?,
  ));
}


}

/// @nodoc


class _Continued implements EventEditorEvent {
  const _Continued();
  






@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _Continued);
}


@override
int get hashCode => runtimeType.hashCode;

@override
String toString() {
    return 'EventEditorEvent.continued()';
}


}




/// @nodoc


class _Restarted implements EventEditorEvent {
  const _Restarted();
  






@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _Restarted);
}


@override
int get hashCode => runtimeType.hashCode;

@override
String toString() {
    return 'EventEditorEvent.restarted()';
}


}




/// @nodoc


class _Changed implements EventEditorEvent {
  const _Changed(this.draft);
  

 final  EventDraft draft;

/// Create a copy of EventEditorEvent
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$ChangedCopyWith<_Changed> get copyWith => __$ChangedCopyWithImpl<_Changed>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _Changed&&(identical(other.draft, draft) || other.draft == draft));
}


@override
int get hashCode {
    return Object.hash(runtimeType,draft);
}

@override
String toString() {
    return 'EventEditorEvent.changed(draft: $draft)';
}


}

/// @nodoc
abstract mixin class _$ChangedCopyWith<$Res> implements $EventEditorEventCopyWith<$Res> {
  factory _$ChangedCopyWith(_Changed value, $Res Function(_Changed) _then) = __$ChangedCopyWithImpl;
@useResult
$Res call({
 EventDraft draft
});


$EventDraftCopyWith<$Res> get draft;

}
/// @nodoc
class __$ChangedCopyWithImpl<$Res>
    implements _$ChangedCopyWith<$Res> {
  __$ChangedCopyWithImpl(this._self, this._then);

  final _Changed _self;
  final $Res Function(_Changed) _then;

/// Create a copy of EventEditorEvent
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') $Res call({Object? draft = null,}) {
  return _then(_Changed(
null == draft ? _self.draft : draft // ignore: cast_nullable_to_non_nullable
as EventDraft,
  ));
}

/// Create a copy of EventEditorEvent
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$EventDraftCopyWith<$Res> get draft {
  
  return $EventDraftCopyWith<$Res>(_self.draft, (value) {
    return _then(_self.copyWith(draft: value));
  });
}
}

/// @nodoc


class _ValidationRequested implements EventEditorEvent {
  const _ValidationRequested();
  






@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _ValidationRequested);
}


@override
int get hashCode => runtimeType.hashCode;

@override
String toString() {
    return 'EventEditorEvent.validationRequested()';
}


}




/// @nodoc


class _PhotosRequested implements EventEditorEvent {
  const _PhotosRequested();
  






@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _PhotosRequested);
}


@override
int get hashCode => runtimeType.hashCode;

@override
String toString() {
    return 'EventEditorEvent.photosRequested()';
}


}




/// @nodoc


class _PhotoPicked implements EventEditorEvent {
  const _PhotoPicked(this.file);
  

 final  AppPickedFile file;

/// Create a copy of EventEditorEvent
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$PhotoPickedCopyWith<_PhotoPicked> get copyWith => __$PhotoPickedCopyWithImpl<_PhotoPicked>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _PhotoPicked&&(identical(other.file, file) || other.file == file));
}


@override
int get hashCode {
    return Object.hash(runtimeType,file);
}

@override
String toString() {
    return 'EventEditorEvent.photoPicked(file: $file)';
}


}

/// @nodoc
abstract mixin class _$PhotoPickedCopyWith<$Res> implements $EventEditorEventCopyWith<$Res> {
  factory _$PhotoPickedCopyWith(_PhotoPicked value, $Res Function(_PhotoPicked) _then) = __$PhotoPickedCopyWithImpl;
@useResult
$Res call({
 AppPickedFile file
});




}
/// @nodoc
class __$PhotoPickedCopyWithImpl<$Res>
    implements _$PhotoPickedCopyWith<$Res> {
  __$PhotoPickedCopyWithImpl(this._self, this._then);

  final _PhotoPicked _self;
  final $Res Function(_PhotoPicked) _then;

/// Create a copy of EventEditorEvent
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') $Res call({Object? file = null,}) {
  return _then(_PhotoPicked(
null == file ? _self.file : file // ignore: cast_nullable_to_non_nullable
as AppPickedFile,
  ));
}


}

/// @nodoc


class _UploadDismissed implements EventEditorEvent {
  const _UploadDismissed(this.localId);
  

 final  String localId;

/// Create a copy of EventEditorEvent
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$UploadDismissedCopyWith<_UploadDismissed> get copyWith => __$UploadDismissedCopyWithImpl<_UploadDismissed>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _UploadDismissed&&(identical(other.localId, localId) || other.localId == localId));
}


@override
int get hashCode {
    return Object.hash(runtimeType,localId);
}

@override
String toString() {
    return 'EventEditorEvent.uploadDismissed(localId: $localId)';
}


}

/// @nodoc
abstract mixin class _$UploadDismissedCopyWith<$Res> implements $EventEditorEventCopyWith<$Res> {
  factory _$UploadDismissedCopyWith(_UploadDismissed value, $Res Function(_UploadDismissed) _then) = __$UploadDismissedCopyWithImpl;
@useResult
$Res call({
 String localId
});




}
/// @nodoc
class __$UploadDismissedCopyWithImpl<$Res>
    implements _$UploadDismissedCopyWith<$Res> {
  __$UploadDismissedCopyWithImpl(this._self, this._then);

  final _UploadDismissed _self;
  final $Res Function(_UploadDismissed) _then;

/// Create a copy of EventEditorEvent
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') $Res call({Object? localId = null,}) {
  return _then(_UploadDismissed(
null == localId ? _self.localId : localId // ignore: cast_nullable_to_non_nullable
as String,
  ));
}


}

/// @nodoc


class _PublishRequested implements EventEditorEvent {
  const _PublishRequested({required this.languageCode});
  

 final  String languageCode;

/// Create a copy of EventEditorEvent
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$PublishRequestedCopyWith<_PublishRequested> get copyWith => __$PublishRequestedCopyWithImpl<_PublishRequested>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _PublishRequested&&(identical(other.languageCode, languageCode) || other.languageCode == languageCode));
}


@override
int get hashCode {
    return Object.hash(runtimeType,languageCode);
}

@override
String toString() {
    return 'EventEditorEvent.publishRequested(languageCode: $languageCode)';
}


}

/// @nodoc
abstract mixin class _$PublishRequestedCopyWith<$Res> implements $EventEditorEventCopyWith<$Res> {
  factory _$PublishRequestedCopyWith(_PublishRequested value, $Res Function(_PublishRequested) _then) = __$PublishRequestedCopyWithImpl;
@useResult
$Res call({
 String languageCode
});




}
/// @nodoc
class __$PublishRequestedCopyWithImpl<$Res>
    implements _$PublishRequestedCopyWith<$Res> {
  __$PublishRequestedCopyWithImpl(this._self, this._then);

  final _PublishRequested _self;
  final $Res Function(_PublishRequested) _then;

/// Create a copy of EventEditorEvent
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') $Res call({Object? languageCode = null,}) {
  return _then(_PublishRequested(
languageCode: null == languageCode ? _self.languageCode : languageCode // ignore: cast_nullable_to_non_nullable
as String,
  ));
}


}

/// @nodoc
mixin _$EventEditorState {

 EventEditorPhase get phase; EventDraft get draft; List<CatalogCategory> get categories; bool get categoriesFailed;/// Empty required fields show their errors too (after Publish).
 bool get showAllIssues;/// The place of "Create an event here", set on an empty form and on "New
/// event".
 DraftLocation? get placeLocation;/// Photos uploading or refused, not yet part of the Draft.
 List<PhotoUpload> get uploads;/// The publication in flight or its failure.
 StateStatus get publishStatus;/// Set once the server accepted the event.
 PublishResult? get published;
/// Create a copy of EventEditorState
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$EventEditorStateCopyWith<EventEditorState> get copyWith => _$EventEditorStateCopyWithImpl<EventEditorState>(this as EventEditorState, _$identity);



@override
bool operator ==(Object other) {
  final _this = this as EventEditorState;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is EventEditorState&&(identical(other.phase, _this.phase) || other.phase == _this.phase)&&(identical(other.draft, _this.draft) || other.draft == _this.draft)&&const DeepCollectionEquality().equals(other.categories, _this.categories)&&(identical(other.categoriesFailed, _this.categoriesFailed) || other.categoriesFailed == _this.categoriesFailed)&&(identical(other.showAllIssues, _this.showAllIssues) || other.showAllIssues == _this.showAllIssues)&&(identical(other.placeLocation, _this.placeLocation) || other.placeLocation == _this.placeLocation)&&const DeepCollectionEquality().equals(other.uploads, _this.uploads)&&(identical(other.publishStatus, _this.publishStatus) || other.publishStatus == _this.publishStatus)&&(identical(other.published, _this.published) || other.published == _this.published));
}


@override
int get hashCode {
  final _this = this as EventEditorState;
  return Object.hash(runtimeType,_this.phase,_this.draft,const DeepCollectionEquality().hash(_this.categories),_this.categoriesFailed,_this.showAllIssues,_this.placeLocation,const DeepCollectionEquality().hash(_this.uploads),_this.publishStatus,_this.published);
}

@override
String toString() {
  final _this = this as EventEditorState;
  return 'EventEditorState(phase: ${_this.phase}, draft: ${_this.draft}, categories: ${_this.categories}, categoriesFailed: ${_this.categoriesFailed}, showAllIssues: ${_this.showAllIssues}, placeLocation: ${_this.placeLocation}, uploads: ${_this.uploads}, publishStatus: ${_this.publishStatus}, published: ${_this.published})';
}


}

/// @nodoc
abstract mixin class $EventEditorStateCopyWith<$Res>  {
  factory $EventEditorStateCopyWith(EventEditorState value, $Res Function(EventEditorState) _then) = _$EventEditorStateCopyWithImpl;
@useResult
$Res call({
 EventEditorPhase phase, EventDraft draft, List<CatalogCategory> categories, bool categoriesFailed, bool showAllIssues, DraftLocation? placeLocation, List<PhotoUpload> uploads, StateStatus publishStatus, PublishResult? published
});


$EventDraftCopyWith<$Res> get draft;$DraftLocationCopyWith<$Res>? get placeLocation;$StateStatusCopyWith<$Res> get publishStatus;

}
/// @nodoc
class _$EventEditorStateCopyWithImpl<$Res>
    implements $EventEditorStateCopyWith<$Res> {
  _$EventEditorStateCopyWithImpl(this._self, this._then);

  final EventEditorState _self;
  final $Res Function(EventEditorState) _then;

/// Create a copy of EventEditorState
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? phase = null,Object? draft = null,Object? categories = null,Object? categoriesFailed = null,Object? showAllIssues = null,Object? placeLocation = freezed,Object? uploads = null,Object? publishStatus = null,Object? published = freezed,}) {
  return _then(EventEditorState(
phase: null == phase ? _self.phase : phase // ignore: cast_nullable_to_non_nullable
as EventEditorPhase,draft: null == draft ? _self.draft : draft // ignore: cast_nullable_to_non_nullable
as EventDraft,categories: null == categories ? _self.categories : categories // ignore: cast_nullable_to_non_nullable
as List<CatalogCategory>,categoriesFailed: null == categoriesFailed ? _self.categoriesFailed : categoriesFailed // ignore: cast_nullable_to_non_nullable
as bool,showAllIssues: null == showAllIssues ? _self.showAllIssues : showAllIssues // ignore: cast_nullable_to_non_nullable
as bool,placeLocation: freezed == placeLocation ? _self.placeLocation : placeLocation // ignore: cast_nullable_to_non_nullable
as DraftLocation?,uploads: null == uploads ? _self.uploads : uploads // ignore: cast_nullable_to_non_nullable
as List<PhotoUpload>,publishStatus: null == publishStatus ? _self.publishStatus : publishStatus // ignore: cast_nullable_to_non_nullable
as StateStatus,published: freezed == published ? _self.published : published // ignore: cast_nullable_to_non_nullable
as PublishResult?,
  ));
}
/// Create a copy of EventEditorState
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$EventDraftCopyWith<$Res> get draft {
  
  return $EventDraftCopyWith<$Res>(_self.draft, (value) {
    return _then(_self.copyWith(draft: value));
  });
}/// Create a copy of EventEditorState
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$DraftLocationCopyWith<$Res>? get placeLocation {
    if (_self.placeLocation == null) {
    return null;
  }

  return $DraftLocationCopyWith<$Res>(_self.placeLocation!, (value) {
    return _then(_self.copyWith(placeLocation: value));
  });
}/// Create a copy of EventEditorState
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$StateStatusCopyWith<$Res> get publishStatus {
  
  return $StateStatusCopyWith<$Res>(_self.publishStatus, (value) {
    return _then(_self.copyWith(publishStatus: value));
  });
}
}



/// @nodoc


class _EventEditorState implements EventEditorState {
  const _EventEditorState({this.phase = EventEditorPhase.loading, this.draft = const EventDraft(),  List<CatalogCategory> categories = const <CatalogCategory>[], this.categoriesFailed = false, this.showAllIssues = false, this.placeLocation,  List<PhotoUpload> uploads = const <PhotoUpload>[], this.publishStatus = const StateStatus.initial(), this.published}): _categories = categories,_uploads = uploads;
  

@override@JsonKey() final  EventEditorPhase phase;
@override@JsonKey() final  EventDraft draft;
 final  List<CatalogCategory> _categories;
@override@JsonKey() List<CatalogCategory> get categories {
  if (_categories is EqualUnmodifiableListView) return _categories;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_categories);
}

@override@JsonKey() final  bool categoriesFailed;
/// Empty required fields show their errors too (after Publish).
@override@JsonKey() final  bool showAllIssues;
/// The place of "Create an event here", set on an empty form and on "New
/// event".
@override final  DraftLocation? placeLocation;
/// Photos uploading or refused, not yet part of the Draft.
 final  List<PhotoUpload> _uploads;
/// Photos uploading or refused, not yet part of the Draft.
@override@JsonKey() List<PhotoUpload> get uploads {
  if (_uploads is EqualUnmodifiableListView) return _uploads;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_uploads);
}

/// The publication in flight or its failure.
@override@JsonKey() final  StateStatus publishStatus;
/// Set once the server accepted the event.
@override final  PublishResult? published;

/// Create a copy of EventEditorState
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$EventEditorStateCopyWith<_EventEditorState> get copyWith => __$EventEditorStateCopyWithImpl<_EventEditorState>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _EventEditorState&&(identical(other.phase, phase) || other.phase == phase)&&(identical(other.draft, draft) || other.draft == draft)&&const DeepCollectionEquality().equals(other.categories, _categories)&&(identical(other.categoriesFailed, categoriesFailed) || other.categoriesFailed == categoriesFailed)&&(identical(other.showAllIssues, showAllIssues) || other.showAllIssues == showAllIssues)&&(identical(other.placeLocation, placeLocation) || other.placeLocation == placeLocation)&&const DeepCollectionEquality().equals(other.uploads, _uploads)&&(identical(other.publishStatus, publishStatus) || other.publishStatus == publishStatus)&&(identical(other.published, published) || other.published == published));
}


@override
int get hashCode {
    return Object.hash(runtimeType,phase,draft,const DeepCollectionEquality().hash(_categories),categoriesFailed,showAllIssues,placeLocation,const DeepCollectionEquality().hash(_uploads),publishStatus,published);
}

@override
String toString() {
    return 'EventEditorState(phase: $phase, draft: $draft, categories: $categories, categoriesFailed: $categoriesFailed, showAllIssues: $showAllIssues, placeLocation: $placeLocation, uploads: $uploads, publishStatus: $publishStatus, published: $published)';
}


}

/// @nodoc
abstract mixin class _$EventEditorStateCopyWith<$Res> implements $EventEditorStateCopyWith<$Res> {
  factory _$EventEditorStateCopyWith(_EventEditorState value, $Res Function(_EventEditorState) _then) = __$EventEditorStateCopyWithImpl;
@override @useResult
$Res call({
 EventEditorPhase phase, EventDraft draft, List<CatalogCategory> categories, bool categoriesFailed, bool showAllIssues, DraftLocation? placeLocation, List<PhotoUpload> uploads, StateStatus publishStatus, PublishResult? published
});


@override $EventDraftCopyWith<$Res> get draft;@override $DraftLocationCopyWith<$Res>? get placeLocation;@override $StateStatusCopyWith<$Res> get publishStatus;

}
/// @nodoc
class __$EventEditorStateCopyWithImpl<$Res>
    implements _$EventEditorStateCopyWith<$Res> {
  __$EventEditorStateCopyWithImpl(this._self, this._then);

  final _EventEditorState _self;
  final $Res Function(_EventEditorState) _then;

/// Create a copy of EventEditorState
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? phase = null,Object? draft = null,Object? categories = null,Object? categoriesFailed = null,Object? showAllIssues = null,Object? placeLocation = freezed,Object? uploads = null,Object? publishStatus = null,Object? published = freezed,}) {
  return _then(_EventEditorState(
phase: null == phase ? _self.phase : phase // ignore: cast_nullable_to_non_nullable
as EventEditorPhase,draft: null == draft ? _self.draft : draft // ignore: cast_nullable_to_non_nullable
as EventDraft,categories: null == categories ? _self._categories : categories // ignore: cast_nullable_to_non_nullable
as List<CatalogCategory>,categoriesFailed: null == categoriesFailed ? _self.categoriesFailed : categoriesFailed // ignore: cast_nullable_to_non_nullable
as bool,showAllIssues: null == showAllIssues ? _self.showAllIssues : showAllIssues // ignore: cast_nullable_to_non_nullable
as bool,placeLocation: freezed == placeLocation ? _self.placeLocation : placeLocation // ignore: cast_nullable_to_non_nullable
as DraftLocation?,uploads: null == uploads ? _self._uploads : uploads // ignore: cast_nullable_to_non_nullable
as List<PhotoUpload>,publishStatus: null == publishStatus ? _self.publishStatus : publishStatus // ignore: cast_nullable_to_non_nullable
as StateStatus,published: freezed == published ? _self.published : published // ignore: cast_nullable_to_non_nullable
as PublishResult?,
  ));
}

/// Create a copy of EventEditorState
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$EventDraftCopyWith<$Res> get draft {
  
  return $EventDraftCopyWith<$Res>(_self.draft, (value) {
    return _then(_self.copyWith(draft: value));
  });
}/// Create a copy of EventEditorState
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$DraftLocationCopyWith<$Res>? get placeLocation {
    if (_self.placeLocation == null) {
    return null;
  }

  return $DraftLocationCopyWith<$Res>(_self.placeLocation!, (value) {
    return _then(_self.copyWith(placeLocation: value));
  });
}/// Create a copy of EventEditorState
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$StateStatusCopyWith<$Res> get publishStatus {
  
  return $StateStatusCopyWith<$Res>(_self.publishStatus, (value) {
    return _then(_self.copyWith(publishStatus: value));
  });
}
}

// dart format on
