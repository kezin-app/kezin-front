// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'search_bloc.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format off
T _$identity<T>(T value) => value;
/// @nodoc
mixin _$SearchEvent {





@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is SearchEvent);
}


@override
int get hashCode => runtimeType.hashCode;

@override
String toString() {
    return 'SearchEvent()';
}


}

/// @nodoc
class $SearchEventCopyWith<$Res>  {
$SearchEventCopyWith(SearchEvent _, $Res Function(SearchEvent) __);
}



/// @nodoc


class _Started implements SearchEvent {
  const _Started();
  






@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _Started);
}


@override
int get hashCode => runtimeType.hashCode;

@override
String toString() {
    return 'SearchEvent.started()';
}


}




/// @nodoc


class _QueryChanged implements SearchEvent {
  const _QueryChanged({required this.text, this.submitted = false});
  

 final  String text;
@JsonKey() final  bool submitted;

/// Create a copy of SearchEvent
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$QueryChangedCopyWith<_QueryChanged> get copyWith => __$QueryChangedCopyWithImpl<_QueryChanged>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _QueryChanged&&(identical(other.text, text) || other.text == text)&&(identical(other.submitted, submitted) || other.submitted == submitted));
}


@override
int get hashCode {
    return Object.hash(runtimeType,text,submitted);
}

@override
String toString() {
    return 'SearchEvent.queryChanged(text: $text, submitted: $submitted)';
}


}

/// @nodoc
abstract mixin class _$QueryChangedCopyWith<$Res> implements $SearchEventCopyWith<$Res> {
  factory _$QueryChangedCopyWith(_QueryChanged value, $Res Function(_QueryChanged) _then) = __$QueryChangedCopyWithImpl;
@useResult
$Res call({
 String text, bool submitted
});




}
/// @nodoc
class __$QueryChangedCopyWithImpl<$Res>
    implements _$QueryChangedCopyWith<$Res> {
  __$QueryChangedCopyWithImpl(this._self, this._then);

  final _QueryChanged _self;
  final $Res Function(_QueryChanged) _then;

/// Create a copy of SearchEvent
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') $Res call({Object? text = null,Object? submitted = null,}) {
  return _then(_QueryChanged(
text: null == text ? _self.text : text // ignore: cast_nullable_to_non_nullable
as String,submitted: null == submitted ? _self.submitted : submitted // ignore: cast_nullable_to_non_nullable
as bool,
  ));
}


}

/// @nodoc


class _NextPageRequested implements SearchEvent {
  const _NextPageRequested();
  






@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _NextPageRequested);
}


@override
int get hashCode => runtimeType.hashCode;

@override
String toString() {
    return 'SearchEvent.nextPageRequested()';
}


}




/// @nodoc


class _RecentRemoved implements SearchEvent {
  const _RecentRemoved(this.query);
  

 final  String query;

/// Create a copy of SearchEvent
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$RecentRemovedCopyWith<_RecentRemoved> get copyWith => __$RecentRemovedCopyWithImpl<_RecentRemoved>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _RecentRemoved&&(identical(other.query, query) || other.query == query));
}


@override
int get hashCode {
    return Object.hash(runtimeType,query);
}

@override
String toString() {
    return 'SearchEvent.recentRemoved(query: $query)';
}


}

/// @nodoc
abstract mixin class _$RecentRemovedCopyWith<$Res> implements $SearchEventCopyWith<$Res> {
  factory _$RecentRemovedCopyWith(_RecentRemoved value, $Res Function(_RecentRemoved) _then) = __$RecentRemovedCopyWithImpl;
@useResult
$Res call({
 String query
});




}
/// @nodoc
class __$RecentRemovedCopyWithImpl<$Res>
    implements _$RecentRemovedCopyWith<$Res> {
  __$RecentRemovedCopyWithImpl(this._self, this._then);

  final _RecentRemoved _self;
  final $Res Function(_RecentRemoved) _then;

/// Create a copy of SearchEvent
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') $Res call({Object? query = null,}) {
  return _then(_RecentRemoved(
null == query ? _self.query : query // ignore: cast_nullable_to_non_nullable
as String,
  ));
}


}

/// @nodoc


class _RecentsCleared implements SearchEvent {
  const _RecentsCleared();
  






@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _RecentsCleared);
}


@override
int get hashCode => runtimeType.hashCode;

@override
String toString() {
    return 'SearchEvent.recentsCleared()';
}


}




/// @nodoc


class _ResultOpened implements SearchEvent {
  const _ResultOpened(this.query);
  

 final  String query;

/// Create a copy of SearchEvent
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$ResultOpenedCopyWith<_ResultOpened> get copyWith => __$ResultOpenedCopyWithImpl<_ResultOpened>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _ResultOpened&&(identical(other.query, query) || other.query == query));
}


@override
int get hashCode {
    return Object.hash(runtimeType,query);
}

@override
String toString() {
    return 'SearchEvent.resultOpened(query: $query)';
}


}

/// @nodoc
abstract mixin class _$ResultOpenedCopyWith<$Res> implements $SearchEventCopyWith<$Res> {
  factory _$ResultOpenedCopyWith(_ResultOpened value, $Res Function(_ResultOpened) _then) = __$ResultOpenedCopyWithImpl;
@useResult
$Res call({
 String query
});




}
/// @nodoc
class __$ResultOpenedCopyWithImpl<$Res>
    implements _$ResultOpenedCopyWith<$Res> {
  __$ResultOpenedCopyWithImpl(this._self, this._then);

  final _ResultOpened _self;
  final $Res Function(_ResultOpened) _then;

/// Create a copy of SearchEvent
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') $Res call({Object? query = null,}) {
  return _then(_ResultOpened(
null == query ? _self.query : query // ignore: cast_nullable_to_non_nullable
as String,
  ));
}


}

/// @nodoc
mixin _$SearchState {

/// The text in the field, as typed.
 String get query; StateStatus get status;/// A retry after an error runs: the error stays on screen and its Retry
/// button shows the loading state.
 bool get isRetrying; List<FeedCard> get events;/// The last loaded page, 1-based.
 int get page; bool get hasNext; bool get isLoadingMore;/// Why the next page failed; Retry asks for it again.
 Failure? get loadMoreFailure;/// The recent queries of the device, newest first.
 List<String> get recents;
/// Create a copy of SearchState
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$SearchStateCopyWith<SearchState> get copyWith => _$SearchStateCopyWithImpl<SearchState>(this as SearchState, _$identity);



@override
bool operator ==(Object other) {
  final _this = this as SearchState;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is SearchState&&(identical(other.query, _this.query) || other.query == _this.query)&&(identical(other.status, _this.status) || other.status == _this.status)&&(identical(other.isRetrying, _this.isRetrying) || other.isRetrying == _this.isRetrying)&&const DeepCollectionEquality().equals(other.events, _this.events)&&(identical(other.page, _this.page) || other.page == _this.page)&&(identical(other.hasNext, _this.hasNext) || other.hasNext == _this.hasNext)&&(identical(other.isLoadingMore, _this.isLoadingMore) || other.isLoadingMore == _this.isLoadingMore)&&(identical(other.loadMoreFailure, _this.loadMoreFailure) || other.loadMoreFailure == _this.loadMoreFailure)&&const DeepCollectionEquality().equals(other.recents, _this.recents));
}


@override
int get hashCode {
  final _this = this as SearchState;
  return Object.hash(runtimeType,_this.query,_this.status,_this.isRetrying,const DeepCollectionEquality().hash(_this.events),_this.page,_this.hasNext,_this.isLoadingMore,_this.loadMoreFailure,const DeepCollectionEquality().hash(_this.recents));
}

@override
String toString() {
  final _this = this as SearchState;
  return 'SearchState(query: ${_this.query}, status: ${_this.status}, isRetrying: ${_this.isRetrying}, events: ${_this.events}, page: ${_this.page}, hasNext: ${_this.hasNext}, isLoadingMore: ${_this.isLoadingMore}, loadMoreFailure: ${_this.loadMoreFailure}, recents: ${_this.recents})';
}


}

/// @nodoc
abstract mixin class $SearchStateCopyWith<$Res>  {
  factory $SearchStateCopyWith(SearchState value, $Res Function(SearchState) _then) = _$SearchStateCopyWithImpl;
@useResult
$Res call({
 String query, StateStatus status, bool isRetrying, List<FeedCard> events, int page, bool hasNext, bool isLoadingMore, Failure? loadMoreFailure, List<String> recents
});


$StateStatusCopyWith<$Res> get status;

}
/// @nodoc
class _$SearchStateCopyWithImpl<$Res>
    implements $SearchStateCopyWith<$Res> {
  _$SearchStateCopyWithImpl(this._self, this._then);

  final SearchState _self;
  final $Res Function(SearchState) _then;

/// Create a copy of SearchState
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? query = null,Object? status = null,Object? isRetrying = null,Object? events = null,Object? page = null,Object? hasNext = null,Object? isLoadingMore = null,Object? loadMoreFailure = freezed,Object? recents = null,}) {
  return _then(SearchState(
query: null == query ? _self.query : query // ignore: cast_nullable_to_non_nullable
as String,status: null == status ? _self.status : status // ignore: cast_nullable_to_non_nullable
as StateStatus,isRetrying: null == isRetrying ? _self.isRetrying : isRetrying // ignore: cast_nullable_to_non_nullable
as bool,events: null == events ? _self.events : events // ignore: cast_nullable_to_non_nullable
as List<FeedCard>,page: null == page ? _self.page : page // ignore: cast_nullable_to_non_nullable
as int,hasNext: null == hasNext ? _self.hasNext : hasNext // ignore: cast_nullable_to_non_nullable
as bool,isLoadingMore: null == isLoadingMore ? _self.isLoadingMore : isLoadingMore // ignore: cast_nullable_to_non_nullable
as bool,loadMoreFailure: freezed == loadMoreFailure ? _self.loadMoreFailure : loadMoreFailure // ignore: cast_nullable_to_non_nullable
as Failure?,recents: null == recents ? _self.recents : recents // ignore: cast_nullable_to_non_nullable
as List<String>,
  ));
}
/// Create a copy of SearchState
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


class _SearchState extends SearchState {
  const _SearchState({this.query = '', this.status = const StateStatus.initial(), this.isRetrying = false,  List<FeedCard> events = const <FeedCard>[], this.page = 1, this.hasNext = false, this.isLoadingMore = false, this.loadMoreFailure,  List<String> recents = const <String>[]}): _events = events,_recents = recents,super._();
  

/// The text in the field, as typed.
@override@JsonKey() final  String query;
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
@override@JsonKey() final  bool isLoadingMore;
/// Why the next page failed; Retry asks for it again.
@override final  Failure? loadMoreFailure;
/// The recent queries of the device, newest first.
 final  List<String> _recents;
/// The recent queries of the device, newest first.
@override@JsonKey() List<String> get recents {
  if (_recents is EqualUnmodifiableListView) return _recents;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_recents);
}


/// Create a copy of SearchState
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$SearchStateCopyWith<_SearchState> get copyWith => __$SearchStateCopyWithImpl<_SearchState>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _SearchState&&(identical(other.query, query) || other.query == query)&&(identical(other.status, status) || other.status == status)&&(identical(other.isRetrying, isRetrying) || other.isRetrying == isRetrying)&&const DeepCollectionEquality().equals(other.events, _events)&&(identical(other.page, page) || other.page == page)&&(identical(other.hasNext, hasNext) || other.hasNext == hasNext)&&(identical(other.isLoadingMore, isLoadingMore) || other.isLoadingMore == isLoadingMore)&&(identical(other.loadMoreFailure, loadMoreFailure) || other.loadMoreFailure == loadMoreFailure)&&const DeepCollectionEquality().equals(other.recents, _recents));
}


@override
int get hashCode {
    return Object.hash(runtimeType,query,status,isRetrying,const DeepCollectionEquality().hash(_events),page,hasNext,isLoadingMore,loadMoreFailure,const DeepCollectionEquality().hash(_recents));
}

@override
String toString() {
    return 'SearchState(query: $query, status: $status, isRetrying: $isRetrying, events: $events, page: $page, hasNext: $hasNext, isLoadingMore: $isLoadingMore, loadMoreFailure: $loadMoreFailure, recents: $recents)';
}


}

/// @nodoc
abstract mixin class _$SearchStateCopyWith<$Res> implements $SearchStateCopyWith<$Res> {
  factory _$SearchStateCopyWith(_SearchState value, $Res Function(_SearchState) _then) = __$SearchStateCopyWithImpl;
@override @useResult
$Res call({
 String query, StateStatus status, bool isRetrying, List<FeedCard> events, int page, bool hasNext, bool isLoadingMore, Failure? loadMoreFailure, List<String> recents
});


@override $StateStatusCopyWith<$Res> get status;

}
/// @nodoc
class __$SearchStateCopyWithImpl<$Res>
    implements _$SearchStateCopyWith<$Res> {
  __$SearchStateCopyWithImpl(this._self, this._then);

  final _SearchState _self;
  final $Res Function(_SearchState) _then;

/// Create a copy of SearchState
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? query = null,Object? status = null,Object? isRetrying = null,Object? events = null,Object? page = null,Object? hasNext = null,Object? isLoadingMore = null,Object? loadMoreFailure = freezed,Object? recents = null,}) {
  return _then(_SearchState(
query: null == query ? _self.query : query // ignore: cast_nullable_to_non_nullable
as String,status: null == status ? _self.status : status // ignore: cast_nullable_to_non_nullable
as StateStatus,isRetrying: null == isRetrying ? _self.isRetrying : isRetrying // ignore: cast_nullable_to_non_nullable
as bool,events: null == events ? _self._events : events // ignore: cast_nullable_to_non_nullable
as List<FeedCard>,page: null == page ? _self.page : page // ignore: cast_nullable_to_non_nullable
as int,hasNext: null == hasNext ? _self.hasNext : hasNext // ignore: cast_nullable_to_non_nullable
as bool,isLoadingMore: null == isLoadingMore ? _self.isLoadingMore : isLoadingMore // ignore: cast_nullable_to_non_nullable
as bool,loadMoreFailure: freezed == loadMoreFailure ? _self.loadMoreFailure : loadMoreFailure // ignore: cast_nullable_to_non_nullable
as Failure?,recents: null == recents ? _self._recents : recents // ignore: cast_nullable_to_non_nullable
as List<String>,
  ));
}

/// Create a copy of SearchState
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
