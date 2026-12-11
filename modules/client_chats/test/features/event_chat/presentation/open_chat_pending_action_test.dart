import 'package:auto_route/auto_route.dart';
import 'package:client_chats/gen/l10n/client_chats_localizations.dart';
import 'package:client_chats/src/features/event_chat/presentation/navigation/open_chat_pending_action.dart';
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
          ClientChatsLocalizations.delegate,
          DesignSystemLocalizations.delegate,
          SharedLocalizations.delegate,
        ],
        supportedLocales: ClientChatsLocalizations.supportedLocales,
        home: Builder(
          builder: (builderContext) {
            context = builderContext;
            return const SizedBox();
          },
        ),
      ),
    ),
  );

  final handler = openChatPendingAction();

  testWidgets('is a sentence part, not a sentence', (tester) async {
    await pumpApp(tester);

    final label = handler.label(context);

    expect(label, 'opening the chat');
    expect(label, isNot(endsWith('.')));
  });

  testWidgets('opens the chat of the event by its path', (tester) async {
    await pumpApp(tester);

    await handler.run(
      context,
      const PendingAction(type: PendingAction.openChatType, eventId: 'e-1'),
    );

    verify(
      () => router.pushPath<Object?>(ClientChatsPaths.chatOf('e-1')),
    ).called(1);
  });

  testWidgets('an action without an event opens nothing', (tester) async {
    await pumpApp(tester);

    await handler.run(
      context,
      const PendingAction(type: PendingAction.openChatType),
    );

    verifyNever(() => router.pushPath<Object?>(any()));
  });
}
