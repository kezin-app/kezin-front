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
    this.canRegister = false,
  });

  final List<QueueItem> items;

  /// 1-based.
  final int page;
  final int totalPages;
  final int totalItems;

  /// Whether the signed-in role may register a case by hand (moderator,
  /// admin, super admin; false for Support, BRQ-13 4.2); the server stays
  /// the authority.
  final bool canRegister;

  QueuePage withCanRegister({required bool canRegister}) => QueuePage(
    items: items,
    page: page,
    totalPages: totalPages,
    totalItems: totalItems,
    canRegister: canRegister,
  );

  @override
  List<Object?> get props => [
    items,
    page,
    totalPages,
    totalItems,
    canRegister,
  ];
}
