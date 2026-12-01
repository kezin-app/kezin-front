import 'package:admin_users/src/features/user_profile/domain/entities/user_tab_row.dart';
import 'package:equatable/equatable.dart';

final class UserTabPage extends Equatable {
  const UserTabPage({
    required this.rows,
    required this.page,
    required this.totalPages,
    required this.totalItems,
  });

  final List<UserTabRow> rows;
  final int page;
  final int totalPages;
  final int totalItems;

  @override
  List<Object?> get props => [rows, page, totalPages, totalItems];
}
