// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'filter_panel_bloc.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format off
T _$identity<T>(T value) => value;
/// @nodoc
mixin _$FilterPanelEvent {





@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is FilterPanelEvent);
}


@override
int get hashCode => runtimeType.hashCode;

@override
String toString() {
    return 'FilterPanelEvent()';
}


}

/// @nodoc
class $FilterPanelEventCopyWith<$Res>  {
$FilterPanelEventCopyWith(FilterPanelEvent _, $Res Function(FilterPanelEvent) __);
}



/// @nodoc


class _Started implements FilterPanelEvent {
  const _Started(this.initial);
  

 final  FeedFilters initial;

/// Create a copy of FilterPanelEvent
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$StartedCopyWith<_Started> get copyWith => __$StartedCopyWithImpl<_Started>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _Started&&(identical(other.initial, initial) || other.initial == initial));
}


@override
int get hashCode {
    return Object.hash(runtimeType,initial);
}

@override
String toString() {
    return 'FilterPanelEvent.started(initial: $initial)';
}


}

/// @nodoc
abstract mixin class _$StartedCopyWith<$Res> implements $FilterPanelEventCopyWith<$Res> {
  factory _$StartedCopyWith(_Started value, $Res Function(_Started) _then) = __$StartedCopyWithImpl;
@useResult
$Res call({
 FeedFilters initial
});




}
/// @nodoc
class __$StartedCopyWithImpl<$Res>
    implements _$StartedCopyWith<$Res> {
  __$StartedCopyWithImpl(this._self, this._then);

  final _Started _self;
  final $Res Function(_Started) _then;

/// Create a copy of FilterPanelEvent
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') $Res call({Object? initial = null,}) {
  return _then(_Started(
null == initial ? _self.initial : initial // ignore: cast_nullable_to_non_nullable
as FeedFilters,
  ));
}


}

/// @nodoc


class _Changed implements FilterPanelEvent {
  const _Changed(this.draft);
  

 final  FeedFilters draft;

/// Create a copy of FilterPanelEvent
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$ChangedCopyWith<_Changed> get copyWith => __$ChangedCopyWithImpl<_Changed>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _Changed&&(identical(other.draft, draft) || other.draft == draft));
}


@override
int get hashCode {
    return Object.hash(runtimeType,draft);
}

@override
String toString() {
    return 'FilterPanelEvent.changed(draft: $draft)';
}


}

/// @nodoc
abstract mixin class _$ChangedCopyWith<$Res> implements $FilterPanelEventCopyWith<$Res> {
  factory _$ChangedCopyWith(_Changed value, $Res Function(_Changed) _then) = __$ChangedCopyWithImpl;
@useResult
$Res call({
 FeedFilters draft
});




}
/// @nodoc
class __$ChangedCopyWithImpl<$Res>
    implements _$ChangedCopyWith<$Res> {
  __$ChangedCopyWithImpl(this._self, this._then);

  final _Changed _self;
  final $Res Function(_Changed) _then;

/// Create a copy of FilterPanelEvent
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') $Res call({Object? draft = null,}) {
  return _then(_Changed(
null == draft ? _self.draft : draft // ignore: cast_nullable_to_non_nullable
as FeedFilters,
  ));
}


}

/// @nodoc


class _CountRequested implements FilterPanelEvent {
  const _CountRequested({required this.delay});
  

 final  Duration delay;

/// Create a copy of FilterPanelEvent
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$CountRequestedCopyWith<_CountRequested> get copyWith => __$CountRequestedCopyWithImpl<_CountRequested>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _CountRequested&&(identical(other.delay, delay) || other.delay == delay));
}


@override
int get hashCode {
    return Object.hash(runtimeType,delay);
}

@override
String toString() {
    return 'FilterPanelEvent.countRequested(delay: $delay)';
}


}

/// @nodoc
abstract mixin class _$CountRequestedCopyWith<$Res> implements $FilterPanelEventCopyWith<$Res> {
  factory _$CountRequestedCopyWith(_CountRequested value, $Res Function(_CountRequested) _then) = __$CountRequestedCopyWithImpl;
@useResult
$Res call({
 Duration delay
});




}
/// @nodoc
class __$CountRequestedCopyWithImpl<$Res>
    implements _$CountRequestedCopyWith<$Res> {
  __$CountRequestedCopyWithImpl(this._self, this._then);

  final _CountRequested _self;
  final $Res Function(_CountRequested) _then;

/// Create a copy of FilterPanelEvent
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') $Res call({Object? delay = null,}) {
  return _then(_CountRequested(
delay: null == delay ? _self.delay : delay // ignore: cast_nullable_to_non_nullable
as Duration,
  ));
}


}

/// @nodoc
mixin _$FilterPanelState {

 FeedFilters get draft;/// The number of matches of the draft; null while asked for or when it
/// could not be loaded (the button then has no number).
 int? get count;
/// Create a copy of FilterPanelState
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$FilterPanelStateCopyWith<FilterPanelState> get copyWith => _$FilterPanelStateCopyWithImpl<FilterPanelState>(this as FilterPanelState, _$identity);



@override
bool operator ==(Object other) {
  final _this = this as FilterPanelState;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is FilterPanelState&&(identical(other.draft, _this.draft) || other.draft == _this.draft)&&(identical(other.count, _this.count) || other.count == _this.count));
}


@override
int get hashCode {
  final _this = this as FilterPanelState;
  return Object.hash(runtimeType,_this.draft,_this.count);
}

@override
String toString() {
  final _this = this as FilterPanelState;
  return 'FilterPanelState(draft: ${_this.draft}, count: ${_this.count})';
}


}

/// @nodoc
abstract mixin class $FilterPanelStateCopyWith<$Res>  {
  factory $FilterPanelStateCopyWith(FilterPanelState value, $Res Function(FilterPanelState) _then) = _$FilterPanelStateCopyWithImpl;
@useResult
$Res call({
 FeedFilters draft, int? count
});




}
/// @nodoc
class _$FilterPanelStateCopyWithImpl<$Res>
    implements $FilterPanelStateCopyWith<$Res> {
  _$FilterPanelStateCopyWithImpl(this._self, this._then);

  final FilterPanelState _self;
  final $Res Function(FilterPanelState) _then;

/// Create a copy of FilterPanelState
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? draft = null,Object? count = freezed,}) {
  return _then(FilterPanelState(
draft: null == draft ? _self.draft : draft // ignore: cast_nullable_to_non_nullable
as FeedFilters,count: freezed == count ? _self.count : count // ignore: cast_nullable_to_non_nullable
as int?,
  ));
}

}



/// @nodoc


class _FilterPanelState implements FilterPanelState {
  const _FilterPanelState({this.draft = FeedFilters.empty, this.count});
  

@override@JsonKey() final  FeedFilters draft;
/// The number of matches of the draft; null while asked for or when it
/// could not be loaded (the button then has no number).
@override final  int? count;

/// Create a copy of FilterPanelState
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$FilterPanelStateCopyWith<_FilterPanelState> get copyWith => __$FilterPanelStateCopyWithImpl<_FilterPanelState>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _FilterPanelState&&(identical(other.draft, draft) || other.draft == draft)&&(identical(other.count, count) || other.count == count));
}


@override
int get hashCode {
    return Object.hash(runtimeType,draft,count);
}

@override
String toString() {
    return 'FilterPanelState(draft: $draft, count: $count)';
}


}

/// @nodoc
abstract mixin class _$FilterPanelStateCopyWith<$Res> implements $FilterPanelStateCopyWith<$Res> {
  factory _$FilterPanelStateCopyWith(_FilterPanelState value, $Res Function(_FilterPanelState) _then) = __$FilterPanelStateCopyWithImpl;
@override @useResult
$Res call({
 FeedFilters draft, int? count
});




}
/// @nodoc
class __$FilterPanelStateCopyWithImpl<$Res>
    implements _$FilterPanelStateCopyWith<$Res> {
  __$FilterPanelStateCopyWithImpl(this._self, this._then);

  final _FilterPanelState _self;
  final $Res Function(_FilterPanelState) _then;

/// Create a copy of FilterPanelState
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? draft = null,Object? count = freezed,}) {
  return _then(_FilterPanelState(
draft: null == draft ? _self.draft : draft // ignore: cast_nullable_to_non_nullable
as FeedFilters,count: freezed == count ? _self.count : count // ignore: cast_nullable_to_non_nullable
as int?,
  ));
}


}

// dart format on
