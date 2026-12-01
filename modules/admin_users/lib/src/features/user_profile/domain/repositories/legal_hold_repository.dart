import 'package:admin_users/src/features/user_profile/domain/entities/place_legal_hold_params.dart';
import 'package:admin_users/src/features/user_profile/domain/entities/release_legal_hold_params.dart';
import 'package:admin_users/src/features/user_profile/domain/entities/user_profile.dart';
import 'package:core/core.dart';

abstract class LegalHoldRepository {
  /// `admin_users_create_legal_hold`.
  FutureEither<UserLegalHold> place(PlaceLegalHoldParams params);

  /// `admin_users_release_legal_hold`.
  FutureEither<UserLegalHold> release(ReleaseLegalHoldParams params);
}
