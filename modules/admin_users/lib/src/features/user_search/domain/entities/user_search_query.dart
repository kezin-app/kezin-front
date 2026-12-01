import 'package:admin_users/src/features/user_search/domain/entities/user_search_by.dart';
import 'package:admin_users/src/features/user_search/domain/entities/user_status_filter.dart';
import 'package:equatable/equatable.dart';

/// What staff typed and chose: the search [text] (empty lists everyone,
/// newest first), what it is matched against and the status filter.
final class UserSearchQuery extends Equatable {
  const UserSearchQuery({
    this.text = '',
    this.searchBy = UserSearchBy.auto,
    this.status = UserStatusFilter.all,
  });

  static const none = UserSearchQuery();

  final String text;
  final UserSearchBy searchBy;
  final UserStatusFilter status;

  bool get hasText => text.trim().isNotEmpty;

  UserSearchQuery copyWith({
    String? text,
    UserSearchBy? searchBy,
    UserStatusFilter? status,
  }) => UserSearchQuery(
    text: text ?? this.text,
    searchBy: searchBy ?? this.searchBy,
    status: status ?? this.status,
  );

  @override
  List<Object?> get props => [text, searchBy, status];
}
