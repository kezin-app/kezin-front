import 'package:admin_users/src/features/user_search/domain/entities/admin_user_status.dart';
import 'package:equatable/equatable.dart';

/// One row of the staff user list (BRQ-13 S3 step 1): the display name, the
/// last four digits of the phone and the status. The list never carries a
/// full phone (R7).
final class AdminUserSummary extends Equatable {
  const AdminUserSummary({
    required this.userId,
    required this.displayName,
    required this.phoneLast4,
    required this.status,
    required this.createdAt,
  });

  final String userId;

  /// Null after the account was erased.
  final String? displayName;

  /// Null for an account without a phone.
  final String? phoneLast4;
  final AdminUserStatus status;
  final DateTime createdAt;

  @override
  List<Object?> get props => [
    userId,
    displayName,
    phoneLast4,
    status,
    createdAt,
  ];
}
