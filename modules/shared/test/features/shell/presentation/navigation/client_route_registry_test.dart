import 'package:flutter/widgets.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared/shared.dart';

class _OtherContract extends ClientRouteContract {
  const _OtherContract();
}

void main() {
  group('ClientRouteRegistry', () {
    test('opens a registered contract with its value', () {
      final opened = <SignInRouteContract>[];
      final registry = ClientRouteRegistry()
        ..register<SignInRouteContract>(opened.add);

      const contract = SignInRouteContract(mode: SignInMode.register);
      registry.open(contract);

      expect(opened, [contract]);
      expect(registry.canOpen(contract), isTrue);
    });

    test('throws a StateError for an unregistered contract', () {
      final registry = ClientRouteRegistry()
        ..register<SignInRouteContract>((_) {});

      expect(registry.canOpen(const _OtherContract()), isFalse);
      expect(
        () => registry.open(const _OtherContract()),
        throwsA(isA<StateError>()),
      );
    });

    test('a later registration replaces the earlier one', () {
      final calls = <String>[];
      ClientRouteRegistry()
        ..register<SignInRouteContract>((_) => calls.add('first'))
        ..register<SignInRouteContract>((_) => calls.add('second'))
        ..open(const SignInRouteContract());

      expect(calls, ['second']);
    });
  });

  test('SignInRouteContract defaults to sign-in and compares by mode', () {
    expect(const SignInRouteContract().mode, SignInMode.signIn);
    expect(
      const SignInRouteContract(),
      isNot(const SignInRouteContract(mode: SignInMode.register)),
    );
  });

  test('ClientMainTab keeps the navigation order', () {
    expect(ClientMainTab.values, [
      ClientMainTab.feed,
      ClientMainTab.myEvents,
      ClientMainTab.notifications,
      ClientMainTab.profile,
    ]);
  });

  testWidgets('openClientRoute uses the provided registry', (tester) async {
    final opened = <SignInRouteContract>[];
    final registry = ClientRouteRegistry()
      ..register<SignInRouteContract>(opened.add);
    late BuildContext context;
    await tester.pumpWidget(
      RepositoryProvider.value(
        value: registry,
        child: Builder(
          builder: (builderContext) {
            context = builderContext;
            return const SizedBox.shrink();
          },
        ),
      ),
    );

    context.openClientRoute(const SignInRouteContract());

    expect(opened, [const SignInRouteContract()]);
  });
}
