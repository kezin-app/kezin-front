import 'package:client_app/src/common/config/router/client_app_navigation_paths.dart';
import 'package:client_app/src/common/config/router/client_app_route_guard.dart';
import 'package:client_app/src/common/config/router/client_app_router.dart';
import 'package:client_app/src/common/presentation/navigation/account_deletion_request.dart';
import 'package:client_app/src/common/presentation/navigation/registration_request.dart';
import 'package:client_app/src/common/presentation/navigation/sign_in_request.dart';
import 'package:client_auth/client_auth.dart';
import 'package:client_preferences/client_preferences.dart';
import 'package:client_profile/client_profile.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:shared/shared.dart';

class _MockPendingWriter extends Mock implements PendingIntentWriter {}

void main() {
  late ClientAppRouter router;

  setUp(() {
    final signInRequest = SignInRequest();
    final registrationRequest = RegistrationRequest();
    final deletionRequest = AccountDeletionRequest();
    addTearDown(signInRequest.dispose);
    addTearDown(registrationRequest.dispose);
    addTearDown(deletionRequest.dispose);
    router = ClientAppRouter(
      routeGuard: ClientAppRouteGuard(
        isSignedIn: () => true,
        signInRequest: signInRequest,
        registrationRequest: registrationRequest,
        accountDeletionRequest: deletionRequest,
        pendingWriter: _MockPendingWriter(),
        profileWallName: ProfileWallRoute.name,
        requestWallName: RequestWallRoute.name,
      ),
    );
  });
  tearDown(() => router.dispose());

  final cases = <String, String>{
    ClientAppNavigationPaths.feed: FeedTabRoute.name,
    ClientAppNavigationPaths.myEvents: MyEventsTabRoute.name,
    ClientAppNavigationPaths.notifications: NotificationsTabRoute.name,
    ClientAppNavigationPaths.profile: UserProfileRoute.name,
    ClientAppNavigationPaths.profileEdit: UserProfileEditRoute.name,
    ClientAppNavigationPaths.profileAppearance:
        UserPreferencesAppearanceRoute.name,
    ClientAppNavigationPaths.profileLanguage: UserPreferencesLocaleRoute.name,
    ClientAppNavigationPaths.profileDevices: SessionsRoute.name,
  };

  test('the phone verification sits on the root router', () {
    final matches = router.matcher.match(ClientAuthPaths.phoneVerification);

    expect(matches?.first.name, PhoneVerificationWrapperRoute.name);
  });

  for (final MapEntry(key: path, value: routeName) in cases.entries) {
    test('$path resolves to $routeName', () {
      final matches = router.matcher.match(path, includePrefixMatches: true);

      expect(matches, isNotNull);
      expect(matches?.expand((match) => match.flattened).last.name, routeName);
    });
  }
}
