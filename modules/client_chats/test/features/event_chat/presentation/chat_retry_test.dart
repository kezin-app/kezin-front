import 'dart:async';

import 'package:client_chats/gen/l10n/client_chats_localizations.dart';
import 'package:client_chats/src/features/event_chat/domain/entities/chat_snapshot.dart';
import 'package:client_chats/src/features/event_chat/domain/usecases/load_older_messages_use_case.dart';
import 'package:client_chats/src/features/event_chat/domain/usecases/mark_chat_read_use_case.dart';
import 'package:client_chats/src/features/event_chat/domain/usecases/open_chat_use_case.dart';
import 'package:client_chats/src/features/event_chat/domain/usecases/send_chat_message_use_case.dart';
import 'package:client_chats/src/features/event_chat/domain/usecases/watch_chat_use_case.dart';
import 'package:client_chats/src/features/event_chat/presentation/blocs/chat/chat_bloc.dart';
import 'package:client_chats/src/features/event_chat/presentation/screens/chat_screen.dart';
import 'package:core/core.dart';
import 'package:dartz/dartz.dart';
import 'package:design_system/design_system.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:mocktail/mocktail.dart';
import 'package:shared/shared.dart';

import '../../../../../design_system/test/support/package_assets.dart';

class _MockOpen extends Mock implements OpenChatUseCase {}

class _MockOlder extends Mock implements LoadOlderMessagesUseCase {}

class _MockSend extends Mock implements SendChatMessageUseCase {}

class _MockWatch extends Mock implements WatchChatUseCase {}

class _MockMarkRead extends Mock implements MarkChatReadUseCase {}

const _offline = NoConnectionFailure(source: 'test');
const _unknown = UnknownFailure(source: 'test');

void main() {
  usePackageAssets();

  late _MockOpen open;

  setUp(() => open = _MockOpen());

  ChatBloc build() => ChatBloc(
    'e-1',
    open,
    _MockOlder(),
    _MockSend(),
    _MockWatch(),
    _MockMarkRead(),
  );

  test('the first load shows the loader', () async {
    final answer = Completer<Either<Failure, ChatSnapshot>>();
    when(() => open(any())).thenAnswer((_) => answer.future);
    final bloc = build()..add(const ChatStarted());
    addTearDown(bloc.close);
    await Future<void>.delayed(Duration.zero);

    expect(bloc.state.status, ChatLoadStatus.loading);
    expect(bloc.state.retrying, isFalse);
    answer.complete(const Left(_offline));
  });

  test('Retry keeps the failure with Retry loading until the answer', () async {
    when(() => open(any())).thenAnswer((_) async => const Left(_offline));
    final bloc = build()..add(const ChatStarted());
    addTearDown(bloc.close);
    await bloc.stream.firstWhere((s) => s.status == ChatLoadStatus.failed);

    final reload = Completer<Either<Failure, ChatSnapshot>>();
    when(() => open(any())).thenAnswer((_) => reload.future);
    bloc.add(const ChatStarted());
    await bloc.stream.firstWhere((s) => s.retrying);
    expect(bloc.state.status, ChatLoadStatus.failed);
    expect(bloc.state.failure, _offline);

    reload.complete(const Left(_unknown));
    await bloc.stream.firstWhere((s) => !s.retrying);
    expect(bloc.state.status, ChatLoadStatus.failed);
    expect(bloc.state.failure, _unknown);
  });

  testWidgets('Retry keeps the error view with its button loading', (
    tester,
  ) async {
    when(() => open(any())).thenAnswer((_) async => const Left(_offline));
    final bloc = build()..add(const ChatStarted());
    addTearDown(() => unawaited(bloc.close()));
    await tester.pumpWidget(
      BlocProvider.value(
        value: bloc,
        child: MaterialApp(
          locale: const Locale('en'),
          theme: KezinTheme.light(),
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
    );
    await tester.pump();
    expect(find.text('Could not load the chat'), findsOneWidget);

    final reload = Completer<Either<Failure, ChatSnapshot>>();
    when(() => open(any())).thenAnswer((_) => reload.future);
    await tester.tap(find.text('Try again'));
    await tester.pump();

    expect(find.text('Could not load the chat'), findsOneWidget);
    expect(
      find.byWidgetPredicate((w) => w is KezinButton && w.loading),
      findsOneWidget,
    );

    reload.complete(const Left(_unknown));
    await tester.pump();
    expect(
      find.byWidgetPredicate((w) => w is KezinButton && w.loading),
      findsNothing,
    );
  });
}
