// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'report_form_bloc.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format off
T _$identity<T>(T value) => value;
/// @nodoc
mixin _$ReportFormEvent {





@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is ReportFormEvent);
}


@override
int get hashCode => runtimeType.hashCode;

@override
String toString() {
    return 'ReportFormEvent()';
}


}

/// @nodoc
class $ReportFormEventCopyWith<$Res>  {
$ReportFormEventCopyWith(ReportFormEvent _, $Res Function(ReportFormEvent) __);
}



/// @nodoc


class ReportFormStarted implements ReportFormEvent {
  const ReportFormStarted();
  






@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is ReportFormStarted);
}


@override
int get hashCode => runtimeType.hashCode;

@override
String toString() {
    return 'ReportFormEvent.started()';
}


}




/// @nodoc


class ReportFormCategoryChosen implements ReportFormEvent {
  const ReportFormCategoryChosen(this.code);
  

 final  String code;

/// Create a copy of ReportFormEvent
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$ReportFormCategoryChosenCopyWith<ReportFormCategoryChosen> get copyWith => _$ReportFormCategoryChosenCopyWithImpl<ReportFormCategoryChosen>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is ReportFormCategoryChosen&&(identical(other.code, code) || other.code == code));
}


@override
int get hashCode {
    return Object.hash(runtimeType,code);
}

@override
String toString() {
    return 'ReportFormEvent.categoryChosen(code: $code)';
}


}

/// @nodoc
abstract mixin class $ReportFormCategoryChosenCopyWith<$Res> implements $ReportFormEventCopyWith<$Res> {
  factory $ReportFormCategoryChosenCopyWith(ReportFormCategoryChosen value, $Res Function(ReportFormCategoryChosen) _then) = _$ReportFormCategoryChosenCopyWithImpl;
@useResult
$Res call({
 String code
});




}
/// @nodoc
class _$ReportFormCategoryChosenCopyWithImpl<$Res>
    implements $ReportFormCategoryChosenCopyWith<$Res> {
  _$ReportFormCategoryChosenCopyWithImpl(this._self, this._then);

  final ReportFormCategoryChosen _self;
  final $Res Function(ReportFormCategoryChosen) _then;

/// Create a copy of ReportFormEvent
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') $Res call({Object? code = null,}) {
  return _then(ReportFormCategoryChosen(
null == code ? _self.code : code // ignore: cast_nullable_to_non_nullable
as String,
  ));
}


}

/// @nodoc


class ReportFormDescriptionChanged implements ReportFormEvent {
  const ReportFormDescriptionChanged(this.text);
  

 final  String text;

/// Create a copy of ReportFormEvent
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$ReportFormDescriptionChangedCopyWith<ReportFormDescriptionChanged> get copyWith => _$ReportFormDescriptionChangedCopyWithImpl<ReportFormDescriptionChanged>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is ReportFormDescriptionChanged&&(identical(other.text, text) || other.text == text));
}


@override
int get hashCode {
    return Object.hash(runtimeType,text);
}

@override
String toString() {
    return 'ReportFormEvent.descriptionChanged(text: $text)';
}


}

/// @nodoc
abstract mixin class $ReportFormDescriptionChangedCopyWith<$Res> implements $ReportFormEventCopyWith<$Res> {
  factory $ReportFormDescriptionChangedCopyWith(ReportFormDescriptionChanged value, $Res Function(ReportFormDescriptionChanged) _then) = _$ReportFormDescriptionChangedCopyWithImpl;
@useResult
$Res call({
 String text
});




}
/// @nodoc
class _$ReportFormDescriptionChangedCopyWithImpl<$Res>
    implements $ReportFormDescriptionChangedCopyWith<$Res> {
  _$ReportFormDescriptionChangedCopyWithImpl(this._self, this._then);

  final ReportFormDescriptionChanged _self;
  final $Res Function(ReportFormDescriptionChanged) _then;

/// Create a copy of ReportFormEvent
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') $Res call({Object? text = null,}) {
  return _then(ReportFormDescriptionChanged(
null == text ? _self.text : text // ignore: cast_nullable_to_non_nullable
as String,
  ));
}


}

/// @nodoc


class ReportFormOfflineChanged implements ReportFormEvent {
  const ReportFormOfflineChanged({required this.value});
  

 final  bool value;

/// Create a copy of ReportFormEvent
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$ReportFormOfflineChangedCopyWith<ReportFormOfflineChanged> get copyWith => _$ReportFormOfflineChangedCopyWithImpl<ReportFormOfflineChanged>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is ReportFormOfflineChanged&&(identical(other.value, value) || other.value == value));
}


@override
int get hashCode {
    return Object.hash(runtimeType,value);
}

@override
String toString() {
    return 'ReportFormEvent.offlineChanged(value: $value)';
}


}

/// @nodoc
abstract mixin class $ReportFormOfflineChangedCopyWith<$Res> implements $ReportFormEventCopyWith<$Res> {
  factory $ReportFormOfflineChangedCopyWith(ReportFormOfflineChanged value, $Res Function(ReportFormOfflineChanged) _then) = _$ReportFormOfflineChangedCopyWithImpl;
@useResult
$Res call({
 bool value
});




}
/// @nodoc
class _$ReportFormOfflineChangedCopyWithImpl<$Res>
    implements $ReportFormOfflineChangedCopyWith<$Res> {
  _$ReportFormOfflineChangedCopyWithImpl(this._self, this._then);

  final ReportFormOfflineChanged _self;
  final $Res Function(ReportFormOfflineChanged) _then;

/// Create a copy of ReportFormEvent
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') $Res call({Object? value = null,}) {
  return _then(ReportFormOfflineChanged(
value: null == value ? _self.value : value // ignore: cast_nullable_to_non_nullable
as bool,
  ));
}


}

/// @nodoc


class ReportFormOfflineDateChanged implements ReportFormEvent {
  const ReportFormOfflineDateChanged(this.date);
  

 final  DateTime? date;

/// Create a copy of ReportFormEvent
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$ReportFormOfflineDateChangedCopyWith<ReportFormOfflineDateChanged> get copyWith => _$ReportFormOfflineDateChangedCopyWithImpl<ReportFormOfflineDateChanged>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is ReportFormOfflineDateChanged&&(identical(other.date, date) || other.date == date));
}


@override
int get hashCode {
    return Object.hash(runtimeType,date);
}

@override
String toString() {
    return 'ReportFormEvent.offlineDateChanged(date: $date)';
}


}

/// @nodoc
abstract mixin class $ReportFormOfflineDateChangedCopyWith<$Res> implements $ReportFormEventCopyWith<$Res> {
  factory $ReportFormOfflineDateChangedCopyWith(ReportFormOfflineDateChanged value, $Res Function(ReportFormOfflineDateChanged) _then) = _$ReportFormOfflineDateChangedCopyWithImpl;
@useResult
$Res call({
 DateTime? date
});




}
/// @nodoc
class _$ReportFormOfflineDateChangedCopyWithImpl<$Res>
    implements $ReportFormOfflineDateChangedCopyWith<$Res> {
  _$ReportFormOfflineDateChangedCopyWithImpl(this._self, this._then);

  final ReportFormOfflineDateChanged _self;
  final $Res Function(ReportFormOfflineDateChanged) _then;

/// Create a copy of ReportFormEvent
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') $Res call({Object? date = freezed,}) {
  return _then(ReportFormOfflineDateChanged(
freezed == date ? _self.date : date // ignore: cast_nullable_to_non_nullable
as DateTime?,
  ));
}


}

/// @nodoc


class ReportFormContactChanged implements ReportFormEvent {
  const ReportFormContactChanged({required this.value});
  

 final  bool value;

/// Create a copy of ReportFormEvent
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$ReportFormContactChangedCopyWith<ReportFormContactChanged> get copyWith => _$ReportFormContactChangedCopyWithImpl<ReportFormContactChanged>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is ReportFormContactChanged&&(identical(other.value, value) || other.value == value));
}


@override
int get hashCode {
    return Object.hash(runtimeType,value);
}

@override
String toString() {
    return 'ReportFormEvent.contactChanged(value: $value)';
}


}

/// @nodoc
abstract mixin class $ReportFormContactChangedCopyWith<$Res> implements $ReportFormEventCopyWith<$Res> {
  factory $ReportFormContactChangedCopyWith(ReportFormContactChanged value, $Res Function(ReportFormContactChanged) _then) = _$ReportFormContactChangedCopyWithImpl;
@useResult
$Res call({
 bool value
});




}
/// @nodoc
class _$ReportFormContactChangedCopyWithImpl<$Res>
    implements $ReportFormContactChangedCopyWith<$Res> {
  _$ReportFormContactChangedCopyWithImpl(this._self, this._then);

  final ReportFormContactChanged _self;
  final $Res Function(ReportFormContactChanged) _then;

/// Create a copy of ReportFormEvent
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') $Res call({Object? value = null,}) {
  return _then(ReportFormContactChanged(
value: null == value ? _self.value : value // ignore: cast_nullable_to_non_nullable
as bool,
  ));
}


}

/// @nodoc


class ReportFormScreenshotsRequested implements ReportFormEvent {
  const ReportFormScreenshotsRequested();
  






@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is ReportFormScreenshotsRequested);
}


@override
int get hashCode => runtimeType.hashCode;

@override
String toString() {
    return 'ReportFormEvent.screenshotsRequested()';
}


}




/// @nodoc


class ReportFormScreenshotRemoved implements ReportFormEvent {
  const ReportFormScreenshotRemoved(this.index);
  

 final  int index;

/// Create a copy of ReportFormEvent
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$ReportFormScreenshotRemovedCopyWith<ReportFormScreenshotRemoved> get copyWith => _$ReportFormScreenshotRemovedCopyWithImpl<ReportFormScreenshotRemoved>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is ReportFormScreenshotRemoved&&(identical(other.index, index) || other.index == index));
}


@override
int get hashCode {
    return Object.hash(runtimeType,index);
}

@override
String toString() {
    return 'ReportFormEvent.screenshotRemoved(index: $index)';
}


}

/// @nodoc
abstract mixin class $ReportFormScreenshotRemovedCopyWith<$Res> implements $ReportFormEventCopyWith<$Res> {
  factory $ReportFormScreenshotRemovedCopyWith(ReportFormScreenshotRemoved value, $Res Function(ReportFormScreenshotRemoved) _then) = _$ReportFormScreenshotRemovedCopyWithImpl;
@useResult
$Res call({
 int index
});




}
/// @nodoc
class _$ReportFormScreenshotRemovedCopyWithImpl<$Res>
    implements $ReportFormScreenshotRemovedCopyWith<$Res> {
  _$ReportFormScreenshotRemovedCopyWithImpl(this._self, this._then);

  final ReportFormScreenshotRemoved _self;
  final $Res Function(ReportFormScreenshotRemoved) _then;

/// Create a copy of ReportFormEvent
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') $Res call({Object? index = null,}) {
  return _then(ReportFormScreenshotRemoved(
null == index ? _self.index : index // ignore: cast_nullable_to_non_nullable
as int,
  ));
}


}

/// @nodoc


class ReportFormSubmitted implements ReportFormEvent {
  const ReportFormSubmitted();
  






@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is ReportFormSubmitted);
}


@override
int get hashCode => runtimeType.hashCode;

@override
String toString() {
    return 'ReportFormEvent.submitted()';
}


}




/// @nodoc


class ReportFormDepictedChanged implements ReportFormEvent {
  const ReportFormDepictedChanged({required this.value});
  

 final  bool value;

/// Create a copy of ReportFormEvent
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$ReportFormDepictedChangedCopyWith<ReportFormDepictedChanged> get copyWith => _$ReportFormDepictedChangedCopyWithImpl<ReportFormDepictedChanged>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is ReportFormDepictedChanged&&(identical(other.value, value) || other.value == value));
}


@override
int get hashCode {
    return Object.hash(runtimeType,value);
}

@override
String toString() {
    return 'ReportFormEvent.depictedChanged(value: $value)';
}


}

/// @nodoc
abstract mixin class $ReportFormDepictedChangedCopyWith<$Res> implements $ReportFormEventCopyWith<$Res> {
  factory $ReportFormDepictedChangedCopyWith(ReportFormDepictedChanged value, $Res Function(ReportFormDepictedChanged) _then) = _$ReportFormDepictedChangedCopyWithImpl;
@useResult
$Res call({
 bool value
});




}
/// @nodoc
class _$ReportFormDepictedChangedCopyWithImpl<$Res>
    implements $ReportFormDepictedChangedCopyWith<$Res> {
  _$ReportFormDepictedChangedCopyWithImpl(this._self, this._then);

  final ReportFormDepictedChanged _self;
  final $Res Function(ReportFormDepictedChanged) _then;

/// Create a copy of ReportFormEvent
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') $Res call({Object? value = null,}) {
  return _then(ReportFormDepictedChanged(
value: null == value ? _self.value : value // ignore: cast_nullable_to_non_nullable
as bool,
  ));
}


}

/// @nodoc


class ReportFormBlockChanged implements ReportFormEvent {
  const ReportFormBlockChanged({required this.value});
  

 final  bool value;

/// Create a copy of ReportFormEvent
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$ReportFormBlockChangedCopyWith<ReportFormBlockChanged> get copyWith => _$ReportFormBlockChangedCopyWithImpl<ReportFormBlockChanged>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is ReportFormBlockChanged&&(identical(other.value, value) || other.value == value));
}


@override
int get hashCode {
    return Object.hash(runtimeType,value);
}

@override
String toString() {
    return 'ReportFormEvent.blockChanged(value: $value)';
}


}

/// @nodoc
abstract mixin class $ReportFormBlockChangedCopyWith<$Res> implements $ReportFormEventCopyWith<$Res> {
  factory $ReportFormBlockChangedCopyWith(ReportFormBlockChanged value, $Res Function(ReportFormBlockChanged) _then) = _$ReportFormBlockChangedCopyWithImpl;
@useResult
$Res call({
 bool value
});




}
/// @nodoc
class _$ReportFormBlockChangedCopyWithImpl<$Res>
    implements $ReportFormBlockChangedCopyWith<$Res> {
  _$ReportFormBlockChangedCopyWithImpl(this._self, this._then);

  final ReportFormBlockChanged _self;
  final $Res Function(ReportFormBlockChanged) _then;

/// Create a copy of ReportFormEvent
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') $Res call({Object? value = null,}) {
  return _then(ReportFormBlockChanged(
value: null == value ? _self.value : value // ignore: cast_nullable_to_non_nullable
as bool,
  ));
}


}

/// @nodoc
mixin _$ReportFormState {

/// One per user action; a change of the content starts a new one.
 String get idempotencyKey; StateStatus get loadStatus;/// Retry after a failed load is running: the error stays on screen
/// with its Retry button loading.
 bool get retrying; List<ReportCategory> get categories; String? get categoryCode; String get description; bool get offline; DateTime? get offlineDate; bool get contactAllowed; bool get alsoBlock;/// The reporter states they are the identifiable person (R13, S5).
 bool get depicted; List<AppPickedFile> get files; StateStatus get submitStatus;/// How the report left the device; null until it did.
 SubmitReportOutcome? get outcome;
/// Create a copy of ReportFormState
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$ReportFormStateCopyWith<ReportFormState> get copyWith => _$ReportFormStateCopyWithImpl<ReportFormState>(this as ReportFormState, _$identity);



@override
bool operator ==(Object other) {
  final _this = this as ReportFormState;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is ReportFormState&&(identical(other.idempotencyKey, _this.idempotencyKey) || other.idempotencyKey == _this.idempotencyKey)&&(identical(other.loadStatus, _this.loadStatus) || other.loadStatus == _this.loadStatus)&&(identical(other.retrying, _this.retrying) || other.retrying == _this.retrying)&&const DeepCollectionEquality().equals(other.categories, _this.categories)&&(identical(other.categoryCode, _this.categoryCode) || other.categoryCode == _this.categoryCode)&&(identical(other.description, _this.description) || other.description == _this.description)&&(identical(other.offline, _this.offline) || other.offline == _this.offline)&&(identical(other.offlineDate, _this.offlineDate) || other.offlineDate == _this.offlineDate)&&(identical(other.contactAllowed, _this.contactAllowed) || other.contactAllowed == _this.contactAllowed)&&(identical(other.alsoBlock, _this.alsoBlock) || other.alsoBlock == _this.alsoBlock)&&(identical(other.depicted, _this.depicted) || other.depicted == _this.depicted)&&const DeepCollectionEquality().equals(other.files, _this.files)&&(identical(other.submitStatus, _this.submitStatus) || other.submitStatus == _this.submitStatus)&&(identical(other.outcome, _this.outcome) || other.outcome == _this.outcome));
}


@override
int get hashCode {
  final _this = this as ReportFormState;
  return Object.hash(runtimeType,_this.idempotencyKey,_this.loadStatus,_this.retrying,const DeepCollectionEquality().hash(_this.categories),_this.categoryCode,_this.description,_this.offline,_this.offlineDate,_this.contactAllowed,_this.alsoBlock,_this.depicted,const DeepCollectionEquality().hash(_this.files),_this.submitStatus,_this.outcome);
}

@override
String toString() {
  final _this = this as ReportFormState;
  return 'ReportFormState(idempotencyKey: ${_this.idempotencyKey}, loadStatus: ${_this.loadStatus}, retrying: ${_this.retrying}, categories: ${_this.categories}, categoryCode: ${_this.categoryCode}, description: ${_this.description}, offline: ${_this.offline}, offlineDate: ${_this.offlineDate}, contactAllowed: ${_this.contactAllowed}, alsoBlock: ${_this.alsoBlock}, depicted: ${_this.depicted}, files: ${_this.files}, submitStatus: ${_this.submitStatus}, outcome: ${_this.outcome})';
}


}

/// @nodoc
abstract mixin class $ReportFormStateCopyWith<$Res>  {
  factory $ReportFormStateCopyWith(ReportFormState value, $Res Function(ReportFormState) _then) = _$ReportFormStateCopyWithImpl;
@useResult
$Res call({
 String idempotencyKey, StateStatus loadStatus, bool retrying, List<ReportCategory> categories, String? categoryCode, String description, bool offline, DateTime? offlineDate, bool contactAllowed, bool alsoBlock, bool depicted, List<AppPickedFile> files, StateStatus submitStatus, SubmitReportOutcome? outcome
});


$StateStatusCopyWith<$Res> get loadStatus;$StateStatusCopyWith<$Res> get submitStatus;

}
/// @nodoc
class _$ReportFormStateCopyWithImpl<$Res>
    implements $ReportFormStateCopyWith<$Res> {
  _$ReportFormStateCopyWithImpl(this._self, this._then);

  final ReportFormState _self;
  final $Res Function(ReportFormState) _then;

/// Create a copy of ReportFormState
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? idempotencyKey = null,Object? loadStatus = null,Object? retrying = null,Object? categories = null,Object? categoryCode = freezed,Object? description = null,Object? offline = null,Object? offlineDate = freezed,Object? contactAllowed = null,Object? alsoBlock = null,Object? depicted = null,Object? files = null,Object? submitStatus = null,Object? outcome = freezed,}) {
  return _then(ReportFormState(
idempotencyKey: null == idempotencyKey ? _self.idempotencyKey : idempotencyKey // ignore: cast_nullable_to_non_nullable
as String,loadStatus: null == loadStatus ? _self.loadStatus : loadStatus // ignore: cast_nullable_to_non_nullable
as StateStatus,retrying: null == retrying ? _self.retrying : retrying // ignore: cast_nullable_to_non_nullable
as bool,categories: null == categories ? _self.categories : categories // ignore: cast_nullable_to_non_nullable
as List<ReportCategory>,categoryCode: freezed == categoryCode ? _self.categoryCode : categoryCode // ignore: cast_nullable_to_non_nullable
as String?,description: null == description ? _self.description : description // ignore: cast_nullable_to_non_nullable
as String,offline: null == offline ? _self.offline : offline // ignore: cast_nullable_to_non_nullable
as bool,offlineDate: freezed == offlineDate ? _self.offlineDate : offlineDate // ignore: cast_nullable_to_non_nullable
as DateTime?,contactAllowed: null == contactAllowed ? _self.contactAllowed : contactAllowed // ignore: cast_nullable_to_non_nullable
as bool,alsoBlock: null == alsoBlock ? _self.alsoBlock : alsoBlock // ignore: cast_nullable_to_non_nullable
as bool,depicted: null == depicted ? _self.depicted : depicted // ignore: cast_nullable_to_non_nullable
as bool,files: null == files ? _self.files : files // ignore: cast_nullable_to_non_nullable
as List<AppPickedFile>,submitStatus: null == submitStatus ? _self.submitStatus : submitStatus // ignore: cast_nullable_to_non_nullable
as StateStatus,outcome: freezed == outcome ? _self.outcome : outcome // ignore: cast_nullable_to_non_nullable
as SubmitReportOutcome?,
  ));
}
/// Create a copy of ReportFormState
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$StateStatusCopyWith<$Res> get loadStatus {
  
  return $StateStatusCopyWith<$Res>(_self.loadStatus, (value) {
    return _then(_self.copyWith(loadStatus: value));
  });
}/// Create a copy of ReportFormState
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$StateStatusCopyWith<$Res> get submitStatus {
  
  return $StateStatusCopyWith<$Res>(_self.submitStatus, (value) {
    return _then(_self.copyWith(submitStatus: value));
  });
}
}



/// @nodoc


class _ReportFormState extends ReportFormState {
  const _ReportFormState({required this.idempotencyKey, this.loadStatus = const StateStatus.initial(), this.retrying = false,  List<ReportCategory> categories = const [], this.categoryCode, this.description = '', this.offline = false, this.offlineDate, this.contactAllowed = false, this.alsoBlock = false, this.depicted = false,  List<AppPickedFile> files = const [], this.submitStatus = const StateStatus.initial(), this.outcome}): _categories = categories,_files = files,super._();
  

/// One per user action; a change of the content starts a new one.
@override final  String idempotencyKey;
@override@JsonKey() final  StateStatus loadStatus;
/// Retry after a failed load is running: the error stays on screen
/// with its Retry button loading.
@override@JsonKey() final  bool retrying;
 final  List<ReportCategory> _categories;
@override@JsonKey() List<ReportCategory> get categories {
  if (_categories is EqualUnmodifiableListView) return _categories;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_categories);
}

@override final  String? categoryCode;
@override@JsonKey() final  String description;
@override@JsonKey() final  bool offline;
@override final  DateTime? offlineDate;
@override@JsonKey() final  bool contactAllowed;
@override@JsonKey() final  bool alsoBlock;
/// The reporter states they are the identifiable person (R13, S5).
@override@JsonKey() final  bool depicted;
 final  List<AppPickedFile> _files;
@override@JsonKey() List<AppPickedFile> get files {
  if (_files is EqualUnmodifiableListView) return _files;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_files);
}

@override@JsonKey() final  StateStatus submitStatus;
/// How the report left the device; null until it did.
@override final  SubmitReportOutcome? outcome;

/// Create a copy of ReportFormState
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$ReportFormStateCopyWith<_ReportFormState> get copyWith => __$ReportFormStateCopyWithImpl<_ReportFormState>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _ReportFormState&&(identical(other.idempotencyKey, idempotencyKey) || other.idempotencyKey == idempotencyKey)&&(identical(other.loadStatus, loadStatus) || other.loadStatus == loadStatus)&&(identical(other.retrying, retrying) || other.retrying == retrying)&&const DeepCollectionEquality().equals(other.categories, _categories)&&(identical(other.categoryCode, categoryCode) || other.categoryCode == categoryCode)&&(identical(other.description, description) || other.description == description)&&(identical(other.offline, offline) || other.offline == offline)&&(identical(other.offlineDate, offlineDate) || other.offlineDate == offlineDate)&&(identical(other.contactAllowed, contactAllowed) || other.contactAllowed == contactAllowed)&&(identical(other.alsoBlock, alsoBlock) || other.alsoBlock == alsoBlock)&&(identical(other.depicted, depicted) || other.depicted == depicted)&&const DeepCollectionEquality().equals(other.files, _files)&&(identical(other.submitStatus, submitStatus) || other.submitStatus == submitStatus)&&(identical(other.outcome, outcome) || other.outcome == outcome));
}


@override
int get hashCode {
    return Object.hash(runtimeType,idempotencyKey,loadStatus,retrying,const DeepCollectionEquality().hash(_categories),categoryCode,description,offline,offlineDate,contactAllowed,alsoBlock,depicted,const DeepCollectionEquality().hash(_files),submitStatus,outcome);
}

@override
String toString() {
    return 'ReportFormState(idempotencyKey: $idempotencyKey, loadStatus: $loadStatus, retrying: $retrying, categories: $categories, categoryCode: $categoryCode, description: $description, offline: $offline, offlineDate: $offlineDate, contactAllowed: $contactAllowed, alsoBlock: $alsoBlock, depicted: $depicted, files: $files, submitStatus: $submitStatus, outcome: $outcome)';
}


}

/// @nodoc
abstract mixin class _$ReportFormStateCopyWith<$Res> implements $ReportFormStateCopyWith<$Res> {
  factory _$ReportFormStateCopyWith(_ReportFormState value, $Res Function(_ReportFormState) _then) = __$ReportFormStateCopyWithImpl;
@override @useResult
$Res call({
 String idempotencyKey, StateStatus loadStatus, bool retrying, List<ReportCategory> categories, String? categoryCode, String description, bool offline, DateTime? offlineDate, bool contactAllowed, bool alsoBlock, bool depicted, List<AppPickedFile> files, StateStatus submitStatus, SubmitReportOutcome? outcome
});


@override $StateStatusCopyWith<$Res> get loadStatus;@override $StateStatusCopyWith<$Res> get submitStatus;

}
/// @nodoc
class __$ReportFormStateCopyWithImpl<$Res>
    implements _$ReportFormStateCopyWith<$Res> {
  __$ReportFormStateCopyWithImpl(this._self, this._then);

  final _ReportFormState _self;
  final $Res Function(_ReportFormState) _then;

/// Create a copy of ReportFormState
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? idempotencyKey = null,Object? loadStatus = null,Object? retrying = null,Object? categories = null,Object? categoryCode = freezed,Object? description = null,Object? offline = null,Object? offlineDate = freezed,Object? contactAllowed = null,Object? alsoBlock = null,Object? depicted = null,Object? files = null,Object? submitStatus = null,Object? outcome = freezed,}) {
  return _then(_ReportFormState(
idempotencyKey: null == idempotencyKey ? _self.idempotencyKey : idempotencyKey // ignore: cast_nullable_to_non_nullable
as String,loadStatus: null == loadStatus ? _self.loadStatus : loadStatus // ignore: cast_nullable_to_non_nullable
as StateStatus,retrying: null == retrying ? _self.retrying : retrying // ignore: cast_nullable_to_non_nullable
as bool,categories: null == categories ? _self._categories : categories // ignore: cast_nullable_to_non_nullable
as List<ReportCategory>,categoryCode: freezed == categoryCode ? _self.categoryCode : categoryCode // ignore: cast_nullable_to_non_nullable
as String?,description: null == description ? _self.description : description // ignore: cast_nullable_to_non_nullable
as String,offline: null == offline ? _self.offline : offline // ignore: cast_nullable_to_non_nullable
as bool,offlineDate: freezed == offlineDate ? _self.offlineDate : offlineDate // ignore: cast_nullable_to_non_nullable
as DateTime?,contactAllowed: null == contactAllowed ? _self.contactAllowed : contactAllowed // ignore: cast_nullable_to_non_nullable
as bool,alsoBlock: null == alsoBlock ? _self.alsoBlock : alsoBlock // ignore: cast_nullable_to_non_nullable
as bool,depicted: null == depicted ? _self.depicted : depicted // ignore: cast_nullable_to_non_nullable
as bool,files: null == files ? _self._files : files // ignore: cast_nullable_to_non_nullable
as List<AppPickedFile>,submitStatus: null == submitStatus ? _self.submitStatus : submitStatus // ignore: cast_nullable_to_non_nullable
as StateStatus,outcome: freezed == outcome ? _self.outcome : outcome // ignore: cast_nullable_to_non_nullable
as SubmitReportOutcome?,
  ));
}

/// Create a copy of ReportFormState
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$StateStatusCopyWith<$Res> get loadStatus {
  
  return $StateStatusCopyWith<$Res>(_self.loadStatus, (value) {
    return _then(_self.copyWith(loadStatus: value));
  });
}/// Create a copy of ReportFormState
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$StateStatusCopyWith<$Res> get submitStatus {
  
  return $StateStatusCopyWith<$Res>(_self.submitStatus, (value) {
    return _then(_self.copyWith(submitStatus: value));
  });
}
}

// dart format on
