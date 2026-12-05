// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'feed_save_bloc.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format off
T _$identity<T>(T value) => value;
/// @nodoc
mixin _$FeedSaveEvent {

 String get eventId; bool get saved;
/// Create a copy of FeedSaveEvent
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$FeedSaveEventCopyWith<FeedSaveEvent> get copyWith => _$FeedSaveEventCopyWithImpl<FeedSaveEvent>(this as FeedSaveEvent, _$identity);



@override
bool operator ==(Object other) {
  final _this = this as FeedSaveEvent;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is FeedSaveEvent&&(identical(other.eventId, _this.eventId) || other.eventId == _this.eventId)&&(identical(other.saved, _this.saved) || other.saved == _this.saved));
}


@override
int get hashCode {
  final _this = this as FeedSaveEvent;
  return Object.hash(runtimeType,_this.eventId,_this.saved);
}

@override
String toString() {
  final _this = this as FeedSaveEvent;
  return 'FeedSaveEvent(eventId: ${_this.eventId}, saved: ${_this.saved})';
}


}

/// @nodoc
abstract mixin class $FeedSaveEventCopyWith<$Res>  {
  factory $FeedSaveEventCopyWith(FeedSaveEvent value, $Res Function(FeedSaveEvent) _then) = _$FeedSaveEventCopyWithImpl;
@useResult
$Res call({
 String eventId, bool saved
});




}
/// @nodoc
class _$FeedSaveEventCopyWithImpl<$Res>
    implements $FeedSaveEventCopyWith<$Res> {
  _$FeedSaveEventCopyWithImpl(this._self, this._then);

  final FeedSaveEvent _self;
  final $Res Function(FeedSaveEvent) _then;

/// Create a copy of FeedSaveEvent
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? eventId = null,Object? saved = null,}) {
  return _then(FeedSaveEvent.toggled(
null == eventId ? _self.eventId : eventId // ignore: cast_nullable_to_non_nullable
as String,saved: null == saved ? _self.saved : saved // ignore: cast_nullable_to_non_nullable
as bool,
  ));
}

}



/// @nodoc


class FeedSaveToggled implements FeedSaveEvent {
  const FeedSaveToggled(this.eventId, {required this.saved});
  

@override final  String eventId;
@override final  bool saved;

/// Create a copy of FeedSaveEvent
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$FeedSaveToggledCopyWith<FeedSaveToggled> get copyWith => _$FeedSaveToggledCopyWithImpl<FeedSaveToggled>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is FeedSaveToggled&&(identical(other.eventId, eventId) || other.eventId == eventId)&&(identical(other.saved, saved) || other.saved == saved));
}


@override
int get hashCode {
    return Object.hash(runtimeType,eventId,saved);
}

@override
String toString() {
    return 'FeedSaveEvent.toggled(eventId: $eventId, saved: $saved)';
}


}

/// @nodoc
abstract mixin class $FeedSaveToggledCopyWith<$Res> implements $FeedSaveEventCopyWith<$Res> {
  factory $FeedSaveToggledCopyWith(FeedSaveToggled value, $Res Function(FeedSaveToggled) _then) = _$FeedSaveToggledCopyWithImpl;
@override @useResult
$Res call({
 String eventId, bool saved
});




}
/// @nodoc
class _$FeedSaveToggledCopyWithImpl<$Res>
    implements $FeedSaveToggledCopyWith<$Res> {
  _$FeedSaveToggledCopyWithImpl(this._self, this._then);

  final FeedSaveToggled _self;
  final $Res Function(FeedSaveToggled) _then;

/// Create a copy of FeedSaveEvent
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? eventId = null,Object? saved = null,}) {
  return _then(FeedSaveToggled(
null == eventId ? _self.eventId : eventId // ignore: cast_nullable_to_non_nullable
as String,saved: null == saved ? _self.saved : saved // ignore: cast_nullable_to_non_nullable
as bool,
  ));
}


}

/// @nodoc
mixin _$FeedSaveState {

/// The saved state of the cards toggled here, by event id; it wins over
/// the state the card was loaded with.
 Map<String, bool> get saved;/// The events whose save runs; another tap on them is dropped.
 Set<String> get busy;/// Whether the failed change was a save (true) or a removal (false).
 bool get failedToSave;/// Counts failures: each shows one Snackbar.
 int get failureSerial;
/// Create a copy of FeedSaveState
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$FeedSaveStateCopyWith<FeedSaveState> get copyWith => _$FeedSaveStateCopyWithImpl<FeedSaveState>(this as FeedSaveState, _$identity);



@override
bool operator ==(Object other) {
  final _this = this as FeedSaveState;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is FeedSaveState&&const DeepCollectionEquality().equals(other.saved, _this.saved)&&const DeepCollectionEquality().equals(other.busy, _this.busy)&&(identical(other.failedToSave, _this.failedToSave) || other.failedToSave == _this.failedToSave)&&(identical(other.failureSerial, _this.failureSerial) || other.failureSerial == _this.failureSerial));
}


@override
int get hashCode {
  final _this = this as FeedSaveState;
  return Object.hash(runtimeType,const DeepCollectionEquality().hash(_this.saved),const DeepCollectionEquality().hash(_this.busy),_this.failedToSave,_this.failureSerial);
}

@override
String toString() {
  final _this = this as FeedSaveState;
  return 'FeedSaveState(saved: ${_this.saved}, busy: ${_this.busy}, failedToSave: ${_this.failedToSave}, failureSerial: ${_this.failureSerial})';
}


}

/// @nodoc
abstract mixin class $FeedSaveStateCopyWith<$Res>  {
  factory $FeedSaveStateCopyWith(FeedSaveState value, $Res Function(FeedSaveState) _then) = _$FeedSaveStateCopyWithImpl;
@useResult
$Res call({
 Map<String, bool> saved, Set<String> busy, bool failedToSave, int failureSerial
});




}
/// @nodoc
class _$FeedSaveStateCopyWithImpl<$Res>
    implements $FeedSaveStateCopyWith<$Res> {
  _$FeedSaveStateCopyWithImpl(this._self, this._then);

  final FeedSaveState _self;
  final $Res Function(FeedSaveState) _then;

/// Create a copy of FeedSaveState
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? saved = null,Object? busy = null,Object? failedToSave = null,Object? failureSerial = null,}) {
  return _then(FeedSaveState(
saved: null == saved ? _self.saved : saved // ignore: cast_nullable_to_non_nullable
as Map<String, bool>,busy: null == busy ? _self.busy : busy // ignore: cast_nullable_to_non_nullable
as Set<String>,failedToSave: null == failedToSave ? _self.failedToSave : failedToSave // ignore: cast_nullable_to_non_nullable
as bool,failureSerial: null == failureSerial ? _self.failureSerial : failureSerial // ignore: cast_nullable_to_non_nullable
as int,
  ));
}

}



/// @nodoc


class _FeedSaveState implements FeedSaveState {
  const _FeedSaveState({ Map<String, bool> saved = const <String, bool>{},  Set<String> busy = const <String>{}, this.failedToSave = true, this.failureSerial = 0}): _saved = saved,_busy = busy;
  

/// The saved state of the cards toggled here, by event id; it wins over
/// the state the card was loaded with.
 final  Map<String, bool> _saved;
/// The saved state of the cards toggled here, by event id; it wins over
/// the state the card was loaded with.
@override@JsonKey() Map<String, bool> get saved {
  if (_saved is EqualUnmodifiableMapView) return _saved;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableMapView(_saved);
}

/// The events whose save runs; another tap on them is dropped.
 final  Set<String> _busy;
/// The events whose save runs; another tap on them is dropped.
@override@JsonKey() Set<String> get busy {
  if (_busy is EqualUnmodifiableSetView) return _busy;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableSetView(_busy);
}

/// Whether the failed change was a save (true) or a removal (false).
@override@JsonKey() final  bool failedToSave;
/// Counts failures: each shows one Snackbar.
@override@JsonKey() final  int failureSerial;

/// Create a copy of FeedSaveState
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$FeedSaveStateCopyWith<_FeedSaveState> get copyWith => __$FeedSaveStateCopyWithImpl<_FeedSaveState>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _FeedSaveState&&const DeepCollectionEquality().equals(other.saved, _saved)&&const DeepCollectionEquality().equals(other.busy, _busy)&&(identical(other.failedToSave, failedToSave) || other.failedToSave == failedToSave)&&(identical(other.failureSerial, failureSerial) || other.failureSerial == failureSerial));
}


@override
int get hashCode {
    return Object.hash(runtimeType,const DeepCollectionEquality().hash(_saved),const DeepCollectionEquality().hash(_busy),failedToSave,failureSerial);
}

@override
String toString() {
    return 'FeedSaveState(saved: $saved, busy: $busy, failedToSave: $failedToSave, failureSerial: $failureSerial)';
}


}

/// @nodoc
abstract mixin class _$FeedSaveStateCopyWith<$Res> implements $FeedSaveStateCopyWith<$Res> {
  factory _$FeedSaveStateCopyWith(_FeedSaveState value, $Res Function(_FeedSaveState) _then) = __$FeedSaveStateCopyWithImpl;
@override @useResult
$Res call({
 Map<String, bool> saved, Set<String> busy, bool failedToSave, int failureSerial
});




}
/// @nodoc
class __$FeedSaveStateCopyWithImpl<$Res>
    implements _$FeedSaveStateCopyWith<$Res> {
  __$FeedSaveStateCopyWithImpl(this._self, this._then);

  final _FeedSaveState _self;
  final $Res Function(_FeedSaveState) _then;

/// Create a copy of FeedSaveState
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? saved = null,Object? busy = null,Object? failedToSave = null,Object? failureSerial = null,}) {
  return _then(_FeedSaveState(
saved: null == saved ? _self._saved : saved // ignore: cast_nullable_to_non_nullable
as Map<String, bool>,busy: null == busy ? _self._busy : busy // ignore: cast_nullable_to_non_nullable
as Set<String>,failedToSave: null == failedToSave ? _self.failedToSave : failedToSave // ignore: cast_nullable_to_non_nullable
as bool,failureSerial: null == failureSerial ? _self.failureSerial : failureSerial // ignore: cast_nullable_to_non_nullable
as int,
  ));
}


}

// dart format on
