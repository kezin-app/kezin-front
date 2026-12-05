// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'guest_complaint_bloc.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format off
T _$identity<T>(T value) => value;
/// @nodoc
mixin _$GuestComplaintEvent {





@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is GuestComplaintEvent);
}


@override
int get hashCode => runtimeType.hashCode;

@override
String toString() {
    return 'GuestComplaintEvent()';
}


}

/// @nodoc
class $GuestComplaintEventCopyWith<$Res>  {
$GuestComplaintEventCopyWith(GuestComplaintEvent _, $Res Function(GuestComplaintEvent) __);
}



/// @nodoc


class GuestComplaintStarted implements GuestComplaintEvent {
  const GuestComplaintStarted();
  






@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is GuestComplaintStarted);
}


@override
int get hashCode => runtimeType.hashCode;

@override
String toString() {
    return 'GuestComplaintEvent.started()';
}


}




/// @nodoc


class GuestComplaintCategoryChosen implements GuestComplaintEvent {
  const GuestComplaintCategoryChosen(this.code);
  

 final  String code;

/// Create a copy of GuestComplaintEvent
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$GuestComplaintCategoryChosenCopyWith<GuestComplaintCategoryChosen> get copyWith => _$GuestComplaintCategoryChosenCopyWithImpl<GuestComplaintCategoryChosen>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is GuestComplaintCategoryChosen&&(identical(other.code, code) || other.code == code));
}


@override
int get hashCode {
    return Object.hash(runtimeType,code);
}

@override
String toString() {
    return 'GuestComplaintEvent.categoryChosen(code: $code)';
}


}

/// @nodoc
abstract mixin class $GuestComplaintCategoryChosenCopyWith<$Res> implements $GuestComplaintEventCopyWith<$Res> {
  factory $GuestComplaintCategoryChosenCopyWith(GuestComplaintCategoryChosen value, $Res Function(GuestComplaintCategoryChosen) _then) = _$GuestComplaintCategoryChosenCopyWithImpl;
@useResult
$Res call({
 String code
});




}
/// @nodoc
class _$GuestComplaintCategoryChosenCopyWithImpl<$Res>
    implements $GuestComplaintCategoryChosenCopyWith<$Res> {
  _$GuestComplaintCategoryChosenCopyWithImpl(this._self, this._then);

  final GuestComplaintCategoryChosen _self;
  final $Res Function(GuestComplaintCategoryChosen) _then;

/// Create a copy of GuestComplaintEvent
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') $Res call({Object? code = null,}) {
  return _then(GuestComplaintCategoryChosen(
null == code ? _self.code : code // ignore: cast_nullable_to_non_nullable
as String,
  ));
}


}

/// @nodoc


class GuestComplaintEmailChanged implements GuestComplaintEvent {
  const GuestComplaintEmailChanged(this.text);
  

 final  String text;

/// Create a copy of GuestComplaintEvent
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$GuestComplaintEmailChangedCopyWith<GuestComplaintEmailChanged> get copyWith => _$GuestComplaintEmailChangedCopyWithImpl<GuestComplaintEmailChanged>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is GuestComplaintEmailChanged&&(identical(other.text, text) || other.text == text));
}


@override
int get hashCode {
    return Object.hash(runtimeType,text);
}

@override
String toString() {
    return 'GuestComplaintEvent.emailChanged(text: $text)';
}


}

/// @nodoc
abstract mixin class $GuestComplaintEmailChangedCopyWith<$Res> implements $GuestComplaintEventCopyWith<$Res> {
  factory $GuestComplaintEmailChangedCopyWith(GuestComplaintEmailChanged value, $Res Function(GuestComplaintEmailChanged) _then) = _$GuestComplaintEmailChangedCopyWithImpl;
@useResult
$Res call({
 String text
});




}
/// @nodoc
class _$GuestComplaintEmailChangedCopyWithImpl<$Res>
    implements $GuestComplaintEmailChangedCopyWith<$Res> {
  _$GuestComplaintEmailChangedCopyWithImpl(this._self, this._then);

  final GuestComplaintEmailChanged _self;
  final $Res Function(GuestComplaintEmailChanged) _then;

/// Create a copy of GuestComplaintEvent
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') $Res call({Object? text = null,}) {
  return _then(GuestComplaintEmailChanged(
null == text ? _self.text : text // ignore: cast_nullable_to_non_nullable
as String,
  ));
}


}

/// @nodoc


class GuestComplaintDescriptionChanged implements GuestComplaintEvent {
  const GuestComplaintDescriptionChanged(this.text);
  

 final  String text;

/// Create a copy of GuestComplaintEvent
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$GuestComplaintDescriptionChangedCopyWith<GuestComplaintDescriptionChanged> get copyWith => _$GuestComplaintDescriptionChangedCopyWithImpl<GuestComplaintDescriptionChanged>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is GuestComplaintDescriptionChanged&&(identical(other.text, text) || other.text == text));
}


@override
int get hashCode {
    return Object.hash(runtimeType,text);
}

@override
String toString() {
    return 'GuestComplaintEvent.descriptionChanged(text: $text)';
}


}

/// @nodoc
abstract mixin class $GuestComplaintDescriptionChangedCopyWith<$Res> implements $GuestComplaintEventCopyWith<$Res> {
  factory $GuestComplaintDescriptionChangedCopyWith(GuestComplaintDescriptionChanged value, $Res Function(GuestComplaintDescriptionChanged) _then) = _$GuestComplaintDescriptionChangedCopyWithImpl;
@useResult
$Res call({
 String text
});




}
/// @nodoc
class _$GuestComplaintDescriptionChangedCopyWithImpl<$Res>
    implements $GuestComplaintDescriptionChangedCopyWith<$Res> {
  _$GuestComplaintDescriptionChangedCopyWithImpl(this._self, this._then);

  final GuestComplaintDescriptionChanged _self;
  final $Res Function(GuestComplaintDescriptionChanged) _then;

/// Create a copy of GuestComplaintEvent
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') $Res call({Object? text = null,}) {
  return _then(GuestComplaintDescriptionChanged(
null == text ? _self.text : text // ignore: cast_nullable_to_non_nullable
as String,
  ));
}


}

/// @nodoc


class GuestComplaintOfflineChanged implements GuestComplaintEvent {
  const GuestComplaintOfflineChanged({required this.value});
  

 final  bool value;

/// Create a copy of GuestComplaintEvent
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$GuestComplaintOfflineChangedCopyWith<GuestComplaintOfflineChanged> get copyWith => _$GuestComplaintOfflineChangedCopyWithImpl<GuestComplaintOfflineChanged>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is GuestComplaintOfflineChanged&&(identical(other.value, value) || other.value == value));
}


@override
int get hashCode {
    return Object.hash(runtimeType,value);
}

@override
String toString() {
    return 'GuestComplaintEvent.offlineChanged(value: $value)';
}


}

/// @nodoc
abstract mixin class $GuestComplaintOfflineChangedCopyWith<$Res> implements $GuestComplaintEventCopyWith<$Res> {
  factory $GuestComplaintOfflineChangedCopyWith(GuestComplaintOfflineChanged value, $Res Function(GuestComplaintOfflineChanged) _then) = _$GuestComplaintOfflineChangedCopyWithImpl;
@useResult
$Res call({
 bool value
});




}
/// @nodoc
class _$GuestComplaintOfflineChangedCopyWithImpl<$Res>
    implements $GuestComplaintOfflineChangedCopyWith<$Res> {
  _$GuestComplaintOfflineChangedCopyWithImpl(this._self, this._then);

  final GuestComplaintOfflineChanged _self;
  final $Res Function(GuestComplaintOfflineChanged) _then;

/// Create a copy of GuestComplaintEvent
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') $Res call({Object? value = null,}) {
  return _then(GuestComplaintOfflineChanged(
value: null == value ? _self.value : value // ignore: cast_nullable_to_non_nullable
as bool,
  ));
}


}

/// @nodoc


class GuestComplaintOfflineDateChanged implements GuestComplaintEvent {
  const GuestComplaintOfflineDateChanged(this.date);
  

 final  DateTime? date;

/// Create a copy of GuestComplaintEvent
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$GuestComplaintOfflineDateChangedCopyWith<GuestComplaintOfflineDateChanged> get copyWith => _$GuestComplaintOfflineDateChangedCopyWithImpl<GuestComplaintOfflineDateChanged>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is GuestComplaintOfflineDateChanged&&(identical(other.date, date) || other.date == date));
}


@override
int get hashCode {
    return Object.hash(runtimeType,date);
}

@override
String toString() {
    return 'GuestComplaintEvent.offlineDateChanged(date: $date)';
}


}

/// @nodoc
abstract mixin class $GuestComplaintOfflineDateChangedCopyWith<$Res> implements $GuestComplaintEventCopyWith<$Res> {
  factory $GuestComplaintOfflineDateChangedCopyWith(GuestComplaintOfflineDateChanged value, $Res Function(GuestComplaintOfflineDateChanged) _then) = _$GuestComplaintOfflineDateChangedCopyWithImpl;
@useResult
$Res call({
 DateTime? date
});




}
/// @nodoc
class _$GuestComplaintOfflineDateChangedCopyWithImpl<$Res>
    implements $GuestComplaintOfflineDateChangedCopyWith<$Res> {
  _$GuestComplaintOfflineDateChangedCopyWithImpl(this._self, this._then);

  final GuestComplaintOfflineDateChanged _self;
  final $Res Function(GuestComplaintOfflineDateChanged) _then;

/// Create a copy of GuestComplaintEvent
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') $Res call({Object? date = freezed,}) {
  return _then(GuestComplaintOfflineDateChanged(
freezed == date ? _self.date : date // ignore: cast_nullable_to_non_nullable
as DateTime?,
  ));
}


}

/// @nodoc


class GuestComplaintSubmitted implements GuestComplaintEvent {
  const GuestComplaintSubmitted();
  






@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is GuestComplaintSubmitted);
}


@override
int get hashCode => runtimeType.hashCode;

@override
String toString() {
    return 'GuestComplaintEvent.submitted()';
}


}




/// @nodoc
mixin _$GuestComplaintState {

 StateStatus get loadStatus;/// Retry after a failed load is running: the error stays on screen
/// with its Retry button loading.
 bool get retrying; List<ReportCategory> get categories; String? get categoryCode; String get email; String get description; bool get offline; DateTime? get offlineDate; StateStatus get submitStatus;/// Set once the server registered the complaint.
 GuestComplaintReceipt? get receipt;
/// Create a copy of GuestComplaintState
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$GuestComplaintStateCopyWith<GuestComplaintState> get copyWith => _$GuestComplaintStateCopyWithImpl<GuestComplaintState>(this as GuestComplaintState, _$identity);



@override
bool operator ==(Object other) {
  final _this = this as GuestComplaintState;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is GuestComplaintState&&(identical(other.loadStatus, _this.loadStatus) || other.loadStatus == _this.loadStatus)&&(identical(other.retrying, _this.retrying) || other.retrying == _this.retrying)&&const DeepCollectionEquality().equals(other.categories, _this.categories)&&(identical(other.categoryCode, _this.categoryCode) || other.categoryCode == _this.categoryCode)&&(identical(other.email, _this.email) || other.email == _this.email)&&(identical(other.description, _this.description) || other.description == _this.description)&&(identical(other.offline, _this.offline) || other.offline == _this.offline)&&(identical(other.offlineDate, _this.offlineDate) || other.offlineDate == _this.offlineDate)&&(identical(other.submitStatus, _this.submitStatus) || other.submitStatus == _this.submitStatus)&&(identical(other.receipt, _this.receipt) || other.receipt == _this.receipt));
}


@override
int get hashCode {
  final _this = this as GuestComplaintState;
  return Object.hash(runtimeType,_this.loadStatus,_this.retrying,const DeepCollectionEquality().hash(_this.categories),_this.categoryCode,_this.email,_this.description,_this.offline,_this.offlineDate,_this.submitStatus,_this.receipt);
}

@override
String toString() {
  final _this = this as GuestComplaintState;
  return 'GuestComplaintState(loadStatus: ${_this.loadStatus}, retrying: ${_this.retrying}, categories: ${_this.categories}, categoryCode: ${_this.categoryCode}, email: ${_this.email}, description: ${_this.description}, offline: ${_this.offline}, offlineDate: ${_this.offlineDate}, submitStatus: ${_this.submitStatus}, receipt: ${_this.receipt})';
}


}

/// @nodoc
abstract mixin class $GuestComplaintStateCopyWith<$Res>  {
  factory $GuestComplaintStateCopyWith(GuestComplaintState value, $Res Function(GuestComplaintState) _then) = _$GuestComplaintStateCopyWithImpl;
@useResult
$Res call({
 StateStatus loadStatus, bool retrying, List<ReportCategory> categories, String? categoryCode, String email, String description, bool offline, DateTime? offlineDate, StateStatus submitStatus, GuestComplaintReceipt? receipt
});


$StateStatusCopyWith<$Res> get loadStatus;$StateStatusCopyWith<$Res> get submitStatus;

}
/// @nodoc
class _$GuestComplaintStateCopyWithImpl<$Res>
    implements $GuestComplaintStateCopyWith<$Res> {
  _$GuestComplaintStateCopyWithImpl(this._self, this._then);

  final GuestComplaintState _self;
  final $Res Function(GuestComplaintState) _then;

/// Create a copy of GuestComplaintState
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? loadStatus = null,Object? retrying = null,Object? categories = null,Object? categoryCode = freezed,Object? email = null,Object? description = null,Object? offline = null,Object? offlineDate = freezed,Object? submitStatus = null,Object? receipt = freezed,}) {
  return _then(GuestComplaintState(
loadStatus: null == loadStatus ? _self.loadStatus : loadStatus // ignore: cast_nullable_to_non_nullable
as StateStatus,retrying: null == retrying ? _self.retrying : retrying // ignore: cast_nullable_to_non_nullable
as bool,categories: null == categories ? _self.categories : categories // ignore: cast_nullable_to_non_nullable
as List<ReportCategory>,categoryCode: freezed == categoryCode ? _self.categoryCode : categoryCode // ignore: cast_nullable_to_non_nullable
as String?,email: null == email ? _self.email : email // ignore: cast_nullable_to_non_nullable
as String,description: null == description ? _self.description : description // ignore: cast_nullable_to_non_nullable
as String,offline: null == offline ? _self.offline : offline // ignore: cast_nullable_to_non_nullable
as bool,offlineDate: freezed == offlineDate ? _self.offlineDate : offlineDate // ignore: cast_nullable_to_non_nullable
as DateTime?,submitStatus: null == submitStatus ? _self.submitStatus : submitStatus // ignore: cast_nullable_to_non_nullable
as StateStatus,receipt: freezed == receipt ? _self.receipt : receipt // ignore: cast_nullable_to_non_nullable
as GuestComplaintReceipt?,
  ));
}
/// Create a copy of GuestComplaintState
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$StateStatusCopyWith<$Res> get loadStatus {
  
  return $StateStatusCopyWith<$Res>(_self.loadStatus, (value) {
    return _then(_self.copyWith(loadStatus: value));
  });
}/// Create a copy of GuestComplaintState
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


class _GuestComplaintState extends GuestComplaintState {
  const _GuestComplaintState({this.loadStatus = const StateStatus.initial(), this.retrying = false,  List<ReportCategory> categories = const [], this.categoryCode, this.email = '', this.description = '', this.offline = false, this.offlineDate, this.submitStatus = const StateStatus.initial(), this.receipt}): _categories = categories,super._();
  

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
@override@JsonKey() final  String email;
@override@JsonKey() final  String description;
@override@JsonKey() final  bool offline;
@override final  DateTime? offlineDate;
@override@JsonKey() final  StateStatus submitStatus;
/// Set once the server registered the complaint.
@override final  GuestComplaintReceipt? receipt;

/// Create a copy of GuestComplaintState
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$GuestComplaintStateCopyWith<_GuestComplaintState> get copyWith => __$GuestComplaintStateCopyWithImpl<_GuestComplaintState>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _GuestComplaintState&&(identical(other.loadStatus, loadStatus) || other.loadStatus == loadStatus)&&(identical(other.retrying, retrying) || other.retrying == retrying)&&const DeepCollectionEquality().equals(other.categories, _categories)&&(identical(other.categoryCode, categoryCode) || other.categoryCode == categoryCode)&&(identical(other.email, email) || other.email == email)&&(identical(other.description, description) || other.description == description)&&(identical(other.offline, offline) || other.offline == offline)&&(identical(other.offlineDate, offlineDate) || other.offlineDate == offlineDate)&&(identical(other.submitStatus, submitStatus) || other.submitStatus == submitStatus)&&(identical(other.receipt, receipt) || other.receipt == receipt));
}


@override
int get hashCode {
    return Object.hash(runtimeType,loadStatus,retrying,const DeepCollectionEquality().hash(_categories),categoryCode,email,description,offline,offlineDate,submitStatus,receipt);
}

@override
String toString() {
    return 'GuestComplaintState(loadStatus: $loadStatus, retrying: $retrying, categories: $categories, categoryCode: $categoryCode, email: $email, description: $description, offline: $offline, offlineDate: $offlineDate, submitStatus: $submitStatus, receipt: $receipt)';
}


}

/// @nodoc
abstract mixin class _$GuestComplaintStateCopyWith<$Res> implements $GuestComplaintStateCopyWith<$Res> {
  factory _$GuestComplaintStateCopyWith(_GuestComplaintState value, $Res Function(_GuestComplaintState) _then) = __$GuestComplaintStateCopyWithImpl;
@override @useResult
$Res call({
 StateStatus loadStatus, bool retrying, List<ReportCategory> categories, String? categoryCode, String email, String description, bool offline, DateTime? offlineDate, StateStatus submitStatus, GuestComplaintReceipt? receipt
});


@override $StateStatusCopyWith<$Res> get loadStatus;@override $StateStatusCopyWith<$Res> get submitStatus;

}
/// @nodoc
class __$GuestComplaintStateCopyWithImpl<$Res>
    implements _$GuestComplaintStateCopyWith<$Res> {
  __$GuestComplaintStateCopyWithImpl(this._self, this._then);

  final _GuestComplaintState _self;
  final $Res Function(_GuestComplaintState) _then;

/// Create a copy of GuestComplaintState
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? loadStatus = null,Object? retrying = null,Object? categories = null,Object? categoryCode = freezed,Object? email = null,Object? description = null,Object? offline = null,Object? offlineDate = freezed,Object? submitStatus = null,Object? receipt = freezed,}) {
  return _then(_GuestComplaintState(
loadStatus: null == loadStatus ? _self.loadStatus : loadStatus // ignore: cast_nullable_to_non_nullable
as StateStatus,retrying: null == retrying ? _self.retrying : retrying // ignore: cast_nullable_to_non_nullable
as bool,categories: null == categories ? _self._categories : categories // ignore: cast_nullable_to_non_nullable
as List<ReportCategory>,categoryCode: freezed == categoryCode ? _self.categoryCode : categoryCode // ignore: cast_nullable_to_non_nullable
as String?,email: null == email ? _self.email : email // ignore: cast_nullable_to_non_nullable
as String,description: null == description ? _self.description : description // ignore: cast_nullable_to_non_nullable
as String,offline: null == offline ? _self.offline : offline // ignore: cast_nullable_to_non_nullable
as bool,offlineDate: freezed == offlineDate ? _self.offlineDate : offlineDate // ignore: cast_nullable_to_non_nullable
as DateTime?,submitStatus: null == submitStatus ? _self.submitStatus : submitStatus // ignore: cast_nullable_to_non_nullable
as StateStatus,receipt: freezed == receipt ? _self.receipt : receipt // ignore: cast_nullable_to_non_nullable
as GuestComplaintReceipt?,
  ));
}

/// Create a copy of GuestComplaintState
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$StateStatusCopyWith<$Res> get loadStatus {
  
  return $StateStatusCopyWith<$Res>(_self.loadStatus, (value) {
    return _then(_self.copyWith(loadStatus: value));
  });
}/// Create a copy of GuestComplaintState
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
