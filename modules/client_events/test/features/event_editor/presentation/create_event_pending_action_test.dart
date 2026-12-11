import 'package:auto_route/auto_route.dart';
import 'package:client_events/gen/l10n/client_events_localizations.dart';
import 'package:client_events/src/features/event_editor/presentation/navigation/create_event_pending_action.dart';
import 'package:design_system/design_system.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:mocktail/mocktail.dart';
import 'package:shared/shared.dart';

import '../../../../../design_system/test/support/package_assets.dart';

class _MockStackRouter extends Mock implements StackRouter {}

void main() {
  usePackageAssets();

  late _MockStackRouter router;
  late BuildContext context;

  setUp(() {
    router = _MockStackRouter();
    when(() => router.pushPath<Object?>(any())).thenAnswer((_) async => null);
  });

  Future<void> pumpApp(WidgetTester tester) => tester.pumpWidget(
    StackRouterScope(
      controller: router,
      stateHash: 0,
      child: MaterialApp(
        theme: KezinTheme.light(),
        localizationsDelegates: const [
          ...GlobalMaterialLocalizations.delegates,
          ClientEventsLocalizations.delegate,
          DesignSystemLocalizations.delegate,
          SharedLocalizations.delegate,
        ],
        supportedLocales: ClientEventsLocalizations.supportedLocales,
        home: Builder(
          builder: (builderContext) {
            context = builderContext;
            return const SizedBox();
          },
        ),
      ),
    ),
  );

  const action = PendingAction(type: PendingAction.createEventType);
  final handler = createEventPendingAction();

  testWidgets('is a sentence part, not a sentence', (tester) async {
    await pumpApp(tester);

    final label = handler.label(context);

    expect(label, 'creating an event');
    expect(label, isNot(endsWith('.')));
  });

  testWidgets('opens the event form by its path', (tester) async {
    await pumpApp(tester);

    await handler.run(context, action);

    verify(
      () => router.pushPath<Object?>(ClientEventsPaths.createEvent()),
    ).called(1);
  });
}
