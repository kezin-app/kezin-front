import 'package:client_profile/client_profile.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:shared/shared.dart';

import 'support/path_navigation_harness.dart';

void main() {
  late PathNavigationHarness harness;

  setUp(() => harness = PathNavigationHarness());

  group('sign-in gate path (BRQ-01 R18, AC22)', () {
    for (final mode in SignInMode.values) {
      test(
        '${mode.name} requests the sign-in and blocks the navigation',
        () async {
          final opened = await harness.navigate(
            ClientAuthPaths.signInWith(mode: mode.name),
          );

          expect(opened, isFalse);
          expect(harness.signInRequest.requested.value, isTrue);
          expect(harness.registrationRequest.requested.value, isFalse);
          expect(harness.written, isEmpty);
        },
      );
    }

    test('the mode travels in the path as a primitive', () {
      final match = harness.match(
        ClientAuthPaths.signInWith(mode: SignInMode.register.name),
      );

      expect(match.queryParams.optString('mode'), SignInMode.register.name);
    });

    test('replaces a registration in progress (D6)', () async {
      harness.registrationRequest.request();

      await harness.navigate(ClientAuthPaths.signInWith());

      expect(harness.signInRequest.requested.value, isTrue);
      expect(harness.registrationRequest.requested.value, isFalse);
    });

    test('is not rerouted for a signed-in user either', () async {
      harness.signedIn = true;

      final opened = await harness.navigate(ClientAuthPaths.signInWith());

      expect(opened, isFalse);
      expect(harness.signInRequest.requested.value, isTrue);
    });

    test('pushes nothing on the stack', () async {
      await harness.navigate(ClientAuthPaths.signInWith());

      verifyNever(() => harness.stack.pushPath<Object?>(any()));
    });
  });

  group('sign-up gate path (BRQ-01 S2)', () {
    test('requests the registration and blocks the navigation', () async {
      final opened = await harness.navigate(ClientAuthPaths.signUp);

      expect(opened, isFalse);
      expect(harness.registrationRequest.requested.value, isTrue);
      expect(harness.signInRequest.requested.value, isFalse);
    });

    test('replaces a sign-in in progress', () async {
      harness.signInRequest.request();

      await harness.navigate(ClientAuthPaths.signUp);

      expect(harness.signInRequest.requested.value, isFalse);
      expect(harness.registrationRequest.requested.value, isTrue);
    });
  });

  group('deletion notice path (BRQ-01 A19)', () {
    test('opens for a guest and closes sign-in and registration', () async {
      harness.signInRequest.request();
      harness.registrationRequest.request();

      final opened = await harness.navigate(
        ClientProfilePaths.deletionNoticeDue(dueOn: '2026-12-27'),
      );

      expect(opened, isTrue);
      expect(harness.signInRequest.requested.value, isFalse);
      expect(harness.registrationRequest.requested.value, isFalse);
    });

    test('is refused for a signed-in user, who keeps the flows', () async {
      harness.signedIn = true;
      harness.signInRequest.request();

      final opened = await harness.navigate(
        ClientProfilePaths.deletionNoticeDue(dueOn: '2026-12-27'),
      );

      expect(opened, isFalse);
      expect(harness.signInRequest.requested.value, isTrue);
    });

    test('is a page of its own, not a gate', () {
      final match = harness.match(ClientProfilePaths.deletionNoticeDue());

      expect(match.name, DeletionNoticeRoute.name);
    });

    test('the due date travels in the path as a primitive', () {
      final match = harness.match(
        ClientProfilePaths.deletionNoticeDue(dueOn: '2026-12-27'),
      );

      expect(match.queryParams.optString('dueOn'), '2026-12-27');
    });
  });

  group('the risk acknowledgment path', () {
    final path = ClientAuthPaths.riskAcknowledgmentFor('participant');

    test('passes for a signed-in user', () async {
      harness.signedIn = true;
      expect(await harness.navigate(path), isTrue, reason: path);
    });

    test('is refused for a guest, with no sign-in (BRQ-01 R1)', () async {
      expect(await harness.navigate(path), isFalse, reason: path);
      expect(harness.signInRequest.requested.value, isFalse);
      expect(harness.written, isEmpty);
    });
  });
}
