// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'roster_bloc.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format off
T _$identity<T>(T value) => value;
/// @nodoc
mixin _$RosterEvent {





@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is RosterEvent);
}


@override
int get hashCode => runtimeType.hashCode;

@override
String toString() {
    return 'RosterEvent()';
}


}

/// @nodoc
class $RosterEventCopyWith<$Res>  {
$RosterEventCopyWith(RosterEvent _, $Res Function(RosterEvent) __);
}



/// @nodoc


class _Started implements RosterEvent {
  const _Started();
  






@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _Started);
}


@override
int get hashCode => runtimeType.hashCode;

@override
String toString() {
    return 'RosterEvent.started()';
}


}




/// @nodoc


class _ReleaseRequested implements RosterEvent {
  const _ReleaseRequested();
  






@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _ReleaseRequested);
}


@override
int get hashCode => runtimeType.hashCode;

@override
String toString() {
    return 'RosterEvent.releaseRequested()';
}


}




/// @nodoc
mixin _$RosterState {

 StateStatus get status; List<RosterEntry> get entries; StateStatus get releaseStatus; ReleaseResult? get released;
/// Create a copy of RosterState
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$RosterStateCopyWith<RosterState> get copyWith => _$RosterStateCopyWithImpl<RosterState>(this as RosterState, _$identity);



@override
bool operator ==(Object other) {
  final _this = this as RosterState;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is RosterState&&(identical(other.status, _this.status) || other.status == _this.status)&&const DeepCollectionEquality().equals(other.entries, _this.entries)&&(identical(other.releaseStatus, _this.releaseStatus) || other.releaseStatus == _this.releaseStatus)&&(identical(other.released, _this.released) || other.released == _this.released));
}


@override
int get hashCode {
  final _this = this as RosterState;
  return Object.hash(runtimeType,_this.status,const DeepCollectionEquality().hash(_this.entries),_this.releaseStatus,_this.released);
}

@override
String toString() {
  final _this = this as RosterState;
  return 'RosterState(status: ${_this.status}, entries: ${_this.entries}, releaseStatus: ${_this.releaseStatus}, released: ${_this.released})';
}


}

/// @nodoc
abstract mixin class $RosterStateCopyWith<$Res>  {
  factory $RosterStateCopyWith(RosterState value, $Res Function(RosterState) _then) = _$RosterStateCopyWithImpl;
@useResult
$Res call({
 StateStatus status, List<RosterEntry> entries, StateStatus releaseStatus, ReleaseResult? released
});


$StateStatusCopyWith<$Res> get status;$StateStatusCopyWith<$Res> get releaseStatus;

}
/// @nodoc
class _$RosterStateCopyWithImpl<$Res>
    implements $RosterStateCopyWith<$Res> {
  _$RosterStateCopyWithImpl(this._self, this._then);

  final RosterState _self;
  final $Res Function(RosterState) _then;

/// Create a copy of RosterState
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? status = null,Object? entries = null,Object? releaseStatus = null,Object? released = freezed,}) {
  return _then(RosterState(
status: null == status ? _self.status : status // ignore: cast_nullable_to_non_nullable
as StateStatus,entries: null == entries ? _self.entries : entries // ignore: cast_nullable_to_non_nullable
as List<RosterEntry>,releaseStatus: null == releaseStatus ? _self.releaseStatus : releaseStatus // ignore: cast_nullable_to_non_nullable
as StateStatus,released: freezed == released ? _self.released : released // ignore: cast_nullable_to_non_nullable
as ReleaseResult?,
  ));
}
/// Create a copy of RosterState
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$StateStatusCopyWith<$Res> get status {
  
  return $StateStatusCopyWith<$Res>(_self.status, (value) {
    return _then(_self.copyWith(status: value));
  });
}/// Create a copy of RosterState
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$StateStatusCopyWith<$Res> get releaseStatus {
  
  return $StateStatusCopyWith<$Res>(_self.releaseStatus, (value) {
    return _then(_self.copyWith(releaseStatus: value));
  });
}
}



/// @nodoc


class _RosterState extends RosterState {
  const _RosterState({this.status = const StateStatus.initial(),  List<RosterEntry> entries = const <RosterEntry>[], this.releaseStatus = const StateStatus.initial(), this.released}): _entries = entries,super._();
  

@override@JsonKey() final  StateStatus status;
 final  List<RosterEntry> _entries;
@override@JsonKey() List<RosterEntry> get entries {
  if (_entries is EqualUnmodifiableListView) return _entries;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_entries);
}

@override@JsonKey() final  StateStatus releaseStatus;
@override final  ReleaseResult? released;

/// Create a copy of RosterState
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$RosterStateCopyWith<_RosterState> get copyWith => __$RosterStateCopyWithImpl<_RosterState>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _RosterState&&(identical(other.status, status) || other.status == status)&&const DeepCollectionEquality().equals(other.entries, _entries)&&(identical(other.releaseStatus, releaseStatus) || other.releaseStatus == releaseStatus)&&(identical(other.released, released) || other.released == released));
}


@override
int get hashCode {
    return Object.hash(runtimeType,status,const DeepCollectionEquality().hash(_entries),releaseStatus,released);
}

@override
String toString() {
    return 'RosterState(status: $status, entries: $entries, releaseStatus: $releaseStatus, released: $released)';
}


}

/// @nodoc
abstract mixin class _$RosterStateCopyWith<$Res> implements $RosterStateCopyWith<$Res> {
  factory _$RosterStateCopyWith(_RosterState value, $Res Function(_RosterState) _then) = __$RosterStateCopyWithImpl;
@override @useResult
$Res call({
 StateStatus status, List<RosterEntry> entries, StateStatus releaseStatus, ReleaseResult? released
});


@override $StateStatusCopyWith<$Res> get status;@override $StateStatusCopyWith<$Res> get releaseStatus;

}
/// @nodoc
class __$RosterStateCopyWithImpl<$Res>
    implements _$RosterStateCopyWith<$Res> {
  __$RosterStateCopyWithImpl(this._self, this._then);

  final _RosterState _self;
  final $Res Function(_RosterState) _then;

/// Create a copy of RosterState
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? status = null,Object? entries = null,Object? releaseStatus = null,Object? released = freezed,}) {
  return _then(_RosterState(
status: null == status ? _self.status : status // ignore: cast_nullable_to_non_nullable
as StateStatus,entries: null == entries ? _self._entries : entries // ignore: cast_nullable_to_non_nullable
as List<RosterEntry>,releaseStatus: null == releaseStatus ? _self.releaseStatus : releaseStatus // ignore: cast_nullable_to_non_nullable
as StateStatus,released: freezed == released ? _self.released : released // ignore: cast_nullable_to_non_nullable
as ReleaseResult?,
  ));
}

/// Create a copy of RosterState
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$StateStatusCopyWith<$Res> get status {
  
  return $StateStatusCopyWith<$Res>(_self.status, (value) {
    return _then(_self.copyWith(status: value));
  });
}/// Create a copy of RosterState
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$StateStatusCopyWith<$Res> get releaseStatus {
  
  return $StateStatusCopyWith<$Res>(_self.releaseStatus, (value) {
    return _then(_self.copyWith(releaseStatus: value));
  });
}
}

// dart format on
