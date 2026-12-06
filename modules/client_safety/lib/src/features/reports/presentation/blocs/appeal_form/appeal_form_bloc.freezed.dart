// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'appeal_form_bloc.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format off
T _$identity<T>(T value) => value;
/// @nodoc
mixin _$AppealFormEvent {





@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is AppealFormEvent);
}


@override
int get hashCode => runtimeType.hashCode;

@override
String toString() {
    return 'AppealFormEvent()';
}


}

/// @nodoc
class $AppealFormEventCopyWith<$Res>  {
$AppealFormEventCopyWith(AppealFormEvent _, $Res Function(AppealFormEvent) __);
}



/// @nodoc


class AppealFormDescriptionChanged implements AppealFormEvent {
  const AppealFormDescriptionChanged(this.text);
  

 final  String text;

/// Create a copy of AppealFormEvent
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$AppealFormDescriptionChangedCopyWith<AppealFormDescriptionChanged> get copyWith => _$AppealFormDescriptionChangedCopyWithImpl<AppealFormDescriptionChanged>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is AppealFormDescriptionChanged&&(identical(other.text, text) || other.text == text));
}


@override
int get hashCode {
    return Object.hash(runtimeType,text);
}

@override
String toString() {
    return 'AppealFormEvent.descriptionChanged(text: $text)';
}


}

/// @nodoc
abstract mixin class $AppealFormDescriptionChangedCopyWith<$Res> implements $AppealFormEventCopyWith<$Res> {
  factory $AppealFormDescriptionChangedCopyWith(AppealFormDescriptionChanged value, $Res Function(AppealFormDescriptionChanged) _then) = _$AppealFormDescriptionChangedCopyWithImpl;
@useResult
$Res call({
 String text
});




}
/// @nodoc
class _$AppealFormDescriptionChangedCopyWithImpl<$Res>
    implements $AppealFormDescriptionChangedCopyWith<$Res> {
  _$AppealFormDescriptionChangedCopyWithImpl(this._self, this._then);

  final AppealFormDescriptionChanged _self;
  final $Res Function(AppealFormDescriptionChanged) _then;

/// Create a copy of AppealFormEvent
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') $Res call({Object? text = null,}) {
  return _then(AppealFormDescriptionChanged(
null == text ? _self.text : text // ignore: cast_nullable_to_non_nullable
as String,
  ));
}


}

/// @nodoc


class AppealFormScreenshotsRequested implements AppealFormEvent {
  const AppealFormScreenshotsRequested();
  






@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is AppealFormScreenshotsRequested);
}


@override
int get hashCode => runtimeType.hashCode;

@override
String toString() {
    return 'AppealFormEvent.screenshotsRequested()';
}


}




/// @nodoc


class AppealFormScreenshotRemoved implements AppealFormEvent {
  const AppealFormScreenshotRemoved(this.index);
  

 final  int index;

/// Create a copy of AppealFormEvent
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$AppealFormScreenshotRemovedCopyWith<AppealFormScreenshotRemoved> get copyWith => _$AppealFormScreenshotRemovedCopyWithImpl<AppealFormScreenshotRemoved>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is AppealFormScreenshotRemoved&&(identical(other.index, index) || other.index == index));
}


@override
int get hashCode {
    return Object.hash(runtimeType,index);
}

@override
String toString() {
    return 'AppealFormEvent.screenshotRemoved(index: $index)';
}


}

/// @nodoc
abstract mixin class $AppealFormScreenshotRemovedCopyWith<$Res> implements $AppealFormEventCopyWith<$Res> {
  factory $AppealFormScreenshotRemovedCopyWith(AppealFormScreenshotRemoved value, $Res Function(AppealFormScreenshotRemoved) _then) = _$AppealFormScreenshotRemovedCopyWithImpl;
@useResult
$Res call({
 int index
});




}
/// @nodoc
class _$AppealFormScreenshotRemovedCopyWithImpl<$Res>
    implements $AppealFormScreenshotRemovedCopyWith<$Res> {
  _$AppealFormScreenshotRemovedCopyWithImpl(this._self, this._then);

  final AppealFormScreenshotRemoved _self;
  final $Res Function(AppealFormScreenshotRemoved) _then;

/// Create a copy of AppealFormEvent
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') $Res call({Object? index = null,}) {
  return _then(AppealFormScreenshotRemoved(
null == index ? _self.index : index // ignore: cast_nullable_to_non_nullable
as int,
  ));
}


}

/// @nodoc


class AppealFormSubmitted implements AppealFormEvent {
  const AppealFormSubmitted();
  






@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is AppealFormSubmitted);
}


@override
int get hashCode => runtimeType.hashCode;

@override
String toString() {
    return 'AppealFormEvent.submitted()';
}


}




/// @nodoc
mixin _$AppealFormState {

 String get idempotencyKey; String get description; StateStatus get status; List<AppPickedFile> get files;/// The appeal case, once the server created it.
 ReportReceipt? get receipt;
/// Create a copy of AppealFormState
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$AppealFormStateCopyWith<AppealFormState> get copyWith => _$AppealFormStateCopyWithImpl<AppealFormState>(this as AppealFormState, _$identity);



@override
bool operator ==(Object other) {
  final _this = this as AppealFormState;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is AppealFormState&&(identical(other.idempotencyKey, _this.idempotencyKey) || other.idempotencyKey == _this.idempotencyKey)&&(identical(other.description, _this.description) || other.description == _this.description)&&(identical(other.status, _this.status) || other.status == _this.status)&&const DeepCollectionEquality().equals(other.files, _this.files)&&(identical(other.receipt, _this.receipt) || other.receipt == _this.receipt));
}


@override
int get hashCode {
  final _this = this as AppealFormState;
  return Object.hash(runtimeType,_this.idempotencyKey,_this.description,_this.status,const DeepCollectionEquality().hash(_this.files),_this.receipt);
}

@override
String toString() {
  final _this = this as AppealFormState;
  return 'AppealFormState(idempotencyKey: ${_this.idempotencyKey}, description: ${_this.description}, status: ${_this.status}, files: ${_this.files}, receipt: ${_this.receipt})';
}


}

/// @nodoc
abstract mixin class $AppealFormStateCopyWith<$Res>  {
  factory $AppealFormStateCopyWith(AppealFormState value, $Res Function(AppealFormState) _then) = _$AppealFormStateCopyWithImpl;
@useResult
$Res call({
 String idempotencyKey, String description, StateStatus status, List<AppPickedFile> files, ReportReceipt? receipt
});


$StateStatusCopyWith<$Res> get status;

}
/// @nodoc
class _$AppealFormStateCopyWithImpl<$Res>
    implements $AppealFormStateCopyWith<$Res> {
  _$AppealFormStateCopyWithImpl(this._self, this._then);

  final AppealFormState _self;
  final $Res Function(AppealFormState) _then;

/// Create a copy of AppealFormState
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? idempotencyKey = null,Object? description = null,Object? status = null,Object? files = null,Object? receipt = freezed,}) {
  return _then(AppealFormState(
idempotencyKey: null == idempotencyKey ? _self.idempotencyKey : idempotencyKey // ignore: cast_nullable_to_non_nullable
as String,description: null == description ? _self.description : description // ignore: cast_nullable_to_non_nullable
as String,status: null == status ? _self.status : status // ignore: cast_nullable_to_non_nullable
as StateStatus,files: null == files ? _self.files : files // ignore: cast_nullable_to_non_nullable
as List<AppPickedFile>,receipt: freezed == receipt ? _self.receipt : receipt // ignore: cast_nullable_to_non_nullable
as ReportReceipt?,
  ));
}
/// Create a copy of AppealFormState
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


class _AppealFormState extends AppealFormState {
  const _AppealFormState({required this.idempotencyKey, this.description = '', this.status = const StateStatus.initial(),  List<AppPickedFile> files = const [], this.receipt}): _files = files,super._();
  

@override final  String idempotencyKey;
@override@JsonKey() final  String description;
@override@JsonKey() final  StateStatus status;
 final  List<AppPickedFile> _files;
@override@JsonKey() List<AppPickedFile> get files {
  if (_files is EqualUnmodifiableListView) return _files;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_files);
}

/// The appeal case, once the server created it.
@override final  ReportReceipt? receipt;

/// Create a copy of AppealFormState
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$AppealFormStateCopyWith<_AppealFormState> get copyWith => __$AppealFormStateCopyWithImpl<_AppealFormState>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _AppealFormState&&(identical(other.idempotencyKey, idempotencyKey) || other.idempotencyKey == idempotencyKey)&&(identical(other.description, description) || other.description == description)&&(identical(other.status, status) || other.status == status)&&const DeepCollectionEquality().equals(other.files, _files)&&(identical(other.receipt, receipt) || other.receipt == receipt));
}


@override
int get hashCode {
    return Object.hash(runtimeType,idempotencyKey,description,status,const DeepCollectionEquality().hash(_files),receipt);
}

@override
String toString() {
    return 'AppealFormState(idempotencyKey: $idempotencyKey, description: $description, status: $status, files: $files, receipt: $receipt)';
}


}

/// @nodoc
abstract mixin class _$AppealFormStateCopyWith<$Res> implements $AppealFormStateCopyWith<$Res> {
  factory _$AppealFormStateCopyWith(_AppealFormState value, $Res Function(_AppealFormState) _then) = __$AppealFormStateCopyWithImpl;
@override @useResult
$Res call({
 String idempotencyKey, String description, StateStatus status, List<AppPickedFile> files, ReportReceipt? receipt
});


@override $StateStatusCopyWith<$Res> get status;

}
/// @nodoc
class __$AppealFormStateCopyWithImpl<$Res>
    implements _$AppealFormStateCopyWith<$Res> {
  __$AppealFormStateCopyWithImpl(this._self, this._then);

  final _AppealFormState _self;
  final $Res Function(_AppealFormState) _then;

/// Create a copy of AppealFormState
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? idempotencyKey = null,Object? description = null,Object? status = null,Object? files = null,Object? receipt = freezed,}) {
  return _then(_AppealFormState(
idempotencyKey: null == idempotencyKey ? _self.idempotencyKey : idempotencyKey // ignore: cast_nullable_to_non_nullable
as String,description: null == description ? _self.description : description // ignore: cast_nullable_to_non_nullable
as String,status: null == status ? _self.status : status // ignore: cast_nullable_to_non_nullable
as StateStatus,files: null == files ? _self._files : files // ignore: cast_nullable_to_non_nullable
as List<AppPickedFile>,receipt: freezed == receipt ? _self.receipt : receipt // ignore: cast_nullable_to_non_nullable
as ReportReceipt?,
  ));
}

/// Create a copy of AppealFormState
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
