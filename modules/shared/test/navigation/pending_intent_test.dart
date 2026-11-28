import 'package:flutter/widgets.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared/shared.dart';

void main() {
  group('PendingActionRegistry', () {
    PendingActionHandler handler(String label) => PendingActionHandler(
      label: (_) => label,
      run: (_, _) async {},
    );

    test('finds the handler of a registered type only', () {
      final registry = PendingActionRegistry()
        ..register('join_event', handler('join'));

      expect(registry.hasHandler('join_event'), isTrue);
      expect(registry.handlerFor('join_event'), isNotNull);
      expect(registry.hasHandler('create_event'), isFalse);
      expect(registry.handlerFor('create_event'), isNull);
    });

    test('a later registration replaces the earlier one', () {
      final first = handler('first');
      final second = handler('second');
      final registry = PendingActionRegistry()
        ..register('join_event', first)
        ..register('join_event', second);

      expect(registry.handlerFor('join_event'), same(second));
    });
  });

  group('PendingIntent', () {
    test('compares by value', () {
      expect(
        const PendingDestination.tab(ClientMainTab.profile),
        const PendingDestination.tab(ClientMainTab.profile),
      );
      expect(
        const PendingDestination.profile('a'),
        isNot(const PendingDestination.profile('b')),
      );
      expect(
        const PendingAction(type: 'join_event', eventId: 'e'),
        isNot(const PendingAction(type: 'join_event')),
      );
    });

    test('a sign-in contract carries its pending intent', () {
      expect(
        const SignInRouteContract(pending: PendingAction(type: 'x')),
        isNot(const SignInRouteContract()),
      );
    });
  });

  testWidgets('openSignInFor opens the sign-in contract with the intent', (
    tester,
  ) async {
    final opened = <ClientRouteContract>[];
    final registry = ClientRouteRegistry()
      ..register<SignInRouteContract>(opened.add);
    late BuildContext context;
    await tester.pumpWidget(
      RepositoryProvider.value(
        value: registry,
        child: Builder(
          builder: (c) {
            context = c;
            return const SizedBox.shrink();
          },
        ),
      ),
    );

    context.openSignInFor(
      const PendingDestination.tab(ClientMainTab.myEvents),
      mode: SignInMode.register,
    );

    expect(opened, [
      const SignInRouteContract(
        mode: SignInMode.register,
        pending: PendingDestination.tab(ClientMainTab.myEvents),
      ),
    ]);
  });
}
