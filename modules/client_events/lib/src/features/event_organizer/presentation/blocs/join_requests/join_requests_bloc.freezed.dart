// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'join_requests_bloc.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format off
T _$identity<T>(T value) => value;
/// @nodoc
mixin _$JoinRequestsEvent {





@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is JoinRequestsEvent);
}


@override
int get hashCode => runtimeType.hashCode;

@override
String toString() {
    return 'JoinRequestsEvent()';
}


}

/// @nodoc
class $JoinRequestsEventCopyWith<$Res>  {
$JoinRequestsEventCopyWith(JoinRequestsEvent _, $Res Function(JoinRequestsEvent) __);
}



/// @nodoc


class _Started implements JoinRequestsEvent {
  const _Started();
  






@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _Started);
}


@override
int get hashCode => runtimeType.hashCode;

@override
String toString() {
    return 'JoinRequestsEvent.started()';
}


}




/// @nodoc


class _Decided implements JoinRequestsEvent {
  const _Decided({required this.request, required this.approve});
  

 final  JoinRequest request;
 final  bool approve;

/// Create a copy of JoinRequestsEvent
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$DecidedCopyWith<_Decided> get copyWith => __$DecidedCopyWithImpl<_Decided>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _Decided&&(identical(other.request, request) || other.request == request)&&(identical(other.approve, approve) || other.approve == approve));
}


@override
int get hashCode {
    return Object.hash(runtimeType,request,approve);
}

@override
String toString() {
    return 'JoinRequestsEvent.decided(request: $request, approve: $approve)';
}


}

/// @nodoc
abstract mixin class _$DecidedCopyWith<$Res> implements $JoinRequestsEventCopyWith<$Res> {
  factory _$DecidedCopyWith(_Decided value, $Res Function(_Decided) _then) = __$DecidedCopyWithImpl;
@useResult
$Res call({
 JoinRequest request, bool approve
});




}
/// @nodoc
class __$DecidedCopyWithImpl<$Res>
    implements _$DecidedCopyWith<$Res> {
  __$DecidedCopyWithImpl(this._self, this._then);

  final _Decided _self;
  final $Res Function(_Decided) _then;

/// Create a copy of JoinRequestsEvent
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') $Res call({Object? request = null,Object? approve = null,}) {
  return _then(_Decided(
request: null == request ? _self.request : request // ignore: cast_nullable_to_non_nullable
as JoinRequest,approve: null == approve ? _self.approve : approve // ignore: cast_nullable_to_non_nullable
as bool,
  ));
}


}

/// @nodoc
mixin _$JoinRequestsState {

 StateStatus get status; List<JoinRequest> get requests;/// Requests whose decision is on its way, by participation id: true for
/// an approval, false for a decline (the button that shows loading).
 Map<String, bool> get deciding; JoinRequestNotice? get notice;/// The failure of the last decision.
 Failure? get failure;
/// Create a copy of JoinRequestsState
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$JoinRequestsStateCopyWith<JoinRequestsState> get copyWith => _$JoinRequestsStateCopyWithImpl<JoinRequestsState>(this as JoinRequestsState, _$identity);



@override
bool operator ==(Object other) {
  final _this = this as JoinRequestsState;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is JoinRequestsState&&(identical(other.status, _this.status) || other.status == _this.status)&&const DeepCollectionEquality().equals(other.requests, _this.requests)&&const DeepCollectionEquality().equals(other.deciding, _this.deciding)&&(identical(other.notice, _this.notice) || other.notice == _this.notice)&&(identical(other.failure, _this.failure) || other.failure == _this.failure));
}


@override
int get hashCode {
  final _this = this as JoinRequestsState;
  return Object.hash(runtimeType,_this.status,const DeepCollectionEquality().hash(_this.requests),const DeepCollectionEquality().hash(_this.deciding),_this.notice,_this.failure);
}

@override
String toString() {
  final _this = this as JoinRequestsState;
  return 'JoinRequestsState(status: ${_this.status}, requests: ${_this.requests}, deciding: ${_this.deciding}, notice: ${_this.notice}, failure: ${_this.failure})';
}


}

/// @nodoc
abstract mixin class $JoinRequestsStateCopyWith<$Res>  {
  factory $JoinRequestsStateCopyWith(JoinRequestsState value, $Res Function(JoinRequestsState) _then) = _$JoinRequestsStateCopyWithImpl;
@useResult
$Res call({
 StateStatus status, List<JoinRequest> requests, Map<String, bool> deciding, JoinRequestNotice? notice, Failure? failure
});


$StateStatusCopyWith<$Res> get status;

}
/// @nodoc
class _$JoinRequestsStateCopyWithImpl<$Res>
    implements $JoinRequestsStateCopyWith<$Res> {
  _$JoinRequestsStateCopyWithImpl(this._self, this._then);

  final JoinRequestsState _self;
  final $Res Function(JoinRequestsState) _then;

/// Create a copy of JoinRequestsState
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? status = null,Object? requests = null,Object? deciding = null,Object? notice = freezed,Object? failure = freezed,}) {
  return _then(JoinRequestsState(
status: null == status ? _self.status : status // ignore: cast_nullable_to_non_nullable
as StateStatus,requests: null == requests ? _self.requests : requests // ignore: cast_nullable_to_non_nullable
as List<JoinRequest>,deciding: null == deciding ? _self.deciding : deciding // ignore: cast_nullable_to_non_nullable
as Map<String, bool>,notice: freezed == notice ? _self.notice : notice // ignore: cast_nullable_to_non_nullable
as JoinRequestNotice?,failure: freezed == failure ? _self.failure : failure // ignore: cast_nullable_to_non_nullable
as Failure?,
  ));
}
/// Create a copy of JoinRequestsState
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


class _JoinRequestsState implements JoinRequestsState {
  const _JoinRequestsState({this.status = const StateStatus.initial(),  List<JoinRequest> requests = const <JoinRequest>[],  Map<String, bool> deciding = const <String, bool>{}, this.notice, this.failure}): _requests = requests,_deciding = deciding;
  

@override@JsonKey() final  StateStatus status;
 final  List<JoinRequest> _requests;
@override@JsonKey() List<JoinRequest> get requests {
  if (_requests is EqualUnmodifiableListView) return _requests;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_requests);
}

/// Requests whose decision is on its way, by participation id: true for
/// an approval, false for a decline (the button that shows loading).
 final  Map<String, bool> _deciding;
/// Requests whose decision is on its way, by participation id: true for
/// an approval, false for a decline (the button that shows loading).
@override@JsonKey() Map<String, bool> get deciding {
  if (_deciding is EqualUnmodifiableMapView) return _deciding;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableMapView(_deciding);
}

@override final  JoinRequestNotice? notice;
/// The failure of the last decision.
@override final  Failure? failure;

/// Create a copy of JoinRequestsState
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$JoinRequestsStateCopyWith<_JoinRequestsState> get copyWith => __$JoinRequestsStateCopyWithImpl<_JoinRequestsState>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _JoinRequestsState&&(identical(other.status, status) || other.status == status)&&const DeepCollectionEquality().equals(other.requests, _requests)&&const DeepCollectionEquality().equals(other.deciding, _deciding)&&(identical(other.notice, notice) || other.notice == notice)&&(identical(other.failure, failure) || other.failure == failure));
}


@override
int get hashCode {
    return Object.hash(runtimeType,status,const DeepCollectionEquality().hash(_requests),const DeepCollectionEquality().hash(_deciding),notice,failure);
}

@override
String toString() {
    return 'JoinRequestsState(status: $status, requests: $requests, deciding: $deciding, notice: $notice, failure: $failure)';
}


}

/// @nodoc
abstract mixin class _$JoinRequestsStateCopyWith<$Res> implements $JoinRequestsStateCopyWith<$Res> {
  factory _$JoinRequestsStateCopyWith(_JoinRequestsState value, $Res Function(_JoinRequestsState) _then) = __$JoinRequestsStateCopyWithImpl;
@override @useResult
$Res call({
 StateStatus status, List<JoinRequest> requests, Map<String, bool> deciding, JoinRequestNotice? notice, Failure? failure
});


@override $StateStatusCopyWith<$Res> get status;

}
/// @nodoc
class __$JoinRequestsStateCopyWithImpl<$Res>
    implements _$JoinRequestsStateCopyWith<$Res> {
  __$JoinRequestsStateCopyWithImpl(this._self, this._then);

  final _JoinRequestsState _self;
  final $Res Function(_JoinRequestsState) _then;

/// Create a copy of JoinRequestsState
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? status = null,Object? requests = null,Object? deciding = null,Object? notice = freezed,Object? failure = freezed,}) {
  return _then(_JoinRequestsState(
status: null == status ? _self.status : status // ignore: cast_nullable_to_non_nullable
as StateStatus,requests: null == requests ? _self._requests : requests // ignore: cast_nullable_to_non_nullable
as List<JoinRequest>,deciding: null == deciding ? _self._deciding : deciding // ignore: cast_nullable_to_non_nullable
as Map<String, bool>,notice: freezed == notice ? _self.notice : notice // ignore: cast_nullable_to_non_nullable
as JoinRequestNotice?,failure: freezed == failure ? _self.failure : failure // ignore: cast_nullable_to_non_nullable
as Failure?,
  ));
}

/// Create a copy of JoinRequestsState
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
