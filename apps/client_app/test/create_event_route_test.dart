import 'package:client_app/gen/l10n/client_app_localizations.dart';
import 'package:client_app/src/common/presentation/navigation/build_client_route_registry.dart';
import 'package:client_app/src/common/presentation/navigation/pending_actions.dart';
import 'package:client_app/src/common/presentation/navigation/registration_request.dart';
import 'package:client_app/src/common/presentation/navigation/sign_in_request.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared/shared.dart';

void main() {
  group('CreateEventRouteContract opener (Story 105.1, D2)', () {
    late SignInRequest signIn;
    late List<PendingIntent> saved;

    ClientRouteRegistry build({
      required bool signedIn,
      void Function(CreateEventRouteContract contract)? openCreateEvent,
    }) => buildClientRouteRegistry(
      signIn = SignInRequest(),
      RegistrationRequest(),
      openPhoneVerification: () async => true,
      isSignedIn: () => signedIn,
      openCreateEvent: openCreateEvent,
      savePendingIntent: (intent) async => saved.add(intent),
    );

    setUp(() => saved = []);

    test('a signed-in user opens the form with the place', () {
      final opened = <CreateEventRouteContract>[];
      final registry = build(signedIn: true, openCreateEvent: opened.add);

      expect(registry.canOpen(const CreateEventRouteContract()), isTrue);
      registry.open(const CreateEventRouteContract(placeId: 'p-1'));

      expect(opened, [const CreateEventRouteContract(placeId: 'p-1')]);
      expect(saved, isEmpty);
    });

    test('a guest is sent to sign-in with the pending create_event', () async {
      final opened = <CreateEventRouteContract>[];
      final registry = build(signedIn: false, openCreateEvent: opened.add);
      registry.open(const CreateEventRouteContract());
      await Future<void>.delayed(Duration.zero);

      expect(opened, isEmpty);
      expect(saved, [const PendingAction(type: PendingAction.createEventType)]);
      expect(signIn.requested.value, isTrue);
    });

    test('has no opener without openCreateEvent', () {
      expect(
        build(signedIn: true).canOpen(const CreateEventRouteContract()),
        isFalse,
      );
    });
  });

  group('create_event pending action', () {
    testWidgets('names the action and opens the form once confirmed', (
      tester,
    ) async {
      final opened = <CreateEventRouteContract>[];
      final routes = ClientRouteRegistry()
        ..register<CreateEventRouteContract>(opened.add);
      final actions = PendingActionRegistry();
      registerPendingActions(actions, routes);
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

      expect(opened, [const CreateEventRouteContract()]);
    });
  });
}
