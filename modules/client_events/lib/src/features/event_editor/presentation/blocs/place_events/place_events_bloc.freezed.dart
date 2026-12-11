// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'place_events_bloc.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format off
T _$identity<T>(T value) => value;
/// @nodoc
mixin _$PlaceEventsEvent {





@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is PlaceEventsEvent);
}


@override
int get hashCode => runtimeType.hashCode;

@override
String toString() {
    return 'PlaceEventsEvent()';
}


}

/// @nodoc
class $PlaceEventsEventCopyWith<$Res>  {
$PlaceEventsEventCopyWith(PlaceEventsEvent _, $Res Function(PlaceEventsEvent) __);
}



/// @nodoc


class PlaceEventsRequested implements PlaceEventsEvent {
  const PlaceEventsRequested();
  






@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is PlaceEventsRequested);
}


@override
int get hashCode => runtimeType.hashCode;

@override
String toString() {
    return 'PlaceEventsEvent.requested()';
}


}




/// @nodoc


class PlaceEventsSaveToggled implements PlaceEventsEvent {
  const PlaceEventsSaveToggled(this.eventId, {required this.saved});
  

 final  String eventId;
 final  bool saved;

/// Create a copy of PlaceEventsEvent
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$PlaceEventsSaveToggledCopyWith<PlaceEventsSaveToggled> get copyWith => _$PlaceEventsSaveToggledCopyWithImpl<PlaceEventsSaveToggled>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is PlaceEventsSaveToggled&&(identical(other.eventId, eventId) || other.eventId == eventId)&&(identical(other.saved, saved) || other.saved == saved));
}


@override
int get hashCode {
    return Object.hash(runtimeType,eventId,saved);
}

@override
String toString() {
    return 'PlaceEventsEvent.saveToggled(eventId: $eventId, saved: $saved)';
}


}

/// @nodoc
abstract mixin class $PlaceEventsSaveToggledCopyWith<$Res> implements $PlaceEventsEventCopyWith<$Res> {
  factory $PlaceEventsSaveToggledCopyWith(PlaceEventsSaveToggled value, $Res Function(PlaceEventsSaveToggled) _then) = _$PlaceEventsSaveToggledCopyWithImpl;
@useResult
$Res call({
 String eventId, bool saved
});




}
/// @nodoc
class _$PlaceEventsSaveToggledCopyWithImpl<$Res>
    implements $PlaceEventsSaveToggledCopyWith<$Res> {
  _$PlaceEventsSaveToggledCopyWithImpl(this._self, this._then);

  final PlaceEventsSaveToggled _self;
  final $Res Function(PlaceEventsSaveToggled) _then;

/// Create a copy of PlaceEventsEvent
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') $Res call({Object? eventId = null,Object? saved = null,}) {
  return _then(PlaceEventsSaveToggled(
null == eventId ? _self.eventId : eventId // ignore: cast_nullable_to_non_nullable
as String,saved: null == saved ? _self.saved : saved // ignore: cast_nullable_to_non_nullable
as bool,
  ));
}


}

/// @nodoc
mixin _$PlaceEventsState {

/// The loaded events, nearest start first; empty until the first page
/// arrives, when it fails and when the place has none.
 List<PlaceEvent> get events;/// The last loaded page; 0 before the first one.
 int get page; bool get hasNext; int get total;/// The saved state of the cards toggled here, by event id; it wins over
/// the state the card was loaded with.
 Map<String, bool> get saved;/// The events whose save runs; another tap on them is dropped.
 Set<String> get savesInProgress;/// Whether the failed change was a save (true) or a removal (false).
 bool get failedToSave;/// Counts failed saves: each shows one Snackbar.
 int get saveFailureSerial;
/// Create a copy of PlaceEventsState
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$PlaceEventsStateCopyWith<PlaceEventsState> get copyWith => _$PlaceEventsStateCopyWithImpl<PlaceEventsState>(this as PlaceEventsState, _$identity);



@override
bool operator ==(Object other) {
  final _this = this as PlaceEventsState;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is PlaceEventsState&&const DeepCollectionEquality().equals(other.events, _this.events)&&(identical(other.page, _this.page) || other.page == _this.page)&&(identical(other.hasNext, _this.hasNext) || other.hasNext == _this.hasNext)&&(identical(other.total, _this.total) || other.total == _this.total)&&const DeepCollectionEquality().equals(other.saved, _this.saved)&&const DeepCollectionEquality().equals(other.savesInProgress, _this.savesInProgress)&&(identical(other.failedToSave, _this.failedToSave) || other.failedToSave == _this.failedToSave)&&(identical(other.saveFailureSerial, _this.saveFailureSerial) || other.saveFailureSerial == _this.saveFailureSerial));
}


@override
int get hashCode {
  final _this = this as PlaceEventsState;
  return Object.hash(runtimeType,const DeepCollectionEquality().hash(_this.events),_this.page,_this.hasNext,_this.total,const DeepCollectionEquality().hash(_this.saved),const DeepCollectionEquality().hash(_this.savesInProgress),_this.failedToSave,_this.saveFailureSerial);
}

@override
String toString() {
  final _this = this as PlaceEventsState;
  return 'PlaceEventsState(events: ${_this.events}, page: ${_this.page}, hasNext: ${_this.hasNext}, total: ${_this.total}, saved: ${_this.saved}, savesInProgress: ${_this.savesInProgress}, failedToSave: ${_this.failedToSave}, saveFailureSerial: ${_this.saveFailureSerial})';
}


}

/// @nodoc
abstract mixin class $PlaceEventsStateCopyWith<$Res>  {
  factory $PlaceEventsStateCopyWith(PlaceEventsState value, $Res Function(PlaceEventsState) _then) = _$PlaceEventsStateCopyWithImpl;
@useResult
$Res call({
 List<PlaceEvent> events, int page, bool hasNext, int total, Map<String, bool> saved, Set<String> savesInProgress, bool failedToSave, int saveFailureSerial
});




}
/// @nodoc
class _$PlaceEventsStateCopyWithImpl<$Res>
    implements $PlaceEventsStateCopyWith<$Res> {
  _$PlaceEventsStateCopyWithImpl(this._self, this._then);

  final PlaceEventsState _self;
  final $Res Function(PlaceEventsState) _then;

/// Create a copy of PlaceEventsState
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? events = null,Object? page = null,Object? hasNext = null,Object? total = null,Object? saved = null,Object? savesInProgress = null,Object? failedToSave = null,Object? saveFailureSerial = null,}) {
  return _then(PlaceEventsState(
events: null == events ? _self.events : events // ignore: cast_nullable_to_non_nullable
as List<PlaceEvent>,page: null == page ? _self.page : page // ignore: cast_nullable_to_non_nullable
as int,hasNext: null == hasNext ? _self.hasNext : hasNext // ignore: cast_nullable_to_non_nullable
as bool,total: null == total ? _self.total : total // ignore: cast_nullable_to_non_nullable
as int,saved: null == saved ? _self.saved : saved // ignore: cast_nullable_to_non_nullable
as Map<String, bool>,savesInProgress: null == savesInProgress ? _self.savesInProgress : savesInProgress // ignore: cast_nullable_to_non_nullable
as Set<String>,failedToSave: null == failedToSave ? _self.failedToSave : failedToSave // ignore: cast_nullable_to_non_nullable
as bool,saveFailureSerial: null == saveFailureSerial ? _self.saveFailureSerial : saveFailureSerial // ignore: cast_nullable_to_non_nullable
as int,
  ));
}

}



/// @nodoc


class _PlaceEventsState implements PlaceEventsState {
  const _PlaceEventsState({ List<PlaceEvent> events = const <PlaceEvent>[], this.page = 0, this.hasNext = true, this.total = 0,  Map<String, bool> saved = const <String, bool>{},  Set<String> savesInProgress = const <String>{}, this.failedToSave = true, this.saveFailureSerial = 0}): _events = events,_saved = saved,_savesInProgress = savesInProgress;
  

/// The loaded events, nearest start first; empty until the first page
/// arrives, when it fails and when the place has none.
 final  List<PlaceEvent> _events;
/// The loaded events, nearest start first; empty until the first page
/// arrives, when it fails and when the place has none.
@override@JsonKey() List<PlaceEvent> get events {
  if (_events is EqualUnmodifiableListView) return _events;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_events);
}

/// The last loaded page; 0 before the first one.
@override@JsonKey() final  int page;
@override@JsonKey() final  bool hasNext;
@override@JsonKey() final  int total;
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
 final  Set<String> _savesInProgress;
/// The events whose save runs; another tap on them is dropped.
@override@JsonKey() Set<String> get savesInProgress {
  if (_savesInProgress is EqualUnmodifiableSetView) return _savesInProgress;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableSetView(_savesInProgress);
}

/// Whether the failed change was a save (true) or a removal (false).
@override@JsonKey() final  bool failedToSave;
/// Counts failed saves: each shows one Snackbar.
@override@JsonKey() final  int saveFailureSerial;

/// Create a copy of PlaceEventsState
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$PlaceEventsStateCopyWith<_PlaceEventsState> get copyWith => __$PlaceEventsStateCopyWithImpl<_PlaceEventsState>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _PlaceEventsState&&const DeepCollectionEquality().equals(other.events, _events)&&(identical(other.page, page) || other.page == page)&&(identical(other.hasNext, hasNext) || other.hasNext == hasNext)&&(identical(other.total, total) || other.total == total)&&const DeepCollectionEquality().equals(other.saved, _saved)&&const DeepCollectionEquality().equals(other.savesInProgress, _savesInProgress)&&(identical(other.failedToSave, failedToSave) || other.failedToSave == failedToSave)&&(identical(other.saveFailureSerial, saveFailureSerial) || other.saveFailureSerial == saveFailureSerial));
}


@override
int get hashCode {
    return Object.hash(runtimeType,const DeepCollectionEquality().hash(_events),page,hasNext,total,const DeepCollectionEquality().hash(_saved),const DeepCollectionEquality().hash(_savesInProgress),failedToSave,saveFailureSerial);
}

@override
String toString() {
    return 'PlaceEventsState(events: $events, page: $page, hasNext: $hasNext, total: $total, saved: $saved, savesInProgress: $savesInProgress, failedToSave: $failedToSave, saveFailureSerial: $saveFailureSerial)';
}


}

/// @nodoc
abstract mixin class _$PlaceEventsStateCopyWith<$Res> implements $PlaceEventsStateCopyWith<$Res> {
  factory _$PlaceEventsStateCopyWith(_PlaceEventsState value, $Res Function(_PlaceEventsState) _then) = __$PlaceEventsStateCopyWithImpl;
@override @useResult
$Res call({
 List<PlaceEvent> events, int page, bool hasNext, int total, Map<String, bool> saved, Set<String> savesInProgress, bool failedToSave, int saveFailureSerial
});




}
/// @nodoc
class __$PlaceEventsStateCopyWithImpl<$Res>
    implements _$PlaceEventsStateCopyWith<$Res> {
  __$PlaceEventsStateCopyWithImpl(this._self, this._then);

  final _PlaceEventsState _self;
  final $Res Function(_PlaceEventsState) _then;

/// Create a copy of PlaceEventsState
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? events = null,Object? page = null,Object? hasNext = null,Object? total = null,Object? saved = null,Object? savesInProgress = null,Object? failedToSave = null,Object? saveFailureSerial = null,}) {
  return _then(_PlaceEventsState(
events: null == events ? _self._events : events // ignore: cast_nullable_to_non_nullable
as List<PlaceEvent>,page: null == page ? _self.page : page // ignore: cast_nullable_to_non_nullable
as int,hasNext: null == hasNext ? _self.hasNext : hasNext // ignore: cast_nullable_to_non_nullable
as bool,total: null == total ? _self.total : total // ignore: cast_nullable_to_non_nullable
as int,saved: null == saved ? _self._saved : saved // ignore: cast_nullable_to_non_nullable
as Map<String, bool>,savesInProgress: null == savesInProgress ? _self._savesInProgress : savesInProgress // ignore: cast_nullable_to_non_nullable
as Set<String>,failedToSave: null == failedToSave ? _self.failedToSave : failedToSave // ignore: cast_nullable_to_non_nullable
as bool,saveFailureSerial: null == saveFailureSerial ? _self.saveFailureSerial : saveFailureSerial // ignore: cast_nullable_to_non_nullable
as int,
  ));
}


}

// dart format on
