part of 'stop_words_bloc.dart';

final class StopWordsState extends Equatable {
  const StopWordsState({
    this.status = const StateStatus.initial(),
    this.items = const [],
    this.page = 1,
    this.totalPages = 1,
    this.totalItems = 0,
    this.language,
    this.severity,
    this.sortKey = StopWordSortKey.term,
    this.ascending = true,
    this.canEdit = false,
    this.loadedAt,
  });

  final StateStatus status;

  /// The loaded page; it stays while a reload runs or fails.
  final List<StopWord> items;

  /// 1-based.
  final int page;
  final int totalPages;
  final int totalItems;

  /// The filters; null shows all.
  final StopWordLanguage? language;
  final StopWordSeverity? severity;
  final StopWordSortKey sortKey;
  final bool ascending;

  /// False for Support, who reads the list only.
  final bool canEdit;
  final DateTime? loadedAt;

  Failure? get failure => switch (status) {
    ErrorStateStatus(:final failure) => failure,
    _ => null,
  };

  StopWordsState copyWith({
    StateStatus? status,
    List<StopWord>? items,
    int? page,
    int? totalPages,
    int? totalItems,
    StopWordLanguage? language,
    bool clearLanguage = false,
    StopWordSeverity? severity,
    bool clearSeverity = false,
    StopWordSortKey? sortKey,
    bool? ascending,
    bool? canEdit,
    DateTime? loadedAt,
  }) => StopWordsState(
    status: status ?? this.status,
    items: items ?? this.items,
    page: page ?? this.page,
    totalPages: totalPages ?? this.totalPages,
    totalItems: totalItems ?? this.totalItems,
    language: clearLanguage ? null : (language ?? this.language),
    severity: clearSeverity ? null : (severity ?? this.severity),
    sortKey: sortKey ?? this.sortKey,
    ascending: ascending ?? this.ascending,
    canEdit: canEdit ?? this.canEdit,
    loadedAt: loadedAt ?? this.loadedAt,
  );

  @override
  List<Object?> get props => [
    status,
    items,
    page,
    totalPages,
    totalItems,
    language,
    severity,
    sortKey,
    ascending,
    canEdit,
    loadedAt,
  ];
}
