import 'package:core/core.dart';
import 'package:shared/shared.dart';

abstract class UserProfileRepository {
  /// Whether a session is stored on the device; a storage error is a
  /// failure.
  FutureEither<bool> hasSession();

  FutureEither<User> getCurrentUser({ApiCancelToken? cancelToken});

  FutureEither<UserProfile> getCurrentProfile();

  FutureEither<UserProfile> createProfile({
    required String fullName,
    UserPhoneNumber? phoneNumber,
  });

  FutureEither<UserProfile> updateProfile({
    String? fullName,
    UserPhoneNumber? phoneNumber,
  });

  FutureEither<UserProfile> updateAvatar(
    AppPickedFile avatar, {
    ApiProgressCallback? onSendProgress,
  });

  FutureEither<UserProfile> removeAvatar();

  FutureEither<User> requestAccountDeletion();

  FutureEither<void> logOut();
}
