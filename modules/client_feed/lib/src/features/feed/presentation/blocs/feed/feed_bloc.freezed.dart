// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'feed_bloc.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format off
T _$identity<T>(T value) => value;
/// @nodoc
mixin _$FeedEvent {





@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is FeedEvent);
}


@override
int get hashCode => runtimeType.hashCode;

@override
String toString() {
    return 'FeedEvent()';
}


}

/// @nodoc
class $FeedEventCopyWith<$Res>  {
$FeedEventCopyWith(FeedEvent _, $Res Function(FeedEvent) __);
}



/// @nodoc


class FeedStarted implements FeedEvent {
  const FeedStarted();
  






@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is FeedStarted);
}


@override
int get hashCode => runtimeType.hashCode;

@override
String toString() {
    return 'FeedEvent.started()';
}


}




/// @nodoc


class FeedRetried implements FeedEvent {
  const FeedRetried();
  






@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is FeedRetried);
}


@override
int get hashCode => runtimeType.hashCode;

@override
String toString() {
    return 'FeedEvent.retried()';
}


}




/// @nodoc


class FeedRefreshed implements FeedEvent {
  const FeedRefreshed();
  






@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is FeedRefreshed);
}


@override
int get hashCode => runtimeType.hashCode;

@override
String toString() {
    return 'FeedEvent.refreshed()';
}


}




/// @nodoc


class FeedNextPageRequested implements FeedEvent {
  const FeedNextPageRequested();
  






@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is FeedNextPageRequested);
}


@override
int get hashCode => runtimeType.hashCode;

@override
String toString() {
    return 'FeedEvent.nextPageRequested()';
}


}




/// @nodoc


class FeedNearYouChanged implements FeedEvent {
  const FeedNearYouChanged(this.near);
  

 final  NearYouSelection near;

/// Create a copy of FeedEvent
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$FeedNearYouChangedCopyWith<FeedNearYouChanged> get copyWith => _$FeedNearYouChangedCopyWithImpl<FeedNearYouChanged>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is FeedNearYouChanged&&(identical(other.near, near) || other.near == near));
}


@override
int get hashCode {
    return Object.hash(runtimeType,near);
}

@override
String toString() {
    return 'FeedEvent.nearYouChanged(near: $near)';
}


}

/// @nodoc
abstract mixin class $FeedNearYouChangedCopyWith<$Res> implements $FeedEventCopyWith<$Res> {
  factory $FeedNearYouChangedCopyWith(FeedNearYouChanged value, $Res Function(FeedNearYouChanged) _then) = _$FeedNearYouChangedCopyWithImpl;
@useResult
$Res call({
 NearYouSelection near
});




}
/// @nodoc
class _$FeedNearYouChangedCopyWithImpl<$Res>
    implements $FeedNearYouChangedCopyWith<$Res> {
  _$FeedNearYouChangedCopyWithImpl(this._self, this._then);

  final FeedNearYouChanged _self;
  final $Res Function(FeedNearYouChanged) _then;

/// Create a copy of FeedEvent
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') $Res call({Object? near = null,}) {
  return _then(FeedNearYouChanged(
null == near ? _self.near : near // ignore: cast_nullable_to_non_nullable
as NearYouSelection,
  ));
}


}

/// @nodoc


class FeedLanguageChanged implements FeedEvent {
  const FeedLanguageChanged();
  






@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is FeedLanguageChanged);
}


@override
int get hashCode => runtimeType.hashCode;

@override
String toString() {
    return 'FeedEvent.languageChanged()';
}


}




/// @nodoc


class FeedViewerChanged implements FeedEvent {
  const FeedViewerChanged();
  






@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is FeedViewerChanged);
}


@override
int get hashCode => runtimeType.hashCode;

@override
String toString() {
    return 'FeedEvent.viewerChanged()';
}


}




/// @nodoc
mixin _$FeedState {

 StateStatus get status;/// A retry after an error runs: the error stays on screen and its Retry
/// button shows the loading state.
 bool get isRetrying; List<FeedCard> get events;/// The last loaded page, 1-based.
 int get page; bool get hasNext;/// The first page comes from the device (offline, BRQ-03 A3).
 bool get fromCache; bool get isRefreshing; bool get isLoadingMore;/// Why a pull to refresh failed while the list stayed.
 Failure? get refreshFailure;/// Why the next page failed; Retry asks for it again.
 Failure? get loadMoreFailure;
/// Create a copy of FeedState
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$FeedStateCopyWith<FeedState> get copyWith => _$FeedStateCopyWithImpl<FeedState>(this as FeedState, _$identity);



@override
bool operator ==(Object other) {
  final _this = this as FeedState;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is FeedState&&(identical(other.status, _this.status) || other.status == _this.status)&&(identical(other.isRetrying, _this.isRetrying) || other.isRetrying == _this.isRetrying)&&const DeepCollectionEquality().equals(other.events, _this.events)&&(identical(other.page, _this.page) || other.page == _this.page)&&(identical(other.hasNext, _this.hasNext) || other.hasNext == _this.hasNext)&&(identical(other.fromCache, _this.fromCache) || other.fromCache == _this.fromCache)&&(identical(other.isRefreshing, _this.isRefreshing) || other.isRefreshing == _this.isRefreshing)&&(identical(other.isLoadingMore, _this.isLoadingMore) || other.isLoadingMore == _this.isLoadingMore)&&(identical(other.refreshFailure, _this.refreshFailure) || other.refreshFailure == _this.refreshFailure)&&(identical(other.loadMoreFailure, _this.loadMoreFailure) || other.loadMoreFailure == _this.loadMoreFailure));
}


@override
int get hashCode {
  final _this = this as FeedState;
  return Object.hash(runtimeType,_this.status,_this.isRetrying,const DeepCollectionEquality().hash(_this.events),_this.page,_this.hasNext,_this.fromCache,_this.isRefreshing,_this.isLoadingMore,_this.refreshFailure,_this.loadMoreFailure);
}

@override
String toString() {
  final _this = this as FeedState;
  return 'FeedState(status: ${_this.status}, isRetrying: ${_this.isRetrying}, events: ${_this.events}, page: ${_this.page}, hasNext: ${_this.hasNext}, fromCache: ${_this.fromCache}, isRefreshing: ${_this.isRefreshing}, isLoadingMore: ${_this.isLoadingMore}, refreshFailure: ${_this.refreshFailure}, loadMoreFailure: ${_this.loadMoreFailure})';
}


}

/// @nodoc
abstract mixin class $FeedStateCopyWith<$Res>  {
  factory $FeedStateCopyWith(FeedState value, $Res Function(FeedState) _then) = _$FeedStateCopyWithImpl;
@useResult
$Res call({
 StateStatus status, bool isRetrying, List<FeedCard> events, int page, bool hasNext, bool fromCache, bool isRefreshing, bool isLoadingMore, Failure? refreshFailure, Failure? loadMoreFailure
});


$StateStatusCopyWith<$Res> get status;

}
/// @nodoc
class _$FeedStateCopyWithImpl<$Res>
    implements $FeedStateCopyWith<$Res> {
  _$FeedStateCopyWithImpl(this._self, this._then);

  final FeedState _self;
  final $Res Function(FeedState) _then;

/// Create a copy of FeedState
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? status = null,Object? isRetrying = null,Object? events = null,Object? page = null,Object? hasNext = null,Object? fromCache = null,Object? isRefreshing = null,Object? isLoadingMore = null,Object? refreshFailure = freezed,Object? loadMoreFailure = freezed,}) {
  return _then(FeedState(
status: null == status ? _self.status : status // ignore: cast_nullable_to_non_nullable
as StateStatus,isRetrying: null == isRetrying ? _self.isRetrying : isRetrying // ignore: cast_nullable_to_non_nullable
as bool,events: null == events ? _self.events : events // ignore: cast_nullable_to_non_nullable
as List<FeedCard>,page: null == page ? _self.page : page // ignore: cast_nullable_to_non_nullable
as int,hasNext: null == hasNext ? _self.hasNext : hasNext // ignore: cast_nullable_to_non_nullable
as bool,fromCache: null == fromCache ? _self.fromCache : fromCache // ignore: cast_nullable_to_non_nullable
as bool,isRefreshing: null == isRefreshing ? _self.isRefreshing : isRefreshing // ignore: cast_nullable_to_non_nullable
as bool,isLoadingMore: null == isLoadingMore ? _self.isLoadingMore : isLoadingMore // ignore: cast_nullable_to_non_nullable
as bool,refreshFailure: freezed == refreshFailure ? _self.refreshFailure : refreshFailure // ignore: cast_nullable_to_non_nullable
as Failure?,loadMoreFailure: freezed == loadMoreFailure ? _self.loadMoreFailure : loadMoreFailure // ignore: cast_nullable_to_non_nullable
as Failure?,
  ));
}
/// Create a copy of FeedState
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


class _FeedState implements FeedState {
  const _FeedState({this.status = const StateStatus.initial(), this.isRetrying = false,  List<FeedCard> events = const <FeedCard>[], this.page = 1, this.hasNext = false, this.fromCache = false, this.isRefreshing = false, this.isLoadingMore = false, this.refreshFailure, this.loadMoreFailure}): _events = events;
  

@override@JsonKey() final  StateStatus status;
/// A retry after an error runs: the error stays on screen and its Retry
/// button shows the loading state.
@override@JsonKey() final  bool isRetrying;
 final  List<FeedCard> _events;
@override@JsonKey() List<FeedCard> get events {
  if (_events is EqualUnmodifiableListView) return _events;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_events);
}

/// The last loaded page, 1-based.
@override@JsonKey() final  int page;
@override@JsonKey() final  bool hasNext;
/// The first page comes from the device (offline, BRQ-03 A3).
@override@JsonKey() final  bool fromCache;
@override@JsonKey() final  bool isRefreshing;
@override@JsonKey() final  bool isLoadingMore;
/// Why a pull to refresh failed while the list stayed.
@override final  Failure? refreshFailure;
/// Why the next page failed; Retry asks for it again.
@override final  Failure? loadMoreFailure;

/// Create a copy of FeedState
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$FeedStateCopyWith<_FeedState> get copyWith => __$FeedStateCopyWithImpl<_FeedState>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _FeedState&&(identical(other.status, status) || other.status == status)&&(identical(other.isRetrying, isRetrying) || other.isRetrying == isRetrying)&&const DeepCollectionEquality().equals(other.events, _events)&&(identical(other.page, page) || other.page == page)&&(identical(other.hasNext, hasNext) || other.hasNext == hasNext)&&(identical(other.fromCache, fromCache) || other.fromCache == fromCache)&&(identical(other.isRefreshing, isRefreshing) || other.isRefreshing == isRefreshing)&&(identical(other.isLoadingMore, isLoadingMore) || other.isLoadingMore == isLoadingMore)&&(identical(other.refreshFailure, refreshFailure) || other.refreshFailure == refreshFailure)&&(identical(other.loadMoreFailure, loadMoreFailure) || other.loadMoreFailure == loadMoreFailure));
}


@override
int get hashCode {
    return Object.hash(runtimeType,status,isRetrying,const DeepCollectionEquality().hash(_events),page,hasNext,fromCache,isRefreshing,isLoadingMore,refreshFailure,loadMoreFailure);
}

@override
String toString() {
    return 'FeedState(status: $status, isRetrying: $isRetrying, events: $events, page: $page, hasNext: $hasNext, fromCache: $fromCache, isRefreshing: $isRefreshing, isLoadingMore: $isLoadingMore, refreshFailure: $refreshFailure, loadMoreFailure: $loadMoreFailure)';
}


}

/// @nodoc
abstract mixin class _$FeedStateCopyWith<$Res> implements $FeedStateCopyWith<$Res> {
  factory _$FeedStateCopyWith(_FeedState value, $Res Function(_FeedState) _then) = __$FeedStateCopyWithImpl;
@override @useResult
$Res call({
 StateStatus status, bool isRetrying, List<FeedCard> events, int page, bool hasNext, bool fromCache, bool isRefreshing, bool isLoadingMore, Failure? refreshFailure, Failure? loadMoreFailure
});


@override $StateStatusCopyWith<$Res> get status;

}
/// @nodoc
class __$FeedStateCopyWithImpl<$Res>
    implements _$FeedStateCopyWith<$Res> {
  __$FeedStateCopyWithImpl(this._self, this._then);

  final _FeedState _self;
  final $Res Function(_FeedState) _then;

/// Create a copy of FeedState
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? status = null,Object? isRetrying = null,Object? events = null,Object? page = null,Object? hasNext = null,Object? fromCache = null,Object? isRefreshing = null,Object? isLoadingMore = null,Object? refreshFailure = freezed,Object? loadMoreFailure = freezed,}) {
  return _then(_FeedState(
status: null == status ? _self.status : status // ignore: cast_nullable_to_non_nullable
as StateStatus,isRetrying: null == isRetrying ? _self.isRetrying : isRetrying // ignore: cast_nullable_to_non_nullable
as bool,events: null == events ? _self._events : events // ignore: cast_nullable_to_non_nullable
as List<FeedCard>,page: null == page ? _self.page : page // ignore: cast_nullable_to_non_nullable
as int,hasNext: null == hasNext ? _self.hasNext : hasNext // ignore: cast_nullable_to_non_nullable
as bool,fromCache: null == fromCache ? _self.fromCache : fromCache // ignore: cast_nullable_to_non_nullable
as bool,isRefreshing: null == isRefreshing ? _self.isRefreshing : isRefreshing // ignore: cast_nullable_to_non_nullable
as bool,isLoadingMore: null == isLoadingMore ? _self.isLoadingMore : isLoadingMore // ignore: cast_nullable_to_non_nullable
as bool,refreshFailure: freezed == refreshFailure ? _self.refreshFailure : refreshFailure // ignore: cast_nullable_to_non_nullable
as Failure?,loadMoreFailure: freezed == loadMoreFailure ? _self.loadMoreFailure : loadMoreFailure // ignore: cast_nullable_to_non_nullable
as Failure?,
  ));
}

/// Create a copy of FeedState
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
