import 'dart:async';

import 'package:auto_route/auto_route.dart';
import 'package:client_app/src/common/config/router/client_app_route_guard.dart';
import 'package:client_app/src/common/config/router/client_app_router.dart';
import 'package:client_app/src/common/presentation/navigation/account_deletion_request.dart';
import 'package:client_app/src/common/presentation/navigation/registration_request.dart';
import 'package:client_app/src/common/presentation/navigation/sign_in_request.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:shared/shared.dart';

class MockStackRouter extends Mock implements StackRouter {}

class MockPendingIntentWriter extends Mock implements PendingIntentWriter {}

class MockRouteData extends Mock implements RouteData<dynamic> {}

/// A real [ClientAppRouter] and [ClientAppRouteGuard] with a mocktail
/// [StackRouter] for what the guard pushes, so a test navigates by path and
/// reads what the guard did without building any screen.
class PathNavigationHarness {
  PathNavigationHarness({this.signedIn = false}) {
    registerFallbackValue(const PendingAction(type: 'fallback'));
    registerFallbackValue((RouteData<dynamic> _) => true);
    when(() => writer.write(any())).thenAnswer((invocation) async {
      written.add(invocation.positionalArguments.single as PendingIntent);
      signInRequestedAtWrite.add(signInRequest.requested.value);
    });
    when(() => stack.pushPath<Object?>(any())).thenAnswer((_) async => null);
    when(() => stack.removeWhere(any())).thenReturn(true);
    guard = ClientAppRouteGuard(
      isSignedIn: () => signedIn,
      isPhoneVerified: () => false,
      signInRequest: signInRequest,
      registrationRequest: registrationRequest,
      accountDeletionRequest: deletionRequest,
      pendingWriter: writer,
      profileWallName: ProfileWallRoute.name,
      requestWallName: RequestWallRoute.name,
    );
    router = ClientAppRouter(routeGuard: guard);
    addTearDown(() {
      router.dispose();
      signInRequest.dispose();
      registrationRequest.dispose();
      deletionRequest.dispose();
    });
  }

  bool signedIn;

  final SignInRequest signInRequest = SignInRequest();
  final RegistrationRequest registrationRequest = RegistrationRequest();
  final AccountDeletionRequest deletionRequest = AccountDeletionRequest();
  final MockPendingIntentWriter writer = MockPendingIntentWriter();

  /// What the guard pushes or removes on the stack.
  final MockStackRouter stack = MockStackRouter();

  late final ClientAppRouteGuard guard;
  late final ClientAppRouter router;

  /// The intents the guard wrote, in order.
  final List<PendingIntent> written = [];

  /// For each write: whether the sign-in was already requested by then.
  final List<bool> signInRequestedAtWrite = [];

  /// The route [path] resolves to on the app router, or fails the test.
  RouteMatch<dynamic> match(String path) {
    final matches = router.matcher.match(path);
    expect(matches, isNotEmpty, reason: '$path does not resolve');
    return matches?.first ?? (throw StateError('$path does not resolve'));
  }

  /// Runs [path] through the guard; `true` when the navigation continues.
  Future<bool> navigate(String path) async {
    final completer = Completer<ResolverResult>();
    final resolver = NavigationResolver(router, completer, match(path));
    guard.onNavigation(resolver, stack);
    final result = await completer.future;
    await pumpEventQueue();
    return result.continueNavigation;
  }
}
