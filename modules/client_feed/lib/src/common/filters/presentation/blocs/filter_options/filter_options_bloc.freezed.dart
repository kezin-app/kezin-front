// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'filter_options_bloc.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format off
T _$identity<T>(T value) => value;
/// @nodoc
mixin _$FilterOptionsEvent {

 String get languageCode;
/// Create a copy of FilterOptionsEvent
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$FilterOptionsEventCopyWith<FilterOptionsEvent> get copyWith => _$FilterOptionsEventCopyWithImpl<FilterOptionsEvent>(this as FilterOptionsEvent, _$identity);



@override
bool operator ==(Object other) {
  final _this = this as FilterOptionsEvent;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is FilterOptionsEvent&&(identical(other.languageCode, _this.languageCode) || other.languageCode == _this.languageCode));
}


@override
int get hashCode {
  final _this = this as FilterOptionsEvent;
  return Object.hash(runtimeType,_this.languageCode);
}

@override
String toString() {
  final _this = this as FilterOptionsEvent;
  return 'FilterOptionsEvent(languageCode: ${_this.languageCode})';
}


}

/// @nodoc
abstract mixin class $FilterOptionsEventCopyWith<$Res>  {
  factory $FilterOptionsEventCopyWith(FilterOptionsEvent value, $Res Function(FilterOptionsEvent) _then) = _$FilterOptionsEventCopyWithImpl;
@useResult
$Res call({
 String languageCode
});




}
/// @nodoc
class _$FilterOptionsEventCopyWithImpl<$Res>
    implements $FilterOptionsEventCopyWith<$Res> {
  _$FilterOptionsEventCopyWithImpl(this._self, this._then);

  final FilterOptionsEvent _self;
  final $Res Function(FilterOptionsEvent) _then;

/// Create a copy of FilterOptionsEvent
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? languageCode = null,}) {
  return _then(FilterOptionsEvent.started(
languageCode: null == languageCode ? _self.languageCode : languageCode // ignore: cast_nullable_to_non_nullable
as String,
  ));
}

}



/// @nodoc


class _Started implements FilterOptionsEvent {
  const _Started({required this.languageCode});
  

@override final  String languageCode;

/// Create a copy of FilterOptionsEvent
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$StartedCopyWith<_Started> get copyWith => __$StartedCopyWithImpl<_Started>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _Started&&(identical(other.languageCode, languageCode) || other.languageCode == languageCode));
}


@override
int get hashCode {
    return Object.hash(runtimeType,languageCode);
}

@override
String toString() {
    return 'FilterOptionsEvent.started(languageCode: $languageCode)';
}


}

/// @nodoc
abstract mixin class _$StartedCopyWith<$Res> implements $FilterOptionsEventCopyWith<$Res> {
  factory _$StartedCopyWith(_Started value, $Res Function(_Started) _then) = __$StartedCopyWithImpl;
@override @useResult
$Res call({
 String languageCode
});




}
/// @nodoc
class __$StartedCopyWithImpl<$Res>
    implements _$StartedCopyWith<$Res> {
  __$StartedCopyWithImpl(this._self, this._then);

  final _Started _self;
  final $Res Function(_Started) _then;

/// Create a copy of FilterOptionsEvent
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? languageCode = null,}) {
  return _then(_Started(
languageCode: null == languageCode ? _self.languageCode : languageCode // ignore: cast_nullable_to_non_nullable
as String,
  ));
}


}

/// @nodoc
mixin _$FilterOptionsState {

 StateStatus get status;/// A retry after an error runs: the error stays on screen and its Retry
/// button shows the loading state.
 bool get isRetrying; FeedFilterOptions? get options;
/// Create a copy of FilterOptionsState
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$FilterOptionsStateCopyWith<FilterOptionsState> get copyWith => _$FilterOptionsStateCopyWithImpl<FilterOptionsState>(this as FilterOptionsState, _$identity);



@override
bool operator ==(Object other) {
  final _this = this as FilterOptionsState;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is FilterOptionsState&&(identical(other.status, _this.status) || other.status == _this.status)&&(identical(other.isRetrying, _this.isRetrying) || other.isRetrying == _this.isRetrying)&&(identical(other.options, _this.options) || other.options == _this.options));
}


@override
int get hashCode {
  final _this = this as FilterOptionsState;
  return Object.hash(runtimeType,_this.status,_this.isRetrying,_this.options);
}

@override
String toString() {
  final _this = this as FilterOptionsState;
  return 'FilterOptionsState(status: ${_this.status}, isRetrying: ${_this.isRetrying}, options: ${_this.options})';
}


}

/// @nodoc
abstract mixin class $FilterOptionsStateCopyWith<$Res>  {
  factory $FilterOptionsStateCopyWith(FilterOptionsState value, $Res Function(FilterOptionsState) _then) = _$FilterOptionsStateCopyWithImpl;
@useResult
$Res call({
 StateStatus status, bool isRetrying, FeedFilterOptions? options
});


$StateStatusCopyWith<$Res> get status;

}
/// @nodoc
class _$FilterOptionsStateCopyWithImpl<$Res>
    implements $FilterOptionsStateCopyWith<$Res> {
  _$FilterOptionsStateCopyWithImpl(this._self, this._then);

  final FilterOptionsState _self;
  final $Res Function(FilterOptionsState) _then;

/// Create a copy of FilterOptionsState
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? status = null,Object? isRetrying = null,Object? options = freezed,}) {
  return _then(FilterOptionsState(
status: null == status ? _self.status : status // ignore: cast_nullable_to_non_nullable
as StateStatus,isRetrying: null == isRetrying ? _self.isRetrying : isRetrying // ignore: cast_nullable_to_non_nullable
as bool,options: freezed == options ? _self.options : options // ignore: cast_nullable_to_non_nullable
as FeedFilterOptions?,
  ));
}
/// Create a copy of FilterOptionsState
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


class _FilterOptionsState implements FilterOptionsState {
  const _FilterOptionsState({this.status = const StateStatus.initial(), this.isRetrying = false, this.options});
  

@override@JsonKey() final  StateStatus status;
/// A retry after an error runs: the error stays on screen and its Retry
/// button shows the loading state.
@override@JsonKey() final  bool isRetrying;
@override final  FeedFilterOptions? options;

/// Create a copy of FilterOptionsState
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$FilterOptionsStateCopyWith<_FilterOptionsState> get copyWith => __$FilterOptionsStateCopyWithImpl<_FilterOptionsState>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _FilterOptionsState&&(identical(other.status, status) || other.status == status)&&(identical(other.isRetrying, isRetrying) || other.isRetrying == isRetrying)&&(identical(other.options, options) || other.options == options));
}


@override
int get hashCode {
    return Object.hash(runtimeType,status,isRetrying,options);
}

@override
String toString() {
    return 'FilterOptionsState(status: $status, isRetrying: $isRetrying, options: $options)';
}


}

/// @nodoc
abstract mixin class _$FilterOptionsStateCopyWith<$Res> implements $FilterOptionsStateCopyWith<$Res> {
  factory _$FilterOptionsStateCopyWith(_FilterOptionsState value, $Res Function(_FilterOptionsState) _then) = __$FilterOptionsStateCopyWithImpl;
@override @useResult
$Res call({
 StateStatus status, bool isRetrying, FeedFilterOptions? options
});


@override $StateStatusCopyWith<$Res> get status;

}
/// @nodoc
class __$FilterOptionsStateCopyWithImpl<$Res>
    implements _$FilterOptionsStateCopyWith<$Res> {
  __$FilterOptionsStateCopyWithImpl(this._self, this._then);

  final _FilterOptionsState _self;
  final $Res Function(_FilterOptionsState) _then;

/// Create a copy of FilterOptionsState
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? status = null,Object? isRetrying = null,Object? options = freezed,}) {
  return _then(_FilterOptionsState(
status: null == status ? _self.status : status // ignore: cast_nullable_to_non_nullable
as StateStatus,isRetrying: null == isRetrying ? _self.isRetrying : isRetrying // ignore: cast_nullable_to_non_nullable
as bool,options: freezed == options ? _self.options : options // ignore: cast_nullable_to_non_nullable
as FeedFilterOptions?,
  ));
}

/// Create a copy of FilterOptionsState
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
