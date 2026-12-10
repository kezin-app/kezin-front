part of 'legal_versions_bloc.dart';

final class LegalVersionsState extends Equatable {
  const LegalVersionsState({
    this.status = const StateStatus.initial(),
    this.refreshing = false,
    this.items = const [],
    this.page = 1,
    this.totalPages = 1,
    this.totalItems = 0,
    this.canWrite = false,
    this.filter = LegalVersionFilter.none,
  });

  final StateStatus status;

  /// Whether the running reload was asked for by the Refresh button, which
  /// then shows the progress, not the table.
  final bool refreshing;

  /// The loaded page; it stays while a reload runs or fails.
  final List<LegalDocumentVersion> items;

  /// 1-based.
  final int page;
  final int totalPages;
  final int totalItems;

  /// Whether the role creates versions.
  final bool canWrite;
  final LegalVersionFilter filter;

  Failure? get failure => switch (status) {
    ErrorStateStatus(:final failure) => failure,
    _ => null,
  };

  LegalVersionsState copyWith({
    StateStatus? status,
    bool? refreshing,
    List<LegalDocumentVersion>? items,
    int? page,
    int? totalPages,
    int? totalItems,
    bool? canWrite,
    LegalVersionFilter? filter,
  }) => LegalVersionsState(
    status: status ?? this.status,
    refreshing: refreshing ?? this.refreshing,
    items: items ?? this.items,
    page: page ?? this.page,
    totalPages: totalPages ?? this.totalPages,
    totalItems: totalItems ?? this.totalItems,
    canWrite: canWrite ?? this.canWrite,
    filter: filter ?? this.filter,
  );

  @override
  List<Object?> get props => [
    status,
    refreshing,
    items,
    page,
    totalPages,
    totalItems,
    canWrite,
    filter,
  ];
}
