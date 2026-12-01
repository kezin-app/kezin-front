import 'package:admin_users/src/features/user_profile/domain/entities/commercial_badge.dart';
import 'package:admin_users/src/features/user_profile/domain/entities/commercial_badge_params.dart';
import 'package:core/core.dart';

abstract class CommercialBadgeRepository {
  /// `admin_users_set_commercial_badge`.
  FutureEither<CommercialBadge> set(CommercialBadgeParams params);
}
