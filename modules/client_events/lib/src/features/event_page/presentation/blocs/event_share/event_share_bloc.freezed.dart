// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'event_share_bloc.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format off
T _$identity<T>(T value) => value;
/// @nodoc
mixin _$EventShareEvent {

 String get title; bool get isGuest; String get languageCode; String? get categoryId; String? get eventType;
/// Create a copy of EventShareEvent
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$EventShareEventCopyWith<EventShareEvent> get copyWith => _$EventShareEventCopyWithImpl<EventShareEvent>(this as EventShareEvent, _$identity);



@override
bool operator ==(Object other) {
  final _this = this as EventShareEvent;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is EventShareEvent&&(identical(other.title, _this.title) || other.title == _this.title)&&(identical(other.isGuest, _this.isGuest) || other.isGuest == _this.isGuest)&&(identical(other.languageCode, _this.languageCode) || other.languageCode == _this.languageCode)&&(identical(other.categoryId, _this.categoryId) || other.categoryId == _this.categoryId)&&(identical(other.eventType, _this.eventType) || other.eventType == _this.eventType));
}


@override
int get hashCode {
  final _this = this as EventShareEvent;
  return Object.hash(runtimeType,_this.title,_this.isGuest,_this.languageCode,_this.categoryId,_this.eventType);
}

@override
String toString() {
  final _this = this as EventShareEvent;
  return 'EventShareEvent(title: ${_this.title}, isGuest: ${_this.isGuest}, languageCode: ${_this.languageCode}, categoryId: ${_this.categoryId}, eventType: ${_this.eventType})';
}


}

/// @nodoc
abstract mixin class $EventShareEventCopyWith<$Res>  {
  factory $EventShareEventCopyWith(EventShareEvent value, $Res Function(EventShareEvent) _then) = _$EventShareEventCopyWithImpl;
@useResult
$Res call({
 String title, bool isGuest, String languageCode, String? categoryId, String? eventType
});




}
/// @nodoc
class _$EventShareEventCopyWithImpl<$Res>
    implements $EventShareEventCopyWith<$Res> {
  _$EventShareEventCopyWithImpl(this._self, this._then);

  final EventShareEvent _self;
  final $Res Function(EventShareEvent) _then;

/// Create a copy of EventShareEvent
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? title = null,Object? isGuest = null,Object? languageCode = null,Object? categoryId = freezed,Object? eventType = freezed,}) {
  return _then(EventShareEvent.pressed(
title: null == title ? _self.title : title // ignore: cast_nullable_to_non_nullable
as String,isGuest: null == isGuest ? _self.isGuest : isGuest // ignore: cast_nullable_to_non_nullable
as bool,languageCode: null == languageCode ? _self.languageCode : languageCode // ignore: cast_nullable_to_non_nullable
as String,categoryId: freezed == categoryId ? _self.categoryId : categoryId // ignore: cast_nullable_to_non_nullable
as String?,eventType: freezed == eventType ? _self.eventType : eventType // ignore: cast_nullable_to_non_nullable
as String?,
  ));
}

}



/// @nodoc


class EventSharePressed implements EventShareEvent {
  const EventSharePressed({required this.title, required this.isGuest, required this.languageCode, this.categoryId, this.eventType});
  

@override final  String title;
@override final  bool isGuest;
@override final  String languageCode;
@override final  String? categoryId;
@override final  String? eventType;

/// Create a copy of EventShareEvent
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$EventSharePressedCopyWith<EventSharePressed> get copyWith => _$EventSharePressedCopyWithImpl<EventSharePressed>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is EventSharePressed&&(identical(other.title, title) || other.title == title)&&(identical(other.isGuest, isGuest) || other.isGuest == isGuest)&&(identical(other.languageCode, languageCode) || other.languageCode == languageCode)&&(identical(other.categoryId, categoryId) || other.categoryId == categoryId)&&(identical(other.eventType, eventType) || other.eventType == eventType));
}


@override
int get hashCode {
    return Object.hash(runtimeType,title,isGuest,languageCode,categoryId,eventType);
}

@override
String toString() {
    return 'EventShareEvent.pressed(title: $title, isGuest: $isGuest, languageCode: $languageCode, categoryId: $categoryId, eventType: $eventType)';
}


}

/// @nodoc
abstract mixin class $EventSharePressedCopyWith<$Res> implements $EventShareEventCopyWith<$Res> {
  factory $EventSharePressedCopyWith(EventSharePressed value, $Res Function(EventSharePressed) _then) = _$EventSharePressedCopyWithImpl;
@override @useResult
$Res call({
 String title, bool isGuest, String languageCode, String? categoryId, String? eventType
});




}
/// @nodoc
class _$EventSharePressedCopyWithImpl<$Res>
    implements $EventSharePressedCopyWith<$Res> {
  _$EventSharePressedCopyWithImpl(this._self, this._then);

  final EventSharePressed _self;
  final $Res Function(EventSharePressed) _then;

/// Create a copy of EventShareEvent
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? title = null,Object? isGuest = null,Object? languageCode = null,Object? categoryId = freezed,Object? eventType = freezed,}) {
  return _then(EventSharePressed(
title: null == title ? _self.title : title // ignore: cast_nullable_to_non_nullable
as String,isGuest: null == isGuest ? _self.isGuest : isGuest // ignore: cast_nullable_to_non_nullable
as bool,languageCode: null == languageCode ? _self.languageCode : languageCode // ignore: cast_nullable_to_non_nullable
as String,categoryId: freezed == categoryId ? _self.categoryId : categoryId // ignore: cast_nullable_to_non_nullable
as String?,eventType: freezed == eventType ? _self.eventType : eventType // ignore: cast_nullable_to_non_nullable
as String?,
  ));
}


}

/// @nodoc
mixin _$EventShareState {

 bool get running;/// The Private Event has no link; [needsLinkSerial] changes with each
/// such answer so it shows again.
 ShareNeedsLink? get needsLink; int get needsLinkSerial; Failure? get failure; int get failureSerial;
/// Create a copy of EventShareState
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$EventShareStateCopyWith<EventShareState> get copyWith => _$EventShareStateCopyWithImpl<EventShareState>(this as EventShareState, _$identity);



@override
bool operator ==(Object other) {
  final _this = this as EventShareState;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is EventShareState&&(identical(other.running, _this.running) || other.running == _this.running)&&(identical(other.needsLink, _this.needsLink) || other.needsLink == _this.needsLink)&&(identical(other.needsLinkSerial, _this.needsLinkSerial) || other.needsLinkSerial == _this.needsLinkSerial)&&(identical(other.failure, _this.failure) || other.failure == _this.failure)&&(identical(other.failureSerial, _this.failureSerial) || other.failureSerial == _this.failureSerial));
}


@override
int get hashCode {
  final _this = this as EventShareState;
  return Object.hash(runtimeType,_this.running,_this.needsLink,_this.needsLinkSerial,_this.failure,_this.failureSerial);
}

@override
String toString() {
  final _this = this as EventShareState;
  return 'EventShareState(running: ${_this.running}, needsLink: ${_this.needsLink}, needsLinkSerial: ${_this.needsLinkSerial}, failure: ${_this.failure}, failureSerial: ${_this.failureSerial})';
}


}

/// @nodoc
abstract mixin class $EventShareStateCopyWith<$Res>  {
  factory $EventShareStateCopyWith(EventShareState value, $Res Function(EventShareState) _then) = _$EventShareStateCopyWithImpl;
@useResult
$Res call({
 bool running, ShareNeedsLink? needsLink, int needsLinkSerial, Failure? failure, int failureSerial
});




}
/// @nodoc
class _$EventShareStateCopyWithImpl<$Res>
    implements $EventShareStateCopyWith<$Res> {
  _$EventShareStateCopyWithImpl(this._self, this._then);

  final EventShareState _self;
  final $Res Function(EventShareState) _then;

/// Create a copy of EventShareState
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? running = null,Object? needsLink = freezed,Object? needsLinkSerial = null,Object? failure = freezed,Object? failureSerial = null,}) {
  return _then(EventShareState(
running: null == running ? _self.running : running // ignore: cast_nullable_to_non_nullable
as bool,needsLink: freezed == needsLink ? _self.needsLink : needsLink // ignore: cast_nullable_to_non_nullable
as ShareNeedsLink?,needsLinkSerial: null == needsLinkSerial ? _self.needsLinkSerial : needsLinkSerial // ignore: cast_nullable_to_non_nullable
as int,failure: freezed == failure ? _self.failure : failure // ignore: cast_nullable_to_non_nullable
as Failure?,failureSerial: null == failureSerial ? _self.failureSerial : failureSerial // ignore: cast_nullable_to_non_nullable
as int,
  ));
}

}



/// @nodoc


class _EventShareState implements EventShareState {
  const _EventShareState({this.running = false, this.needsLink, this.needsLinkSerial = 0, this.failure, this.failureSerial = 0});
  

@override@JsonKey() final  bool running;
/// The Private Event has no link; [needsLinkSerial] changes with each
/// such answer so it shows again.
@override final  ShareNeedsLink? needsLink;
@override@JsonKey() final  int needsLinkSerial;
@override final  Failure? failure;
@override@JsonKey() final  int failureSerial;

/// Create a copy of EventShareState
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$EventShareStateCopyWith<_EventShareState> get copyWith => __$EventShareStateCopyWithImpl<_EventShareState>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _EventShareState&&(identical(other.running, running) || other.running == running)&&(identical(other.needsLink, needsLink) || other.needsLink == needsLink)&&(identical(other.needsLinkSerial, needsLinkSerial) || other.needsLinkSerial == needsLinkSerial)&&(identical(other.failure, failure) || other.failure == failure)&&(identical(other.failureSerial, failureSerial) || other.failureSerial == failureSerial));
}


@override
int get hashCode {
    return Object.hash(runtimeType,running,needsLink,needsLinkSerial,failure,failureSerial);
}

@override
String toString() {
    return 'EventShareState(running: $running, needsLink: $needsLink, needsLinkSerial: $needsLinkSerial, failure: $failure, failureSerial: $failureSerial)';
}


}

/// @nodoc
abstract mixin class _$EventShareStateCopyWith<$Res> implements $EventShareStateCopyWith<$Res> {
  factory _$EventShareStateCopyWith(_EventShareState value, $Res Function(_EventShareState) _then) = __$EventShareStateCopyWithImpl;
@override @useResult
$Res call({
 bool running, ShareNeedsLink? needsLink, int needsLinkSerial, Failure? failure, int failureSerial
});




}
/// @nodoc
class __$EventShareStateCopyWithImpl<$Res>
    implements _$EventShareStateCopyWith<$Res> {
  __$EventShareStateCopyWithImpl(this._self, this._then);

  final _EventShareState _self;
  final $Res Function(_EventShareState) _then;

/// Create a copy of EventShareState
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? running = null,Object? needsLink = freezed,Object? needsLinkSerial = null,Object? failure = freezed,Object? failureSerial = null,}) {
  return _then(_EventShareState(
running: null == running ? _self.running : running // ignore: cast_nullable_to_non_nullable
as bool,needsLink: freezed == needsLink ? _self.needsLink : needsLink // ignore: cast_nullable_to_non_nullable
as ShareNeedsLink?,needsLinkSerial: null == needsLinkSerial ? _self.needsLinkSerial : needsLinkSerial // ignore: cast_nullable_to_non_nullable
as int,failure: freezed == failure ? _self.failure : failure // ignore: cast_nullable_to_non_nullable
as Failure?,failureSerial: null == failureSerial ? _self.failureSerial : failureSerial // ignore: cast_nullable_to_non_nullable
as int,
  ));
}


}

// dart format on
