// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'check_off_bloc.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format off
T _$identity<T>(T value) => value;
/// @nodoc
mixin _$CheckOffEvent {





@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is CheckOffEvent);
}


@override
int get hashCode => runtimeType.hashCode;

@override
String toString() {
    return 'CheckOffEvent()';
}


}

/// @nodoc
class $CheckOffEventCopyWith<$Res>  {
$CheckOffEventCopyWith(CheckOffEvent _, $Res Function(CheckOffEvent) __);
}



/// @nodoc


class CheckOffStarted implements CheckOffEvent {
  const CheckOffStarted();
  






@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is CheckOffStarted);
}


@override
int get hashCode => runtimeType.hashCode;

@override
String toString() {
    return 'CheckOffEvent.started()';
}


}




/// @nodoc


class CheckOffRetried implements CheckOffEvent {
  const CheckOffRetried();
  






@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is CheckOffRetried);
}


@override
int get hashCode => runtimeType.hashCode;

@override
String toString() {
    return 'CheckOffEvent.retried()';
}


}




/// @nodoc


class CheckOffToggled implements CheckOffEvent {
  const CheckOffToggled(this.userId, {required this.ticked});
  

 final  String userId;
 final  bool ticked;

/// Create a copy of CheckOffEvent
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$CheckOffToggledCopyWith<CheckOffToggled> get copyWith => _$CheckOffToggledCopyWithImpl<CheckOffToggled>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is CheckOffToggled&&(identical(other.userId, userId) || other.userId == userId)&&(identical(other.ticked, ticked) || other.ticked == ticked));
}


@override
int get hashCode {
    return Object.hash(runtimeType,userId,ticked);
}

@override
String toString() {
    return 'CheckOffEvent.toggled(userId: $userId, ticked: $ticked)';
}


}

/// @nodoc
abstract mixin class $CheckOffToggledCopyWith<$Res> implements $CheckOffEventCopyWith<$Res> {
  factory $CheckOffToggledCopyWith(CheckOffToggled value, $Res Function(CheckOffToggled) _then) = _$CheckOffToggledCopyWithImpl;
@useResult
$Res call({
 String userId, bool ticked
});




}
/// @nodoc
class _$CheckOffToggledCopyWithImpl<$Res>
    implements $CheckOffToggledCopyWith<$Res> {
  _$CheckOffToggledCopyWithImpl(this._self, this._then);

  final CheckOffToggled _self;
  final $Res Function(CheckOffToggled) _then;

/// Create a copy of CheckOffEvent
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') $Res call({Object? userId = null,Object? ticked = null,}) {
  return _then(CheckOffToggled(
null == userId ? _self.userId : userId // ignore: cast_nullable_to_non_nullable
as String,ticked: null == ticked ? _self.ticked : ticked // ignore: cast_nullable_to_non_nullable
as bool,
  ));
}


}

/// @nodoc


class CheckOffDone implements CheckOffEvent {
  const CheckOffDone();
  






@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is CheckOffDone);
}


@override
int get hashCode => runtimeType.hashCode;

@override
String toString() {
    return 'CheckOffEvent.done()';
}


}




/// @nodoc
mixin _$CheckOffState {

 StateStatus get status;/// Set only with a successful load.
 RosterView? get view;/// The people ticked now, before «Готово».
 Set<String> get ticked;/// The state of «Готово».
 StateStatus get saveStatus;/// A retry after an error runs: the error stays on screen and its Retry
/// button shows its loading state.
 bool get retrying;
/// Create a copy of CheckOffState
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$CheckOffStateCopyWith<CheckOffState> get copyWith => _$CheckOffStateCopyWithImpl<CheckOffState>(this as CheckOffState, _$identity);



@override
bool operator ==(Object other) {
  final _this = this as CheckOffState;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is CheckOffState&&(identical(other.status, _this.status) || other.status == _this.status)&&(identical(other.view, _this.view) || other.view == _this.view)&&const DeepCollectionEquality().equals(other.ticked, _this.ticked)&&(identical(other.saveStatus, _this.saveStatus) || other.saveStatus == _this.saveStatus)&&(identical(other.retrying, _this.retrying) || other.retrying == _this.retrying));
}


@override
int get hashCode {
  final _this = this as CheckOffState;
  return Object.hash(runtimeType,_this.status,_this.view,const DeepCollectionEquality().hash(_this.ticked),_this.saveStatus,_this.retrying);
}

@override
String toString() {
  final _this = this as CheckOffState;
  return 'CheckOffState(status: ${_this.status}, view: ${_this.view}, ticked: ${_this.ticked}, saveStatus: ${_this.saveStatus}, retrying: ${_this.retrying})';
}


}

/// @nodoc
abstract mixin class $CheckOffStateCopyWith<$Res>  {
  factory $CheckOffStateCopyWith(CheckOffState value, $Res Function(CheckOffState) _then) = _$CheckOffStateCopyWithImpl;
@useResult
$Res call({
 StateStatus status, RosterView? view, Set<String> ticked, StateStatus saveStatus, bool retrying
});


$StateStatusCopyWith<$Res> get status;$StateStatusCopyWith<$Res> get saveStatus;

}
/// @nodoc
class _$CheckOffStateCopyWithImpl<$Res>
    implements $CheckOffStateCopyWith<$Res> {
  _$CheckOffStateCopyWithImpl(this._self, this._then);

  final CheckOffState _self;
  final $Res Function(CheckOffState) _then;

/// Create a copy of CheckOffState
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? status = null,Object? view = freezed,Object? ticked = null,Object? saveStatus = null,Object? retrying = null,}) {
  return _then(CheckOffState(
status: null == status ? _self.status : status // ignore: cast_nullable_to_non_nullable
as StateStatus,view: freezed == view ? _self.view : view // ignore: cast_nullable_to_non_nullable
as RosterView?,ticked: null == ticked ? _self.ticked : ticked // ignore: cast_nullable_to_non_nullable
as Set<String>,saveStatus: null == saveStatus ? _self.saveStatus : saveStatus // ignore: cast_nullable_to_non_nullable
as StateStatus,retrying: null == retrying ? _self.retrying : retrying // ignore: cast_nullable_to_non_nullable
as bool,
  ));
}
/// Create a copy of CheckOffState
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$StateStatusCopyWith<$Res> get status {
  
  return $StateStatusCopyWith<$Res>(_self.status, (value) {
    return _then(_self.copyWith(status: value));
  });
}/// Create a copy of CheckOffState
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


class _CheckOffState implements CheckOffState {
  const _CheckOffState({this.status = const StateStatus.initial(), this.view,  Set<String> ticked = const <String>{}, this.saveStatus = const StateStatus.initial(), this.retrying = false}): _ticked = ticked;
  

@override@JsonKey() final  StateStatus status;
/// Set only with a successful load.
@override final  RosterView? view;
/// The people ticked now, before «Готово».
 final  Set<String> _ticked;
/// The people ticked now, before «Готово».
@override@JsonKey() Set<String> get ticked {
  if (_ticked is EqualUnmodifiableSetView) return _ticked;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableSetView(_ticked);
}

/// The state of «Готово».
@override@JsonKey() final  StateStatus saveStatus;
/// A retry after an error runs: the error stays on screen and its Retry
/// button shows its loading state.
@override@JsonKey() final  bool retrying;

/// Create a copy of CheckOffState
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$CheckOffStateCopyWith<_CheckOffState> get copyWith => __$CheckOffStateCopyWithImpl<_CheckOffState>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _CheckOffState&&(identical(other.status, status) || other.status == status)&&(identical(other.view, view) || other.view == view)&&const DeepCollectionEquality().equals(other.ticked, _ticked)&&(identical(other.saveStatus, saveStatus) || other.saveStatus == saveStatus)&&(identical(other.retrying, retrying) || other.retrying == retrying));
}


@override
int get hashCode {
    return Object.hash(runtimeType,status,view,const DeepCollectionEquality().hash(_ticked),saveStatus,retrying);
}

@override
String toString() {
    return 'CheckOffState(status: $status, view: $view, ticked: $ticked, saveStatus: $saveStatus, retrying: $retrying)';
}


}

/// @nodoc
abstract mixin class _$CheckOffStateCopyWith<$Res> implements $CheckOffStateCopyWith<$Res> {
  factory _$CheckOffStateCopyWith(_CheckOffState value, $Res Function(_CheckOffState) _then) = __$CheckOffStateCopyWithImpl;
@override @useResult
$Res call({
 StateStatus status, RosterView? view, Set<String> ticked, StateStatus saveStatus, bool retrying
});


@override $StateStatusCopyWith<$Res> get status;@override $StateStatusCopyWith<$Res> get saveStatus;

}
/// @nodoc
class __$CheckOffStateCopyWithImpl<$Res>
    implements _$CheckOffStateCopyWith<$Res> {
  __$CheckOffStateCopyWithImpl(this._self, this._then);

  final _CheckOffState _self;
  final $Res Function(_CheckOffState) _then;

/// Create a copy of CheckOffState
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? status = null,Object? view = freezed,Object? ticked = null,Object? saveStatus = null,Object? retrying = null,}) {
  return _then(_CheckOffState(
status: null == status ? _self.status : status // ignore: cast_nullable_to_non_nullable
as StateStatus,view: freezed == view ? _self.view : view // ignore: cast_nullable_to_non_nullable
as RosterView?,ticked: null == ticked ? _self._ticked : ticked // ignore: cast_nullable_to_non_nullable
as Set<String>,saveStatus: null == saveStatus ? _self.saveStatus : saveStatus // ignore: cast_nullable_to_non_nullable
as StateStatus,retrying: null == retrying ? _self.retrying : retrying // ignore: cast_nullable_to_non_nullable
as bool,
  ));
}

/// Create a copy of CheckOffState
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$StateStatusCopyWith<$Res> get status {
  
  return $StateStatusCopyWith<$Res>(_self.status, (value) {
    return _then(_self.copyWith(status: value));
  });
}/// Create a copy of CheckOffState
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
