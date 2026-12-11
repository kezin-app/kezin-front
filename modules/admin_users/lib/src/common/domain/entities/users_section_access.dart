import 'package:equatable/equatable.dart';

/// What the signed-in role may open from the users section (BRQ-13 4.2): the
/// deletion monitor for Super admin, Admin and Support, the staff accounts
/// for Super admin only.
final class UsersSectionAccess extends Equatable {
  const UsersSectionAccess({
    this.canSeeDeletions = false,
    this.canSeeStaffAccounts = false,
  });

  final bool canSeeDeletions;
  final bool canSeeStaffAccounts;

  @override
  List<Object?> get props => [canSeeDeletions, canSeeStaffAccounts];
}
