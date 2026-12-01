import 'package:equatable/equatable.dart';

/// One page of a log, newest first.
final class LogPage<T> extends Equatable {
  const LogPage({
    required this.items,
    required this.page,
    required this.totalPages,
    required this.totalItems,
  });

  final List<T> items;

  /// 1-based.
  final int page;
  final int totalPages;
  final int totalItems;

  @override
  List<Object?> get props => [items, page, totalPages, totalItems];
}

/// Rules both logs share.
abstract final class LogRules {
  static const pageSize = 25;
}
