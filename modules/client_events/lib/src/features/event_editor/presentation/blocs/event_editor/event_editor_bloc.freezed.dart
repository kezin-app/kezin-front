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
  const _Started({required this.languageCode, this.placeId, this.duplicateOf});
  

 final  String languageCode;
/// The catalog place of "Create an event here".
 final  String? placeId;
/// Opens a copy of this own event as the new Draft (S6).
 final  String? duplicateOf;

/// Create a copy of EventEditorEvent
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$StartedCopyWith<_Started> get copyWith => __$StartedCopyWithImpl<_Started>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _Started&&(identical(other.languageCode, languageCode) || other.languageCode == languageCode)&&(identical(other.placeId, placeId) || other.placeId == placeId)&&(identical(other.duplicateOf, duplicateOf) || other.duplicateOf == duplicateOf));
}


@override
int get hashCode {
    return Object.hash(runtimeType,languageCode,placeId,duplicateOf);
}

@override
String toString() {
    return 'EventEditorEvent.started(languageCode: $languageCode, placeId: $placeId, duplicateOf: $duplicateOf)';
}


}

/// @nodoc
abstract mixin class _$StartedCopyWith<$Res> implements $EventEditorEventCopyWith<$Res> {
  factory _$StartedCopyWith(_Started value, $Res Function(_Started) _then) = __$StartedCopyWithImpl;
@useResult
$Res call({
 String languageCode, String? placeId, String? duplicateOf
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
@pragma('vm:prefer-inline') $Res call({Object? languageCode = null,Object? placeId = freezed,Object? duplicateOf = freezed,}) {
  return _then(_Started(
languageCode: null == languageCode ? _self.languageCode : languageCode // ignore: cast_nullable_to_non_nullable
as String,placeId: freezed == placeId ? _self.placeId : placeId // ignore: cast_nullable_to_non_nullable
as String?,duplicateOf: freezed == duplicateOf ? _self.duplicateOf : duplicateOf // ignore: cast_nullable_to_non_nullable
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
  const _Restarted({required this.languageCode});
  

 final  String languageCode;

/// Create a copy of EventEditorEvent
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$RestartedCopyWith<_Restarted> get copyWith => __$RestartedCopyWithImpl<_Restarted>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _Restarted&&(identical(other.languageCode, languageCode) || other.languageCode == languageCode));
}


@override
int get hashCode {
    return Object.hash(runtimeType,languageCode);
}

@override
String toString() {
    return 'EventEditorEvent.restarted(languageCode: $languageCode)';
}


}

/// @nodoc
abstract mixin class _$RestartedCopyWith<$Res> implements $EventEditorEventCopyWith<$Res> {
  factory _$RestartedCopyWith(_Restarted value, $Res Function(_Restarted) _then) = __$RestartedCopyWithImpl;
@useResult
$Res call({
 String languageCode
});




}
/// @nodoc
class __$RestartedCopyWithImpl<$Res>
    implements _$RestartedCopyWith<$Res> {
  __$RestartedCopyWithImpl(this._self, this._then);

  final _Restarted _self;
  final $Res Function(_Restarted) _then;

/// Create a copy of EventEditorEvent
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') $Res call({Object? languageCode = null,}) {
  return _then(_Restarted(
languageCode: null == languageCode ? _self.languageCode : languageCode // ignore: cast_nullable_to_non_nullable
as String,
  ));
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


class _BlockChecked implements EventEditorEvent {
  const _BlockChecked(this.block);
  

 final  EventEditorBlock block;

/// Create a copy of EventEditorEvent
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$BlockCheckedCopyWith<_BlockChecked> get copyWith => __$BlockCheckedCopyWithImpl<_BlockChecked>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _BlockChecked&&(identical(other.block, block) || other.block == block));
}


@override
int get hashCode {
    return Object.hash(runtimeType,block);
}

@override
String toString() {
    return 'EventEditorEvent.blockChecked(block: $block)';
}


}

/// @nodoc
abstract mixin class _$BlockCheckedCopyWith<$Res> implements $EventEditorEventCopyWith<$Res> {
  factory _$BlockCheckedCopyWith(_BlockChecked value, $Res Function(_BlockChecked) _then) = __$BlockCheckedCopyWithImpl;
@useResult
$Res call({
 EventEditorBlock block
});




}
/// @nodoc
class __$BlockCheckedCopyWithImpl<$Res>
    implements _$BlockCheckedCopyWith<$Res> {
  __$BlockCheckedCopyWithImpl(this._self, this._then);

  final _BlockChecked _self;
  final $Res Function(_BlockChecked) _then;

/// Create a copy of EventEditorEvent
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') $Res call({Object? block = null,}) {
  return _then(_BlockChecked(
null == block ? _self.block : block // ignore: cast_nullable_to_non_nullable
as EventEditorBlock,
  ));
}


}

/// @nodoc


class _PhotosRequested implements EventEditorEvent {
  const _PhotosRequested(this.source, {this.explained = false});
  

 final  PhotoSource source;
@JsonKey() final  bool explained;

/// Create a copy of EventEditorEvent
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$PhotosRequestedCopyWith<_PhotosRequested> get copyWith => __$PhotosRequestedCopyWithImpl<_PhotosRequested>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _PhotosRequested&&(identical(other.source, source) || other.source == source)&&(identical(other.explained, explained) || other.explained == explained));
}


@override
int get hashCode {
    return Object.hash(runtimeType,source,explained);
}

@override
String toString() {
    return 'EventEditorEvent.photosRequested(source: $source, explained: $explained)';
}


}

/// @nodoc
abstract mixin class _$PhotosRequestedCopyWith<$Res> implements $EventEditorEventCopyWith<$Res> {
  factory _$PhotosRequestedCopyWith(_PhotosRequested value, $Res Function(_PhotosRequested) _then) = __$PhotosRequestedCopyWithImpl;
@useResult
$Res call({
 PhotoSource source, bool explained
});




}
/// @nodoc
class __$PhotosRequestedCopyWithImpl<$Res>
    implements _$PhotosRequestedCopyWith<$Res> {
  __$PhotosRequestedCopyWithImpl(this._self, this._then);

  final _PhotosRequested _self;
  final $Res Function(_PhotosRequested) _then;

/// Create a copy of EventEditorEvent
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') $Res call({Object? source = null,Object? explained = null,}) {
  return _then(_PhotosRequested(
null == source ? _self.source : source // ignore: cast_nullable_to_non_nullable
as PhotoSource,explained: null == explained ? _self.explained : explained // ignore: cast_nullable_to_non_nullable
as bool,
  ));
}


}

/// @nodoc


class _PhotoAccessPromptClosed implements EventEditorEvent {
  const _PhotoAccessPromptClosed();
  






@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _PhotoAccessPromptClosed);
}


@override
int get hashCode => runtimeType.hashCode;

@override
String toString() {
    return 'EventEditorEvent.photoAccessPromptClosed()';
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


class _UploadRetried implements EventEditorEvent {
  const _UploadRetried(this.localId);
  

 final  String localId;

/// Create a copy of EventEditorEvent
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$UploadRetriedCopyWith<_UploadRetried> get copyWith => __$UploadRetriedCopyWithImpl<_UploadRetried>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _UploadRetried&&(identical(other.localId, localId) || other.localId == localId));
}


@override
int get hashCode {
    return Object.hash(runtimeType,localId);
}

@override
String toString() {
    return 'EventEditorEvent.uploadRetried(localId: $localId)';
}


}

/// @nodoc
abstract mixin class _$UploadRetriedCopyWith<$Res> implements $EventEditorEventCopyWith<$Res> {
  factory _$UploadRetriedCopyWith(_UploadRetried value, $Res Function(_UploadRetried) _then) = __$UploadRetriedCopyWithImpl;
@useResult
$Res call({
 String localId
});




}
/// @nodoc
class __$UploadRetriedCopyWithImpl<$Res>
    implements _$UploadRetriedCopyWith<$Res> {
  __$UploadRetriedCopyWithImpl(this._self, this._then);

  final _UploadRetried _self;
  final $Res Function(_UploadRetried) _then;

/// Create a copy of EventEditorEvent
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') $Res call({Object? localId = null,}) {
  return _then(_UploadRetried(
null == localId ? _self.localId : localId // ignore: cast_nullable_to_non_nullable
as String,
  ));
}


}

/// @nodoc


class _UploadRemoved implements EventEditorEvent {
  const _UploadRemoved(this.localId);
  

 final  String localId;

/// Create a copy of EventEditorEvent
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$UploadRemovedCopyWith<_UploadRemoved> get copyWith => __$UploadRemovedCopyWithImpl<_UploadRemoved>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _UploadRemoved&&(identical(other.localId, localId) || other.localId == localId));
}


@override
int get hashCode {
    return Object.hash(runtimeType,localId);
}

@override
String toString() {
    return 'EventEditorEvent.uploadRemoved(localId: $localId)';
}


}

/// @nodoc
abstract mixin class _$UploadRemovedCopyWith<$Res> implements $EventEditorEventCopyWith<$Res> {
  factory _$UploadRemovedCopyWith(_UploadRemoved value, $Res Function(_UploadRemoved) _then) = __$UploadRemovedCopyWithImpl;
@useResult
$Res call({
 String localId
});




}
/// @nodoc
class __$UploadRemovedCopyWithImpl<$Res>
    implements _$UploadRemovedCopyWith<$Res> {
  __$UploadRemovedCopyWithImpl(this._self, this._then);

  final _UploadRemoved _self;
  final $Res Function(_UploadRemoved) _then;

/// Create a copy of EventEditorEvent
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') $Res call({Object? localId = null,}) {
  return _then(_UploadRemoved(
null == localId ? _self.localId : localId // ignore: cast_nullable_to_non_nullable
as String,
  ));
}


}

/// @nodoc


class _PhotoAccessNoticeClosed implements EventEditorEvent {
  const _PhotoAccessNoticeClosed();
  






@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _PhotoAccessNoticeClosed);
}


@override
int get hashCode => runtimeType.hashCode;

@override
String toString() {
    return 'EventEditorEvent.photoAccessNoticeClosed()';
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


class _SaveRequested implements EventEditorEvent {
  const _SaveRequested();
  






@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _SaveRequested);
}


@override
int get hashCode => runtimeType.hashCode;

@override
String toString() {
    return 'EventEditorEvent.saveRequested()';
}


}




/// @nodoc


class _SaveConfirmed implements EventEditorEvent {
  const _SaveConfirmed();
  






@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _SaveConfirmed);
}


@override
int get hashCode => runtimeType.hashCode;

@override
String toString() {
    return 'EventEditorEvent.saveConfirmed()';
}


}




/// @nodoc


class _SaveDismissed implements EventEditorEvent {
  const _SaveDismissed();
  






@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _SaveDismissed);
}


@override
int get hashCode => runtimeType.hashCode;

@override
String toString() {
    return 'EventEditorEvent.saveDismissed()';
}


}




/// @nodoc


class _LanguageChanged implements EventEditorEvent {
  const _LanguageChanged({required this.languageCode});
  

 final  String languageCode;

/// Create a copy of EventEditorEvent
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$LanguageChangedCopyWith<_LanguageChanged> get copyWith => __$LanguageChangedCopyWithImpl<_LanguageChanged>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _LanguageChanged&&(identical(other.languageCode, languageCode) || other.languageCode == languageCode));
}


@override
int get hashCode {
    return Object.hash(runtimeType,languageCode);
}

@override
String toString() {
    return 'EventEditorEvent.languageChanged(languageCode: $languageCode)';
}


}

/// @nodoc
abstract mixin class _$LanguageChangedCopyWith<$Res> implements $EventEditorEventCopyWith<$Res> {
  factory _$LanguageChangedCopyWith(_LanguageChanged value, $Res Function(_LanguageChanged) _then) = __$LanguageChangedCopyWithImpl;
@useResult
$Res call({
 String languageCode
});




}
/// @nodoc
class __$LanguageChangedCopyWithImpl<$Res>
    implements _$LanguageChangedCopyWith<$Res> {
  __$LanguageChangedCopyWithImpl(this._self, this._then);

  final _LanguageChanged _self;
  final $Res Function(_LanguageChanged) _then;

/// Create a copy of EventEditorEvent
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') $Res call({Object? languageCode = null,}) {
  return _then(_LanguageChanged(
languageCode: null == languageCode ? _self.languageCode : languageCode // ignore: cast_nullable_to_non_nullable
as String,
  ));
}


}

/// @nodoc


class _ConnectionRetried implements EventEditorEvent {
  const _ConnectionRetried({required this.languageCode});
  

 final  String languageCode;

/// Create a copy of EventEditorEvent
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$ConnectionRetriedCopyWith<_ConnectionRetried> get copyWith => __$ConnectionRetriedCopyWithImpl<_ConnectionRetried>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _ConnectionRetried&&(identical(other.languageCode, languageCode) || other.languageCode == languageCode));
}


@override
int get hashCode {
    return Object.hash(runtimeType,languageCode);
}

@override
String toString() {
    return 'EventEditorEvent.connectionRetried(languageCode: $languageCode)';
}


}

/// @nodoc
abstract mixin class _$ConnectionRetriedCopyWith<$Res> implements $EventEditorEventCopyWith<$Res> {
  factory _$ConnectionRetriedCopyWith(_ConnectionRetried value, $Res Function(_ConnectionRetried) _then) = __$ConnectionRetriedCopyWithImpl;
@useResult
$Res call({
 String languageCode
});




}
/// @nodoc
class __$ConnectionRetriedCopyWithImpl<$Res>
    implements _$ConnectionRetriedCopyWith<$Res> {
  __$ConnectionRetriedCopyWithImpl(this._self, this._then);

  final _ConnectionRetried _self;
  final $Res Function(_ConnectionRetried) _then;

/// Create a copy of EventEditorEvent
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') $Res call({Object? languageCode = null,}) {
  return _then(_ConnectionRetried(
languageCode: null == languageCode ? _self.languageCode : languageCode // ignore: cast_nullable_to_non_nullable
as String,
  ));
}


}

/// @nodoc
mixin _$EventEditorState {

 EventEditorPhase get phase; EventDraft get draft;/// What the rules say about [draft].
 EventDraftReview get review;/// The Draft kept on the device while it is offered.
 EventDraft? get keptDraft; List<CatalogCategory> get categories; bool get categoriesFailed;/// The Organizer row: the signed-in user; null when it cannot be read.
 EventOrganizerInfo? get author;/// Every empty required value shows its error (after Publish or Save).
 bool get showAllIssues;/// The blocks whose sheet was closed with «Готово»: their empty required
/// values show their errors.
 Set<EventEditorBlock> get checkedBlocks;/// The place of "Create an event here", kept for "New event".
 DraftLocation? get placeLocation;/// The Draft kept on the device was just restored (A18).
 bool get draftRestored;/// The editor opened on a copy of an event (S6).
 bool get duplicated;/// Photos uploading or refused, not yet part of the Draft.
 List<PhotoUpload> get uploads;/// The source whose access is being explained before its first use.
 PhotoSource? get photoAccessPrompt;/// The device refused the camera or the gallery.
 PhotoSource? get photoAccessDenied;/// The network is away (A21): publishing waits.
 bool get offline; bool get checkingConnection;/// The text matched a stop word (rule P19, S5.2); cleared once the title
/// or the description changes.
 bool get contentProhibited;/// The publication in flight or its failure.
 StateStatus get publishStatus;/// Set once the server accepted the event.
 PublishResult? get published;/// Editing a published event: the values when it opened (to tell what
/// changed), its city, the people who joined, what Save must confirm,
/// the save in flight and its answer.
 EventDraft? get original; String? get editCityId; EventSaveCheck? get saveCheck; StateStatus get saveStatus; EventUpdateResult? get saved; Failure? get loadFailure;/// A retry after [loadFailure] runs: the error stays on screen and its
/// Retry button shows its loading state.
 bool get retrying;
/// Create a copy of EventEditorState
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$EventEditorStateCopyWith<EventEditorState> get copyWith => _$EventEditorStateCopyWithImpl<EventEditorState>(this as EventEditorState, _$identity);



@override
bool operator ==(Object other) {
  final _this = this as EventEditorState;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is EventEditorState&&(identical(other.phase, _this.phase) || other.phase == _this.phase)&&(identical(other.draft, _this.draft) || other.draft == _this.draft)&&(identical(other.review, _this.review) || other.review == _this.review)&&(identical(other.keptDraft, _this.keptDraft) || other.keptDraft == _this.keptDraft)&&const DeepCollectionEquality().equals(other.categories, _this.categories)&&(identical(other.categoriesFailed, _this.categoriesFailed) || other.categoriesFailed == _this.categoriesFailed)&&(identical(other.author, _this.author) || other.author == _this.author)&&(identical(other.showAllIssues, _this.showAllIssues) || other.showAllIssues == _this.showAllIssues)&&const DeepCollectionEquality().equals(other.checkedBlocks, _this.checkedBlocks)&&(identical(other.placeLocation, _this.placeLocation) || other.placeLocation == _this.placeLocation)&&(identical(other.draftRestored, _this.draftRestored) || other.draftRestored == _this.draftRestored)&&(identical(other.duplicated, _this.duplicated) || other.duplicated == _this.duplicated)&&const DeepCollectionEquality().equals(other.uploads, _this.uploads)&&(identical(other.photoAccessPrompt, _this.photoAccessPrompt) || other.photoAccessPrompt == _this.photoAccessPrompt)&&(identical(other.photoAccessDenied, _this.photoAccessDenied) || other.photoAccessDenied == _this.photoAccessDenied)&&(identical(other.offline, _this.offline) || other.offline == _this.offline)&&(identical(other.checkingConnection, _this.checkingConnection) || other.checkingConnection == _this.checkingConnection)&&(identical(other.contentProhibited, _this.contentProhibited) || other.contentProhibited == _this.contentProhibited)&&(identical(other.publishStatus, _this.publishStatus) || other.publishStatus == _this.publishStatus)&&(identical(other.published, _this.published) || other.published == _this.published)&&(identical(other.original, _this.original) || other.original == _this.original)&&(identical(other.editCityId, _this.editCityId) || other.editCityId == _this.editCityId)&&(identical(other.saveCheck, _this.saveCheck) || other.saveCheck == _this.saveCheck)&&(identical(other.saveStatus, _this.saveStatus) || other.saveStatus == _this.saveStatus)&&(identical(other.saved, _this.saved) || other.saved == _this.saved)&&(identical(other.loadFailure, _this.loadFailure) || other.loadFailure == _this.loadFailure)&&(identical(other.retrying, _this.retrying) || other.retrying == _this.retrying));
}


@override
int get hashCode {
  final _this = this as EventEditorState;
  return Object.hashAll([runtimeType,_this.phase,_this.draft,_this.review,_this.keptDraft,const DeepCollectionEquality().hash(_this.categories),_this.categoriesFailed,_this.author,_this.showAllIssues,const DeepCollectionEquality().hash(_this.checkedBlocks),_this.placeLocation,_this.draftRestored,_this.duplicated,const DeepCollectionEquality().hash(_this.uploads),_this.photoAccessPrompt,_this.photoAccessDenied,_this.offline,_this.checkingConnection,_this.contentProhibited,_this.publishStatus,_this.published,_this.original,_this.editCityId,_this.saveCheck,_this.saveStatus,_this.saved,_this.loadFailure,_this.retrying]);
}

@override
String toString() {
  final _this = this as EventEditorState;
  return 'EventEditorState(phase: ${_this.phase}, draft: ${_this.draft}, review: ${_this.review}, keptDraft: ${_this.keptDraft}, categories: ${_this.categories}, categoriesFailed: ${_this.categoriesFailed}, author: ${_this.author}, showAllIssues: ${_this.showAllIssues}, checkedBlocks: ${_this.checkedBlocks}, placeLocation: ${_this.placeLocation}, draftRestored: ${_this.draftRestored}, duplicated: ${_this.duplicated}, uploads: ${_this.uploads}, photoAccessPrompt: ${_this.photoAccessPrompt}, photoAccessDenied: ${_this.photoAccessDenied}, offline: ${_this.offline}, checkingConnection: ${_this.checkingConnection}, contentProhibited: ${_this.contentProhibited}, publishStatus: ${_this.publishStatus}, published: ${_this.published}, original: ${_this.original}, editCityId: ${_this.editCityId}, saveCheck: ${_this.saveCheck}, saveStatus: ${_this.saveStatus}, saved: ${_this.saved}, loadFailure: ${_this.loadFailure}, retrying: ${_this.retrying})';
}


}

/// @nodoc
abstract mixin class $EventEditorStateCopyWith<$Res>  {
  factory $EventEditorStateCopyWith(EventEditorState value, $Res Function(EventEditorState) _then) = _$EventEditorStateCopyWithImpl;
@useResult
$Res call({
 EventEditorPhase phase, EventDraft draft, EventDraftReview review, EventDraft? keptDraft, List<CatalogCategory> categories, bool categoriesFailed, EventOrganizerInfo? author, bool showAllIssues, Set<EventEditorBlock> checkedBlocks, DraftLocation? placeLocation, bool draftRestored, bool duplicated, List<PhotoUpload> uploads, PhotoSource? photoAccessPrompt, PhotoSource? photoAccessDenied, bool offline, bool checkingConnection, bool contentProhibited, StateStatus publishStatus, PublishResult? published, EventDraft? original, String? editCityId, EventSaveCheck? saveCheck, StateStatus saveStatus, EventUpdateResult? saved, Failure? loadFailure, bool retrying
});


$EventDraftCopyWith<$Res> get draft;$EventDraftCopyWith<$Res>? get keptDraft;$DraftLocationCopyWith<$Res>? get placeLocation;$StateStatusCopyWith<$Res> get publishStatus;$EventDraftCopyWith<$Res>? get original;$StateStatusCopyWith<$Res> get saveStatus;

}
/// @nodoc
class _$EventEditorStateCopyWithImpl<$Res>
    implements $EventEditorStateCopyWith<$Res> {
  _$EventEditorStateCopyWithImpl(this._self, this._then);

  final EventEditorState _self;
  final $Res Function(EventEditorState) _then;

/// Create a copy of EventEditorState
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? phase = null,Object? draft = null,Object? review = null,Object? keptDraft = freezed,Object? categories = null,Object? categoriesFailed = null,Object? author = freezed,Object? showAllIssues = null,Object? checkedBlocks = null,Object? placeLocation = freezed,Object? draftRestored = null,Object? duplicated = null,Object? uploads = null,Object? photoAccessPrompt = freezed,Object? photoAccessDenied = freezed,Object? offline = null,Object? checkingConnection = null,Object? contentProhibited = null,Object? publishStatus = null,Object? published = freezed,Object? original = freezed,Object? editCityId = freezed,Object? saveCheck = freezed,Object? saveStatus = null,Object? saved = freezed,Object? loadFailure = freezed,Object? retrying = null,}) {
  return _then(EventEditorState(
phase: null == phase ? _self.phase : phase // ignore: cast_nullable_to_non_nullable
as EventEditorPhase,draft: null == draft ? _self.draft : draft // ignore: cast_nullable_to_non_nullable
as EventDraft,review: null == review ? _self.review : review // ignore: cast_nullable_to_non_nullable
as EventDraftReview,keptDraft: freezed == keptDraft ? _self.keptDraft : keptDraft // ignore: cast_nullable_to_non_nullable
as EventDraft?,categories: null == categories ? _self.categories : categories // ignore: cast_nullable_to_non_nullable
as List<CatalogCategory>,categoriesFailed: null == categoriesFailed ? _self.categoriesFailed : categoriesFailed // ignore: cast_nullable_to_non_nullable
as bool,author: freezed == author ? _self.author : author // ignore: cast_nullable_to_non_nullable
as EventOrganizerInfo?,showAllIssues: null == showAllIssues ? _self.showAllIssues : showAllIssues // ignore: cast_nullable_to_non_nullable
as bool,checkedBlocks: null == checkedBlocks ? _self.checkedBlocks : checkedBlocks // ignore: cast_nullable_to_non_nullable
as Set<EventEditorBlock>,placeLocation: freezed == placeLocation ? _self.placeLocation : placeLocation // ignore: cast_nullable_to_non_nullable
as DraftLocation?,draftRestored: null == draftRestored ? _self.draftRestored : draftRestored // ignore: cast_nullable_to_non_nullable
as bool,duplicated: null == duplicated ? _self.duplicated : duplicated // ignore: cast_nullable_to_non_nullable
as bool,uploads: null == uploads ? _self.uploads : uploads // ignore: cast_nullable_to_non_nullable
as List<PhotoUpload>,photoAccessPrompt: freezed == photoAccessPrompt ? _self.photoAccessPrompt : photoAccessPrompt // ignore: cast_nullable_to_non_nullable
as PhotoSource?,photoAccessDenied: freezed == photoAccessDenied ? _self.photoAccessDenied : photoAccessDenied // ignore: cast_nullable_to_non_nullable
as PhotoSource?,offline: null == offline ? _self.offline : offline // ignore: cast_nullable_to_non_nullable
as bool,checkingConnection: null == checkingConnection ? _self.checkingConnection : checkingConnection // ignore: cast_nullable_to_non_nullable
as bool,contentProhibited: null == contentProhibited ? _self.contentProhibited : contentProhibited // ignore: cast_nullable_to_non_nullable
as bool,publishStatus: null == publishStatus ? _self.publishStatus : publishStatus // ignore: cast_nullable_to_non_nullable
as StateStatus,published: freezed == published ? _self.published : published // ignore: cast_nullable_to_non_nullable
as PublishResult?,original: freezed == original ? _self.original : original // ignore: cast_nullable_to_non_nullable
as EventDraft?,editCityId: freezed == editCityId ? _self.editCityId : editCityId // ignore: cast_nullable_to_non_nullable
as String?,saveCheck: freezed == saveCheck ? _self.saveCheck : saveCheck // ignore: cast_nullable_to_non_nullable
as EventSaveCheck?,saveStatus: null == saveStatus ? _self.saveStatus : saveStatus // ignore: cast_nullable_to_non_nullable
as StateStatus,saved: freezed == saved ? _self.saved : saved // ignore: cast_nullable_to_non_nullable
as EventUpdateResult?,loadFailure: freezed == loadFailure ? _self.loadFailure : loadFailure // ignore: cast_nullable_to_non_nullable
as Failure?,retrying: null == retrying ? _self.retrying : retrying // ignore: cast_nullable_to_non_nullable
as bool,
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
$EventDraftCopyWith<$Res>? get keptDraft {
    if (_self.keptDraft == null) {
    return null;
  }

  return $EventDraftCopyWith<$Res>(_self.keptDraft!, (value) {
    return _then(_self.copyWith(keptDraft: value));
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
}/// Create a copy of EventEditorState
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$EventDraftCopyWith<$Res>? get original {
    if (_self.original == null) {
    return null;
  }

  return $EventDraftCopyWith<$Res>(_self.original!, (value) {
    return _then(_self.copyWith(original: value));
  });
}/// Create a copy of EventEditorState
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$StateStatusCopyWith<$Res> get saveStatus {
  
  return $StateStatusCopyWith<$Res>(_self.saveStatus, (value) {
    return _then(_self.copyWith(saveStatus: value));
  });
}
}



/// @nodoc


class _EventEditorState extends EventEditorState {
  const _EventEditorState({this.phase = EventEditorPhase.loading, this.draft = const EventDraft(), this.review = const EventDraftReview(), this.keptDraft,  List<CatalogCategory> categories = const <CatalogCategory>[], this.categoriesFailed = false, this.author, this.showAllIssues = false,  Set<EventEditorBlock> checkedBlocks = const <EventEditorBlock>{}, this.placeLocation, this.draftRestored = false, this.duplicated = false,  List<PhotoUpload> uploads = const <PhotoUpload>[], this.photoAccessPrompt, this.photoAccessDenied, this.offline = false, this.checkingConnection = false, this.contentProhibited = false, this.publishStatus = const StateStatus.initial(), this.published, this.original, this.editCityId, this.saveCheck, this.saveStatus = const StateStatus.initial(), this.saved, this.loadFailure, this.retrying = false}): _categories = categories,_checkedBlocks = checkedBlocks,_uploads = uploads,super._();
  

@override@JsonKey() final  EventEditorPhase phase;
@override@JsonKey() final  EventDraft draft;
/// What the rules say about [draft].
@override@JsonKey() final  EventDraftReview review;
/// The Draft kept on the device while it is offered.
@override final  EventDraft? keptDraft;
 final  List<CatalogCategory> _categories;
@override@JsonKey() List<CatalogCategory> get categories {
  if (_categories is EqualUnmodifiableListView) return _categories;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_categories);
}

@override@JsonKey() final  bool categoriesFailed;
/// The Organizer row: the signed-in user; null when it cannot be read.
@override final  EventOrganizerInfo? author;
/// Every empty required value shows its error (after Publish or Save).
@override@JsonKey() final  bool showAllIssues;
/// The blocks whose sheet was closed with «Готово»: their empty required
/// values show their errors.
 final  Set<EventEditorBlock> _checkedBlocks;
/// The blocks whose sheet was closed with «Готово»: their empty required
/// values show their errors.
@override@JsonKey() Set<EventEditorBlock> get checkedBlocks {
  if (_checkedBlocks is EqualUnmodifiableSetView) return _checkedBlocks;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableSetView(_checkedBlocks);
}

/// The place of "Create an event here", kept for "New event".
@override final  DraftLocation? placeLocation;
/// The Draft kept on the device was just restored (A18).
@override@JsonKey() final  bool draftRestored;
/// The editor opened on a copy of an event (S6).
@override@JsonKey() final  bool duplicated;
/// Photos uploading or refused, not yet part of the Draft.
 final  List<PhotoUpload> _uploads;
/// Photos uploading or refused, not yet part of the Draft.
@override@JsonKey() List<PhotoUpload> get uploads {
  if (_uploads is EqualUnmodifiableListView) return _uploads;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_uploads);
}

/// The source whose access is being explained before its first use.
@override final  PhotoSource? photoAccessPrompt;
/// The device refused the camera or the gallery.
@override final  PhotoSource? photoAccessDenied;
/// The network is away (A21): publishing waits.
@override@JsonKey() final  bool offline;
@override@JsonKey() final  bool checkingConnection;
/// The text matched a stop word (rule P19, S5.2); cleared once the title
/// or the description changes.
@override@JsonKey() final  bool contentProhibited;
/// The publication in flight or its failure.
@override@JsonKey() final  StateStatus publishStatus;
/// Set once the server accepted the event.
@override final  PublishResult? published;
/// Editing a published event: the values when it opened (to tell what
/// changed), its city, the people who joined, what Save must confirm,
/// the save in flight and its answer.
@override final  EventDraft? original;
@override final  String? editCityId;
@override final  EventSaveCheck? saveCheck;
@override@JsonKey() final  StateStatus saveStatus;
@override final  EventUpdateResult? saved;
@override final  Failure? loadFailure;
/// A retry after [loadFailure] runs: the error stays on screen and its
/// Retry button shows its loading state.
@override@JsonKey() final  bool retrying;

/// Create a copy of EventEditorState
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$EventEditorStateCopyWith<_EventEditorState> get copyWith => __$EventEditorStateCopyWithImpl<_EventEditorState>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _EventEditorState&&(identical(other.phase, phase) || other.phase == phase)&&(identical(other.draft, draft) || other.draft == draft)&&(identical(other.review, review) || other.review == review)&&(identical(other.keptDraft, keptDraft) || other.keptDraft == keptDraft)&&const DeepCollectionEquality().equals(other.categories, _categories)&&(identical(other.categoriesFailed, categoriesFailed) || other.categoriesFailed == categoriesFailed)&&(identical(other.author, author) || other.author == author)&&(identical(other.showAllIssues, showAllIssues) || other.showAllIssues == showAllIssues)&&const DeepCollectionEquality().equals(other.checkedBlocks, _checkedBlocks)&&(identical(other.placeLocation, placeLocation) || other.placeLocation == placeLocation)&&(identical(other.draftRestored, draftRestored) || other.draftRestored == draftRestored)&&(identical(other.duplicated, duplicated) || other.duplicated == duplicated)&&const DeepCollectionEquality().equals(other.uploads, _uploads)&&(identical(other.photoAccessPrompt, photoAccessPrompt) || other.photoAccessPrompt == photoAccessPrompt)&&(identical(other.photoAccessDenied, photoAccessDenied) || other.photoAccessDenied == photoAccessDenied)&&(identical(other.offline, offline) || other.offline == offline)&&(identical(other.checkingConnection, checkingConnection) || other.checkingConnection == checkingConnection)&&(identical(other.contentProhibited, contentProhibited) || other.contentProhibited == contentProhibited)&&(identical(other.publishStatus, publishStatus) || other.publishStatus == publishStatus)&&(identical(other.published, published) || other.published == published)&&(identical(other.original, original) || other.original == original)&&(identical(other.editCityId, editCityId) || other.editCityId == editCityId)&&(identical(other.saveCheck, saveCheck) || other.saveCheck == saveCheck)&&(identical(other.saveStatus, saveStatus) || other.saveStatus == saveStatus)&&(identical(other.saved, saved) || other.saved == saved)&&(identical(other.loadFailure, loadFailure) || other.loadFailure == loadFailure)&&(identical(other.retrying, retrying) || other.retrying == retrying));
}


@override
int get hashCode {
    return Object.hashAll([runtimeType,phase,draft,review,keptDraft,const DeepCollectionEquality().hash(_categories),categoriesFailed,author,showAllIssues,const DeepCollectionEquality().hash(_checkedBlocks),placeLocation,draftRestored,duplicated,const DeepCollectionEquality().hash(_uploads),photoAccessPrompt,photoAccessDenied,offline,checkingConnection,contentProhibited,publishStatus,published,original,editCityId,saveCheck,saveStatus,saved,loadFailure,retrying]);
}

@override
String toString() {
    return 'EventEditorState(phase: $phase, draft: $draft, review: $review, keptDraft: $keptDraft, categories: $categories, categoriesFailed: $categoriesFailed, author: $author, showAllIssues: $showAllIssues, checkedBlocks: $checkedBlocks, placeLocation: $placeLocation, draftRestored: $draftRestored, duplicated: $duplicated, uploads: $uploads, photoAccessPrompt: $photoAccessPrompt, photoAccessDenied: $photoAccessDenied, offline: $offline, checkingConnection: $checkingConnection, contentProhibited: $contentProhibited, publishStatus: $publishStatus, published: $published, original: $original, editCityId: $editCityId, saveCheck: $saveCheck, saveStatus: $saveStatus, saved: $saved, loadFailure: $loadFailure, retrying: $retrying)';
}


}

/// @nodoc
abstract mixin class _$EventEditorStateCopyWith<$Res> implements $EventEditorStateCopyWith<$Res> {
  factory _$EventEditorStateCopyWith(_EventEditorState value, $Res Function(_EventEditorState) _then) = __$EventEditorStateCopyWithImpl;
@override @useResult
$Res call({
 EventEditorPhase phase, EventDraft draft, EventDraftReview review, EventDraft? keptDraft, List<CatalogCategory> categories, bool categoriesFailed, EventOrganizerInfo? author, bool showAllIssues, Set<EventEditorBlock> checkedBlocks, DraftLocation? placeLocation, bool draftRestored, bool duplicated, List<PhotoUpload> uploads, PhotoSource? photoAccessPrompt, PhotoSource? photoAccessDenied, bool offline, bool checkingConnection, bool contentProhibited, StateStatus publishStatus, PublishResult? published, EventDraft? original, String? editCityId, EventSaveCheck? saveCheck, StateStatus saveStatus, EventUpdateResult? saved, Failure? loadFailure, bool retrying
});


@override $EventDraftCopyWith<$Res> get draft;@override $EventDraftCopyWith<$Res>? get keptDraft;@override $DraftLocationCopyWith<$Res>? get placeLocation;@override $StateStatusCopyWith<$Res> get publishStatus;@override $EventDraftCopyWith<$Res>? get original;@override $StateStatusCopyWith<$Res> get saveStatus;

}
/// @nodoc
class __$EventEditorStateCopyWithImpl<$Res>
    implements _$EventEditorStateCopyWith<$Res> {
  __$EventEditorStateCopyWithImpl(this._self, this._then);

  final _EventEditorState _self;
  final $Res Function(_EventEditorState) _then;

/// Create a copy of EventEditorState
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? phase = null,Object? draft = null,Object? review = null,Object? keptDraft = freezed,Object? categories = null,Object? categoriesFailed = null,Object? author = freezed,Object? showAllIssues = null,Object? checkedBlocks = null,Object? placeLocation = freezed,Object? draftRestored = null,Object? duplicated = null,Object? uploads = null,Object? photoAccessPrompt = freezed,Object? photoAccessDenied = freezed,Object? offline = null,Object? checkingConnection = null,Object? contentProhibited = null,Object? publishStatus = null,Object? published = freezed,Object? original = freezed,Object? editCityId = freezed,Object? saveCheck = freezed,Object? saveStatus = null,Object? saved = freezed,Object? loadFailure = freezed,Object? retrying = null,}) {
  return _then(_EventEditorState(
phase: null == phase ? _self.phase : phase // ignore: cast_nullable_to_non_nullable
as EventEditorPhase,draft: null == draft ? _self.draft : draft // ignore: cast_nullable_to_non_nullable
as EventDraft,review: null == review ? _self.review : review // ignore: cast_nullable_to_non_nullable
as EventDraftReview,keptDraft: freezed == keptDraft ? _self.keptDraft : keptDraft // ignore: cast_nullable_to_non_nullable
as EventDraft?,categories: null == categories ? _self._categories : categories // ignore: cast_nullable_to_non_nullable
as List<CatalogCategory>,categoriesFailed: null == categoriesFailed ? _self.categoriesFailed : categoriesFailed // ignore: cast_nullable_to_non_nullable
as bool,author: freezed == author ? _self.author : author // ignore: cast_nullable_to_non_nullable
as EventOrganizerInfo?,showAllIssues: null == showAllIssues ? _self.showAllIssues : showAllIssues // ignore: cast_nullable_to_non_nullable
as bool,checkedBlocks: null == checkedBlocks ? _self._checkedBlocks : checkedBlocks // ignore: cast_nullable_to_non_nullable
as Set<EventEditorBlock>,placeLocation: freezed == placeLocation ? _self.placeLocation : placeLocation // ignore: cast_nullable_to_non_nullable
as DraftLocation?,draftRestored: null == draftRestored ? _self.draftRestored : draftRestored // ignore: cast_nullable_to_non_nullable
as bool,duplicated: null == duplicated ? _self.duplicated : duplicated // ignore: cast_nullable_to_non_nullable
as bool,uploads: null == uploads ? _self._uploads : uploads // ignore: cast_nullable_to_non_nullable
as List<PhotoUpload>,photoAccessPrompt: freezed == photoAccessPrompt ? _self.photoAccessPrompt : photoAccessPrompt // ignore: cast_nullable_to_non_nullable
as PhotoSource?,photoAccessDenied: freezed == photoAccessDenied ? _self.photoAccessDenied : photoAccessDenied // ignore: cast_nullable_to_non_nullable
as PhotoSource?,offline: null == offline ? _self.offline : offline // ignore: cast_nullable_to_non_nullable
as bool,checkingConnection: null == checkingConnection ? _self.checkingConnection : checkingConnection // ignore: cast_nullable_to_non_nullable
as bool,contentProhibited: null == contentProhibited ? _self.contentProhibited : contentProhibited // ignore: cast_nullable_to_non_nullable
as bool,publishStatus: null == publishStatus ? _self.publishStatus : publishStatus // ignore: cast_nullable_to_non_nullable
as StateStatus,published: freezed == published ? _self.published : published // ignore: cast_nullable_to_non_nullable
as PublishResult?,original: freezed == original ? _self.original : original // ignore: cast_nullable_to_non_nullable
as EventDraft?,editCityId: freezed == editCityId ? _self.editCityId : editCityId // ignore: cast_nullable_to_non_nullable
as String?,saveCheck: freezed == saveCheck ? _self.saveCheck : saveCheck // ignore: cast_nullable_to_non_nullable
as EventSaveCheck?,saveStatus: null == saveStatus ? _self.saveStatus : saveStatus // ignore: cast_nullable_to_non_nullable
as StateStatus,saved: freezed == saved ? _self.saved : saved // ignore: cast_nullable_to_non_nullable
as EventUpdateResult?,loadFailure: freezed == loadFailure ? _self.loadFailure : loadFailure // ignore: cast_nullable_to_non_nullable
as Failure?,retrying: null == retrying ? _self.retrying : retrying // ignore: cast_nullable_to_non_nullable
as bool,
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
$EventDraftCopyWith<$Res>? get keptDraft {
    if (_self.keptDraft == null) {
    return null;
  }

  return $EventDraftCopyWith<$Res>(_self.keptDraft!, (value) {
    return _then(_self.copyWith(keptDraft: value));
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
}/// Create a copy of EventEditorState
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$EventDraftCopyWith<$Res>? get original {
    if (_self.original == null) {
    return null;
  }

  return $EventDraftCopyWith<$Res>(_self.original!, (value) {
    return _then(_self.copyWith(original: value));
  });
}/// Create a copy of EventEditorState
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$StateStatusCopyWith<$Res> get saveStatus {
  
  return $StateStatusCopyWith<$Res>(_self.saveStatus, (value) {
    return _then(_self.copyWith(saveStatus: value));
  });
}
}

// dart format on
