import 'package:client_chats/gen/l10n/client_chats_localizations.dart';
import 'package:client_chats/src/features/event_chat/domain/entities/chat_message.dart';
import 'package:client_chats/src/features/event_chat/domain/entities/chat_view.dart';
import 'package:client_chats/src/features/event_chat/presentation/blocs/chat/chat_bloc.dart';
import 'package:client_chats/src/features/event_chat/presentation/screens/chat_screen.dart';
import 'package:core/core.dart';
import 'package:design_system/design_system.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:mocktail/mocktail.dart';
import 'package:shared/shared.dart';

import '../../../../../design_system/test/support/accessibility_guidelines.dart';
import '../../../../../design_system/test/support/package_assets.dart';

class _MockChatBloc extends Mock implements ChatBloc {}

final _at = DateTime(2030, 6, 12, 18, 30);

const _chat = ChatView(
  chatId: 'c-1',
  eventId: 'e-1',
  eventTitle: 'Board games at the café',
  state: ChatState.open,
  myRole: ChatMemberRole.participant,
  canWrite: true,
  organizerBlocked: false,
  unreadCount: 0,
);

final _messages = <ChatMessage>[
  ChatUserMessage(
    messageId: 'm-1',
    createdAt: _at,
    authorId: 'u-1',
    authorName: 'Aigerim Sadykova',
    authorIsOrganizer: true,
    isOwn: false,
    text: 'We meet at the entrance at seven.',
    containsLink: false,
  ),
  ChatUserMessage(
    messageId: 'm-2',
    createdAt: _at.add(const Duration(minutes: 2)),
    authorId: 'u-2',
    authorName: 'Dauren Nurlanov',
    authorIsOrganizer: false,
    isOwn: true,
    text: 'Great, see you there!',
    containsLink: false,
  ),
  ChatRemovedMessage(
    messageId: 'm-3',
    createdAt: _at.add(const Duration(minutes: 3)),
    isOwn: false,
  ),
];

void main() {
  usePackageAssets();

  setUpAll(() => registerFallbackValue(const ChatStarted()));

  Future<void> pump(
    WidgetTester tester,
    ChatBlocState state, {
    bool dark = false,
  }) async {
    tester.view.physicalSize = const Size(400, 900);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    final bloc = _MockChatBloc();
    when(() => bloc.state).thenReturn(state);
    when(() => bloc.stream).thenAnswer((_) => const Stream.empty());
    when(bloc.close).thenAnswer((_) async {});
    when(() => bloc.add(any())).thenReturn(null);
    await tester.pumpWidget(
      RepositoryProvider<ClientRouteRegistry>(
        create: (_) => ClientRouteRegistry(),
        child: BlocProvider<ChatBloc>.value(
          value: bloc,
          child: MaterialApp(
            locale: const Locale('en'),
            theme: dark ? KezinTheme.dark() : KezinTheme.light(),
            localizationsDelegates: const [
              ...GlobalMaterialLocalizations.delegates,
              ClientChatsLocalizations.delegate,
              DesignSystemLocalizations.delegate,
              SharedLocalizations.delegate,
            ],
            supportedLocales: ClientChatsLocalizations.supportedLocales,
            home: const ChatScreen(eventId: 'e-1'),
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();
  }

  final ready = ChatBlocState(
    status: ChatLoadStatus.ready,
    chat: _chat,
    messages: _messages,
  );

  final states = <String, ChatBlocState>{
    'an open chat': ready,
    'a read-only chat': ChatBlocState(
      status: ChatLoadStatus.ready,
      chat: _chat.copyWith(
        state: ChatState.readOnly,
        canWrite: false,
        readOnlyAt: _at,
      ),
      messages: _messages,
    ),
    'a chat that failed to load': const ChatBlocState(
      status: ChatLoadStatus.failed,
      failure: NoConnectionFailure(source: 'test'),
    ),
  };

  group('accessibility (NFR-06)', () {
    for (final MapEntry(key: name, value: state) in states.entries) {
      for (final dark in [false, true]) {
        final theme = dark ? 'dark' : 'light';

        testWidgets('$name meets the guidelines ($theme)', (tester) async {
          await pump(tester, state, dark: dark);

          await expectAccessibilityGuidelines(tester);
        });
      }
    }

    testWidgets('shows the messages and the composer', (tester) async {
      await pump(tester, ready);

      expect(find.text('We meet at the entrance at seven.'), findsOneWidget);
      expect(find.byType(KezinMessageComposer), findsOneWidget);
    });

    testWidgets('reflows without clipping at 200 % text on a phone width', (
      tester,
    ) async {
      tester.platformDispatcher.textScaleFactorTestValue = 2;
      addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);
      await pump(tester, ready);
      tester.view.physicalSize = Size(360, tester.view.physicalSize.height);
      await tester.pumpAndSettle();

      expect(tester.takeException(), isNull);
    });
  });
}
