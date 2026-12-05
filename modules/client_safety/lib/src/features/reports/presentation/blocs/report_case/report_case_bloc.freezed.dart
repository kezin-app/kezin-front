// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'report_case_bloc.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format off
T _$identity<T>(T value) => value;
/// @nodoc
mixin _$ReportCaseEvent {





@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is ReportCaseEvent);
}


@override
int get hashCode => runtimeType.hashCode;

@override
String toString() {
    return 'ReportCaseEvent()';
}


}

/// @nodoc
class $ReportCaseEventCopyWith<$Res>  {
$ReportCaseEventCopyWith(ReportCaseEvent _, $Res Function(ReportCaseEvent) __);
}



/// @nodoc


class ReportCaseStarted implements ReportCaseEvent {
  const ReportCaseStarted();
  






@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is ReportCaseStarted);
}


@override
int get hashCode => runtimeType.hashCode;

@override
String toString() {
    return 'ReportCaseEvent.started()';
}


}




/// @nodoc
mixin _$ReportCaseState {

 StateStatus get status;/// Retry after a failed load is running: the error stays on screen
/// with its Retry button loading.
 bool get retrying; ReportCase? get reportCase;
/// Create a copy of ReportCaseState
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$ReportCaseStateCopyWith<ReportCaseState> get copyWith => _$ReportCaseStateCopyWithImpl<ReportCaseState>(this as ReportCaseState, _$identity);



@override
bool operator ==(Object other) {
  final _this = this as ReportCaseState;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is ReportCaseState&&(identical(other.status, _this.status) || other.status == _this.status)&&(identical(other.retrying, _this.retrying) || other.retrying == _this.retrying)&&(identical(other.reportCase, _this.reportCase) || other.reportCase == _this.reportCase));
}


@override
int get hashCode {
  final _this = this as ReportCaseState;
  return Object.hash(runtimeType,_this.status,_this.retrying,_this.reportCase);
}

@override
String toString() {
  final _this = this as ReportCaseState;
  return 'ReportCaseState(status: ${_this.status}, retrying: ${_this.retrying}, reportCase: ${_this.reportCase})';
}


}

/// @nodoc
abstract mixin class $ReportCaseStateCopyWith<$Res>  {
  factory $ReportCaseStateCopyWith(ReportCaseState value, $Res Function(ReportCaseState) _then) = _$ReportCaseStateCopyWithImpl;
@useResult
$Res call({
 StateStatus status, bool retrying, ReportCase? reportCase
});


$StateStatusCopyWith<$Res> get status;

}
/// @nodoc
class _$ReportCaseStateCopyWithImpl<$Res>
    implements $ReportCaseStateCopyWith<$Res> {
  _$ReportCaseStateCopyWithImpl(this._self, this._then);

  final ReportCaseState _self;
  final $Res Function(ReportCaseState) _then;

/// Create a copy of ReportCaseState
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? status = null,Object? retrying = null,Object? reportCase = freezed,}) {
  return _then(ReportCaseState(
status: null == status ? _self.status : status // ignore: cast_nullable_to_non_nullable
as StateStatus,retrying: null == retrying ? _self.retrying : retrying // ignore: cast_nullable_to_non_nullable
as bool,reportCase: freezed == reportCase ? _self.reportCase : reportCase // ignore: cast_nullable_to_non_nullable
as ReportCase?,
  ));
}
/// Create a copy of ReportCaseState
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


class _ReportCaseState implements ReportCaseState {
  const _ReportCaseState({this.status = const StateStatus.initial(), this.retrying = false, this.reportCase});
  

@override@JsonKey() final  StateStatus status;
/// Retry after a failed load is running: the error stays on screen
/// with its Retry button loading.
@override@JsonKey() final  bool retrying;
@override final  ReportCase? reportCase;

/// Create a copy of ReportCaseState
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$ReportCaseStateCopyWith<_ReportCaseState> get copyWith => __$ReportCaseStateCopyWithImpl<_ReportCaseState>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _ReportCaseState&&(identical(other.status, status) || other.status == status)&&(identical(other.retrying, retrying) || other.retrying == retrying)&&(identical(other.reportCase, reportCase) || other.reportCase == reportCase));
}


@override
int get hashCode {
    return Object.hash(runtimeType,status,retrying,reportCase);
}

@override
String toString() {
    return 'ReportCaseState(status: $status, retrying: $retrying, reportCase: $reportCase)';
}


}

/// @nodoc
abstract mixin class _$ReportCaseStateCopyWith<$Res> implements $ReportCaseStateCopyWith<$Res> {
  factory _$ReportCaseStateCopyWith(_ReportCaseState value, $Res Function(_ReportCaseState) _then) = __$ReportCaseStateCopyWithImpl;
@override @useResult
$Res call({
 StateStatus status, bool retrying, ReportCase? reportCase
});


@override $StateStatusCopyWith<$Res> get status;

}
/// @nodoc
class __$ReportCaseStateCopyWithImpl<$Res>
    implements _$ReportCaseStateCopyWith<$Res> {
  __$ReportCaseStateCopyWithImpl(this._self, this._then);

  final _ReportCaseState _self;
  final $Res Function(_ReportCaseState) _then;

/// Create a copy of ReportCaseState
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? status = null,Object? retrying = null,Object? reportCase = freezed,}) {
  return _then(_ReportCaseState(
status: null == status ? _self.status : status // ignore: cast_nullable_to_non_nullable
as StateStatus,retrying: null == retrying ? _self.retrying : retrying // ignore: cast_nullable_to_non_nullable
as bool,reportCase: freezed == reportCase ? _self.reportCase : reportCase // ignore: cast_nullable_to_non_nullable
as ReportCase?,
  ));
}

/// Create a copy of ReportCaseState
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
