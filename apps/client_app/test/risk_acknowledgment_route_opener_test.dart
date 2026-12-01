import 'dart:async';

import 'package:client_app/src/common/presentation/navigation/build_client_route_registry.dart';
import 'package:client_app/src/common/presentation/navigation/registration_request.dart';
import 'package:client_app/src/common/presentation/navigation/sign_in_request.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared/shared.dart';

void main() {
  group('RiskAcknowledgmentRouteContract opener (Story 104.1)', () {
    ClientRouteRegistry build(
      Future<bool?> Function(AcknowledgmentKind kind)? open,
    ) => buildClientRouteRegistry(
      SignInRequest(),
      RegistrationRequest(),
      openPhoneVerification: () async => true,
      openRiskAcknowledgment: open,
    );

    test('opens the screen of the kind and reports the answer', () async {
      final opened = <AcknowledgmentKind>[];
      final answers = <bool>[];
      final registry = build((kind) async {
        opened.add(kind);
        return true;
      });

      registry.open(
        RiskAcknowledgmentRouteContract(
          kind: AcknowledgmentKind.organizer,
          onCompleted: answers.add,
        ),
      );
      await Future<void>.delayed(Duration.zero);

      expect(opened, [AcknowledgmentKind.organizer]);
      expect(answers, [true]);
    });

    test('a closed screen is reported as not accepted', () async {
      final answers = <bool>[];
      final registry = build((_) async => null);

      registry.open(
        RiskAcknowledgmentRouteContract(
          kind: AcknowledgmentKind.participant,
          onCompleted: answers.add,
        ),
      );
      await Future<void>.delayed(Duration.zero);

      expect(answers, [false]);
    });

    test('a throwing opener or route is reported as not accepted', () async {
      final answers = <bool>[];
      final sync = build((_) => throw StateError('no router'));
      final async = build((_) => Future<bool?>.error(StateError('x')));

      for (final registry in [sync, async]) {
        registry.open(
          RiskAcknowledgmentRouteContract(
            kind: AcknowledgmentKind.participant,
            onCompleted: answers.add,
          ),
        );
      }
      await Future<void>.delayed(Duration.zero);

      expect(answers, [false, false]);
    });

    test('has no opener without openRiskAcknowledgment', () {
      expect(
        build(null).canOpen(
          RiskAcknowledgmentRouteContract(
            kind: AcknowledgmentKind.participant,
            onCompleted: (_) {},
          ),
        ),
        isFalse,
      );
    });
  });
}
