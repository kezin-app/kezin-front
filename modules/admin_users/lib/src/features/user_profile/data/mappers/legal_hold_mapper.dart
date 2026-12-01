import 'package:admin_api/admin_api.dart';
import 'package:admin_users/src/features/user_profile/domain/entities/user_profile.dart';

extension LegalHoldResponseMapper on AdminLegalHoldResponse {
  UserLegalHold toEntity() => UserLegalHold(
    holdId: holdId,
    reason: reason,
    placedAt: placedAt,
    placedBy: placedBy.displayName,
    releasedAt: releasedAt,
  );
}
