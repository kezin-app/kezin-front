import 'package:client_app/gen/l10n/client_app_localizations.dart';
import 'package:client_app/src/common/presentation/navigation/pending_actions.dart';
import 'package:client_auth/client_auth.dart';
import 'package:client_events/client_events.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared/shared.dart';

import 'support/path_navigation_harness.dart';

void main() {
  group('event form path (Story 105.1, D2)', () {
    late PathNavigationHarness harness;

    setUp(() => harness = PathNavigationHarness());

    test('resolves to the event form with the place intact', () {
      final match = harness.match(
        ClientEventsPaths.createEvent(placeId: 'p-1'),
      );

      expect(match.name, EventEditorRoute.name);
      expect(match.queryParams.optString('placeId'), 'p-1');
    });

    test('the duplicate path carries the event it copies', () {
      final match = harness.match(ClientEventsPaths.duplicateEvent('e-7'));

      expect(match.name, EventEditorRoute.name);
      expect(match.queryParams.optString('duplicateOf'), 'e-7');
    });

    test('a signed-in user opens the form', () async {
      harness.signedIn = true;

      final opened = await harness.navigate(
        ClientEventsPaths.createEvent(placeId: 'p-1'),
      );

      expect(opened, isTrue);
      expect(harness.written, isEmpty);
      expect(harness.signInPushed, isFalse);
    });

    test('a guest is sent to sign-in with the pending create_event, '
        'written first', () async {
      final opened = await harness.navigate(ClientEventsPaths.createEvent());

      expect(opened, isFalse);
      expect(harness.written, [
        const PendingAction(type: PendingAction.createEventType),
      ]);
      expect(harness.signInPushedAtWrite, [false]);
      expect(harness.signInPushed, isTrue);
    });

    test('the sign-in replaces a registration in progress', () async {
      harness.openRoutes.add(RegistrationRoute.name);

      await harness.navigate(ClientEventsPaths.createEvent());
      // The push of the guard reaches the guard again, as in the router.
      await harness.navigate(harness.pushedPaths.single);

      expect(harness.openRoutes, [AuthWrapperRoute.name]);
    });
  });

  group('create_event pending action', () {
    testWidgets('names the action and opens the form path once confirmed', (
      tester,
    ) async {
      final opened = <String>[];
      final actions = PendingActionRegistry();
      registerPendingActions(actions, opened.add);
      final handler = actions.handlerFor(PendingAction.createEventType);
      expect(handler, isNotNull);

      late BuildContext context;
      await tester.pumpWidget(
        MaterialApp(
          localizationsDelegates: const [
            ClientAppLocalizations.delegate,
            ...GlobalMaterialLocalizations.delegates,
          ],
          supportedLocales: ClientAppLocalizations.supportedLocales,
          home: Builder(
            builder: (c) {
              context = c;
              return const SizedBox.shrink();
            },
          ),
        ),
      );

      expect(handler?.label(context), 'creating an event');
      await handler?.run(
        context,
        const PendingAction(type: PendingAction.createEventType),
      );

      expect(opened, [ClientEventsPaths.createEvent()]);
    });
  });
}
