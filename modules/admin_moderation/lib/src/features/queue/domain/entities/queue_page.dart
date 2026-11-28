import 'package:admin_moderation/src/features/queue/domain/entities/queue_item.dart';
import 'package:equatable/equatable.dart';

/// One page of the queue in the server's order (nearest legal deadline
/// first).
final class QueuePage extends Equatable {
  const QueuePage({
    required this.items,
    required this.page,
    required this.totalPages,
    required this.totalItems,
  });

  final List<QueueItem> items;

  /// 1-based.
  final int page;
  final int totalPages;
  final int totalItems;

  @override
  List<Object?> get props => [items, page, totalPages, totalItems];
}
