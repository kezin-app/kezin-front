import 'package:client_auth/client_auth.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:shared/shared.dart';

import 'support/path_navigation_harness.dart';

void main() {
  group('risk acknowledgment path (Story 104.1)', () {
    late PathNavigationHarness harness;

    setUp(() => harness = PathNavigationHarness());

    for (final kind in AcknowledgmentKind.values) {
      test('${kind.name} resolves to the screen with the kind intact', () {
        final match = harness.match(
          ClientAuthPaths.riskAcknowledgmentFor(kind.name),
        );

        expect(match.name, RiskAcknowledgmentRoute.name);
        expect(match.params.getString('kind'), kind.name);
      });
    }

    for (final signedIn in [false, true]) {
      test('passes the guard for ${signedIn ? 'a user' : 'a guest'}', () async {
        harness.signedIn = signedIn;

        final opened = await harness.navigate(
          ClientAuthPaths.riskAcknowledgmentFor(
            AcknowledgmentKind.organizer.name,
          ),
        );

        expect(opened, isTrue);
        expect(harness.written, isEmpty);
        expect(harness.signInRequest.requested.value, isFalse);
        verifyNever(() => harness.stack.pushPath<Object?>(any()));
      });
    }
  });
}
