import 'dart:async';

import 'package:auto_route/auto_route.dart';
import 'package:client_app/src/common/config/router/client_app_route_guard.dart';
import 'package:client_app/src/common/config/router/client_app_router.dart';
import 'package:client_app/src/common/presentation/navigation/account_deletion_request.dart';
import 'package:client_app/src/common/presentation/navigation/registration_request.dart';
import 'package:client_app/src/common/presentation/navigation/sign_in_request.dart';
import 'package:client_auth/client_auth.dart';
import 'package:client_events/client_events.dart';
import 'package:client_profile/client_profile.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:shared/shared.dart';

class _MockStackRouter extends Mock implements StackRouter {}

class _MockPendingWriter extends Mock implements PendingIntentWriter {}

class _MockRouteData extends Mock implements RouteData<dynamic> {}

class _FakeRouteMatch extends Fake implements RouteMatch<dynamic> {}

RouteData<dynamic> _routeNamed(String name) {
  final page = _MockRouteData();
  when(() => page.name).thenReturn(name);
  return page;
}

void main() {
  late bool signedIn;
  late bool phoneVerified;
  late SignInRequest signInRequest;
  late RegistrationRequest registrationRequest;
  late AccountDeletionRequest deletionRequest;
  late _MockPendingWriter writer;
  late _MockStackRouter stackRouter;
  late ClientAppRouteGuard guard;
  late ClientAppRouter router;
  late List<String> log;

  setUpAll(() {
    registerFallbackValue(const PendingAction(type: 'x'));
    registerFallbackValue(_FakeRouteMatch());
  });

  setUp(() {
    signedIn = false;
    phoneVerified = false;
    log = [];
    signInRequest = SignInRequest();
    registrationRequest = RegistrationRequest();
    deletionRequest = AccountDeletionRequest();
    addTearDown(signInRequest.dispose);
    addTearDown(registrationRequest.dispose);
    addTearDown(deletionRequest.dispose);
    writer = _MockPendingWriter();
    when(() => writer.write(any())).thenAnswer((_) async {
      // The sign-in flow must not be requested before the intent is written.
      log.add('write:${signInRequest.requested.value}');
    });
    stackRouter = _MockStackRouter();
    when(
      () => stackRouter.pushPath(any(), onFailure: any(named: 'onFailure')),
    ).thenAnswer((_) async => null);
    when(() => stackRouter.removeWhere(any())).thenReturn(true);
    guard = ClientAppRouteGuard(
      isSignedIn: () => signedIn,
      isPhoneVerified: () => phoneVerified,
      signInRequest: signInRequest,
      registrationRequest: registrationRequest,
      accountDeletionRequest: deletionRequest,
      pendingWriter: writer,
      profileWallName: ProfileWallRoute.name,
      requestWallName: RequestWallRoute.name,
    );
    router = ClientAppRouter(routeGuard: guard);
    addTearDown(router.dispose);
  });

  RouteMatch<dynamic> matchOf(String path) {
    final matches = router.matcher.match(path);
    if (matches == null || matches.isEmpty) {
      throw StateError('No route matches $path');
    }
    return matches.first;
  }

  /// Runs the guard for [path] the way the router does and returns whether
  /// the navigation continues.
  Future<bool> navigate(String path) async {
    final match = matchOf(path);
    final completer = Completer<ResolverResult>();
    guard.onNavigation(
      NavigationResolver(stackRouter, completer, match),
      stackRouter,
    );
    final result = await completer.future;
    await pumpEventQueue();
    return result.continueNavigation;
  }

  String? pushedPath() {
    final captured = verify(
      () => stackRouter.pushPath(
        captureAny(),
        onFailure: any(named: 'onFailure'),
      ),
    ).captured;
    return captured.isEmpty ? null : captured.single as String;
  }

  void expectNothingPushed() => verifyNever(
    () => stackRouter.pushPath(any(), onFailure: any(named: 'onFailure')),
  );

  group('routes resolve', () {
    final cases = <String, String>{
      ClientEventsPaths.eventPageOf('e1'): EventPageRoute.name,
      ClientProfilePaths.publicProfileOf('u1'): PublicProfileRoute.name,
      ClientAppPaths.profileWallOf('u1'): ProfileWallRoute.name,
      ClientAppPaths.requestWallOf('r1'): RequestWallRoute.name,
      ClientAuthPaths.signInWith(): SignInGateRoute.name,
      ClientAuthPaths.signUp: SignUpGateRoute.name,
      ClientAuthPaths.deletionNoticeDue(): DeletionNoticeGateRoute.name,
      ClientAuthPaths.phoneVerification: PhoneVerificationWrapperRoute.name,
    };
    for (final MapEntry(key: path, value: name) in cases.entries) {
      test('$path resolves to $name', () {
        expect(matchOf(path).name, name);
      });
    }
  });

  group('primitive arguments arrive intact', () {
    test('the event id reaches the event page route', () {
      final match = matchOf(
        ClientEventsPaths.eventPageOf('e-1_x'),
      );

      expect(match.name, EventPageRoute.name);
      expect(match.params.getString('eventId'), 'e-1_x');
    });

    test('the user id reaches the wall and the profile', () {
      for (final path in [
        ClientAppPaths.profileWallOf('u-1_x'),
        ClientProfilePaths.publicProfileOf('u-1_x'),
      ]) {
        expect(
          matchOf(path).params.getString('userId'),
          'u-1_x',
          reason: path,
        );
      }
    });

    test('query values reach the report route', () {
      final path = ClientSafetyPaths.reportOf(
        kind: ReportTargetKind.event.name,
        targetId: 'e1',
        subject: 'a & b',
      );
      final query = matchOf(path).queryParams;

      expect(query.getString('kind'), ReportTargetKind.event.name);
      expect(query.getString('targetId'), 'e1');
      expect(query.getString('subject'), 'a & b');
    });
  });

  group('gate paths', () {
    test('sign-in flips the sign-in request and blocks', () async {
      registrationRequest.request();

      final proceeds = await navigate(ClientAuthPaths.signInWith());

      expect(proceeds, isFalse);
      expect(signInRequest.requested.value, isTrue);
      expect(registrationRequest.requested.value, isFalse);
    });

    test('sign-in works for a signed-in user too', () async {
      signedIn = true;

      expect(await navigate(ClientAuthPaths.signInWith()), isFalse);
      expect(signInRequest.requested.value, isTrue);
    });

    test('sign-up flips the registration request and blocks', () async {
      signInRequest.request();

      final proceeds = await navigate(ClientAuthPaths.signUp);

      expect(proceeds, isFalse);
      expect(registrationRequest.requested.value, isTrue);
      expect(signInRequest.requested.value, isFalse);
    });

    test('the deletion notice carries dueOn and blocks', () async {
      signInRequest.request();
      registrationRequest.request();
      final dueOn = DateTime.utc(2026, 12, 31);

      final proceeds = await navigate(
        ClientAuthPaths.deletionNoticeDue(dueOn: dueOn.toIso8601String()),
      );

      expect(proceeds, isFalse);
      expect(deletionRequest.notice.value, AccountDeletionNotice(dueOn: dueOn));
      expect(signInRequest.requested.value, isFalse);
      expect(registrationRequest.requested.value, isFalse);
    });

    test('the deletion notice without a date has no dueOn', () async {
      await navigate(ClientAuthPaths.deletionNoticeDue());
      expect(deletionRequest.notice.value, const AccountDeletionNotice());
    });

    test('an unreadable dueOn is dropped', () async {
      await navigate(ClientAuthPaths.deletionNoticeDue(dueOn: 'soon'));
      expect(deletionRequest.notice.value, const AccountDeletionNotice());
    });
  });

  group('a guest', () {
    test('opens the event page', () async {
      expect(await navigate(ClientEventsPaths.eventPageOf('e1')), isTrue);
      expectNothingPushed();
      expect(signInRequest.requested.value, isFalse);
    });

    test('meets the registration wall on a profile', () async {
      final proceeds = await navigate(ClientProfilePaths.publicProfileOf('u1'));

      expect(proceeds, isFalse);
      expect(pushedPath(), ClientAppPaths.profileWallOf('u1'));
      verifyNever(() => stackRouter.removeWhere(any()));
    });

    test('meets the registration wall on a request', () async {
      final proceeds = await navigate(ClientProfilePaths.requestDetailOf('r1'));

      expect(proceeds, isFalse);
      expect(pushedPath(), ClientAppPaths.requestWallOf('r1'));
    });

    test('reports through the complaint channel, query kept', () async {
      final proceeds = await navigate(
        ClientSafetyPaths.reportOf(
          kind: ReportTargetKind.event.name,
          targetId: 'e1',
          subject: 'Loud party',
          authorId: 'u2',
          authorName: 'Aigul',
        ),
      );

      expect(proceeds, isFalse);
      expect(
        pushedPath(),
        ClientSafetyPaths.guestComplaintOf(
          kind: ReportTargetKind.event.name,
          targetId: 'e1',
          subject: 'Loud party',
          authorId: 'u2',
          authorName: 'Aigul',
        ),
      );
    });

    test('a report without a kind is a platform complaint', () async {
      await navigate(ClientSafetyPaths.reportForm);

      expect(
        pushedPath(),
        ClientSafetyPaths.guestComplaintOf(
          kind: ReportTargetKind.platform.name,
        ),
      );
    });

    test('is signed in first for the chat, with the pending action', () async {
      final proceeds = await navigate(ClientChatsPaths.chatOf('e1'));

      expect(proceeds, isFalse);
      final action =
          verify(() => writer.write(captureAny())).captured.single
              as PendingAction;
      expect(action.type, PendingAction.openChatType);
      expect(action.eventId, 'e1');
      // The action was written before the sign-in flow was requested.
      expect(log, ['write:false']);
      expect(signInRequest.requested.value, isTrue);
      expectNothingPushed();
    });

    test('is signed in first for the event form, with the action', () async {
      final proceeds = await navigate(ClientEventsPaths.createEvent());

      expect(proceeds, isFalse);
      final action =
          verify(() => writer.write(captureAny())).captured.single
              as PendingAction;
      expect(action.type, PendingAction.createEventType);
      expect(log, ['write:false']);
      expect(signInRequest.requested.value, isTrue);
    });

    test('the event form with a duplicate also needs sign-in', () async {
      expect(
        await navigate(ClientEventsPaths.duplicateEvent('e1')),
        isFalse,
      );
      expect(signInRequest.requested.value, isTrue);
    });

    test('is signed in first to block, with no pending action', () async {
      final proceeds = await navigate(
        ClientSafetyPaths.blockOf(userId: 'u2', name: 'Aigul'),
      );

      expect(proceeds, isFalse);
      verifyNever(() => writer.write(any()));
      expect(signInRequest.requested.value, isTrue);
    });

    test('cannot open the scanner', () async {
      final proceeds = await navigate(ClientAttendancePaths.scannerOf('e1'));

      expect(proceeds, isFalse);
      verifyNever(() => writer.write(any()));
      expect(signInRequest.requested.value, isFalse);
      expectNothingPushed();
    });

    test('a sign-in request drops a registration request', () async {
      registrationRequest.request();

      await navigate(ClientChatsPaths.chatOf('e1'));

      expect(registrationRequest.requested.value, isFalse);
      expect(signInRequest.requested.value, isTrue);
    });

    test('the private invitation and the walls pass untouched (BRQ-01 R1, '
        'BRQ-07 A2)', () async {
      for (final path in [
        ClientEventsPaths.privateInviteOf('tok'),
        ClientAppPaths.profileWallOf('u1'),
        ClientAppPaths.requestWallOf('r1'),
      ]) {
        expect(await navigate(path), isTrue, reason: path);
      }
      expectNothingPushed();
      verifyNever(() => writer.write(any()));
    });

    test(
      'any other page is closed and opens the sign-in (BRQ-01 R1)',
      () async {
        for (final path in [
          ClientAttendancePaths.eventQrOf('e1'),
          ClientAttendancePaths.checkOffOf('e1'),
          ClientEventsPaths.privateLinkOf('e1'),
          ClientEventsPaths.inviteUsersOf('e1'),
          ClientSafetyPaths.appealOf('a1'),
          ClientSafetyPaths.reportCaseOf('c1'),
          ClientSafetyPaths.decisionOf('d1'),
          ClientSafetyPaths.automatedDecisionOf('d1'),
        ]) {
          signInRequest.clear();
          expect(await navigate(path), isFalse, reason: path);
          expect(signInRequest.requested.value, isTrue, reason: path);
        }
        verifyNever(() => writer.write(any()));
      },
    );

    test('the account pages resume on the Profile tab (BRQ-01 S11)', () async {
      for (final path in [
        ClientProfilePaths.myRequests,
        ClientProfilePaths.dataExport,
        ClientProfilePaths.deleteAccount,
        ClientSafetyPaths.blockedUsers,
        ClientNotificationsPaths.settings,
      ]) {
        signInRequest.clear();
        clearInteractions(writer);
        expect(await navigate(path), isFalse, reason: path);
        verify(
          () =>
              writer.write(const PendingDestination.tab(ClientMainTab.profile)),
        ).called(1);
        expect(signInRequest.requested.value, isTrue, reason: path);
      }
    });
  });

  group('the phone verification', () {
    test('is refused for a guest', () async {
      expect(await navigate(ClientAuthPaths.phoneVerification), isFalse);
      expectNothingPushed();
    });

    test('is refused for a user whose phone is verified', () async {
      signedIn = true;
      phoneVerified = true;

      expect(await navigate(ClientAuthPaths.phoneVerification), isFalse);
    });

    test('opens for a signed-in user whose phone is not verified', () async {
      signedIn = true;

      expect(await navigate(ClientAuthPaths.phoneVerification), isTrue);
    });
  });

  group('a signed-in user', () {
    setUp(() => signedIn = true);

    test('opens a profile and drops the wall under it', () async {
      final proceeds = await navigate(ClientProfilePaths.publicProfileOf('u1'));

      expect(proceeds, isTrue);
      expectNothingPushed();
      final predicate =
          verify(() => stackRouter.removeWhere(captureAny())).captured.single
              as bool Function(RouteData<dynamic>);
      expect(predicate(_routeNamed(ProfileWallRoute.name)), isTrue);
      expect(predicate(_routeNamed(RequestWallRoute.name)), isFalse);
      expect(predicate(_routeNamed(PublicProfileRoute.name)), isFalse);
    });

    test('opens a request and drops the wall under it', () async {
      expect(await navigate(ClientProfilePaths.requestDetailOf('r1')), isTrue);
      final predicate =
          verify(() => stackRouter.removeWhere(captureAny())).captured.single
              as bool Function(RouteData<dynamic>);
      expect(predicate(_routeNamed(RequestWallRoute.name)), isTrue);
      expect(predicate(_routeNamed(ProfileWallRoute.name)), isFalse);
      expectNothingPushed();
    });

    test('opens the report form', () async {
      final proceeds = await navigate(
        ClientSafetyPaths.reportOf(kind: ReportTargetKind.event.name),
      );

      expect(proceeds, isTrue);
      expectNothingPushed();
    });

    test('opens the account pages and the walls are refused', () async {
      for (final path in [
        ClientProfilePaths.myRequests,
        ClientProfilePaths.dataExport,
        ClientProfilePaths.deleteAccount,
        ClientSafetyPaths.blockedUsers,
        ClientAttendancePaths.eventQrOf('e1'),
        ClientSafetyPaths.appealOf('a1'),
      ]) {
        expect(await navigate(path), isTrue, reason: path);
      }
      for (final path in [
        ClientAppPaths.profileWallOf('u1'),
        ClientAppPaths.requestWallOf('r1'),
      ]) {
        expect(await navigate(path), isFalse, reason: path);
      }
      verifyNever(() => writer.write(any()));
      expect(signInRequest.requested.value, isFalse);
      expectNothingPushed();
    });

    test('opens the chat, the event form, block and the scanner', () async {
      for (final path in [
        ClientChatsPaths.chatOf('e1'),
        ClientEventsPaths.createEvent(),
        ClientSafetyPaths.blockOf(userId: 'u2', name: 'Aigul'),
        ClientAttendancePaths.scannerOf('e1'),
      ]) {
        expect(await navigate(path), isTrue, reason: path);
      }
      verifyNever(() => writer.write(any()));
      expect(signInRequest.requested.value, isFalse);
      expectNothingPushed();
    });
  });
}
