import 'package:flutter/widgets.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared/admin_navigation.dart';

class _UserProfileContract extends AdminRouteContract {
  const _UserProfileContract(this.userId);

  final String userId;

  @override
  List<Object?> get props => [userId];
}

class _OtherContract extends AdminRouteContract {
  const _OtherContract();
}

void main() {
  group('AdminRouteRegistry', () {
    test('opens a registered contract with its value', () {
      final opened = <_UserProfileContract>[];
      final registry = AdminRouteRegistry()
        ..register<_UserProfileContract>(opened.add);

      const contract = _UserProfileContract('user-1');
      registry.open(contract);

      expect(opened, [contract]);
      expect(registry.canOpen(contract), isTrue);
    });

    test('a contract without an opener cannot open and throws', () {
      final registry = AdminRouteRegistry()
        ..register<_UserProfileContract>((_) {});

      expect(registry.canOpen(const _OtherContract()), isFalse);
      expect(
        () => registry.open(const _OtherContract()),
        throwsStateError,
      );
    });

    test('a later registration replaces the earlier one', () {
      final first = <String>[];
      final second = <String>[];
      AdminRouteRegistry()
        ..register<_UserProfileContract>((c) => first.add(c.userId))
        ..register<_UserProfileContract>((c) => second.add(c.userId))
        ..open(const _UserProfileContract('user-2'));

      expect(first, isEmpty);
      expect(second, ['user-2']);
    });

    testWidgets('the context extension reads the provided registry', (
      tester,
    ) async {
      final opened = <String>[];
      final registry = AdminRouteRegistry()
        ..register<_UserProfileContract>((c) => opened.add(c.userId));
      late BuildContext inner;
      await tester.pumpWidget(
        RepositoryProvider.value(
          value: registry,
          child: Builder(
            builder: (context) {
              inner = context;
              return const SizedBox();
            },
          ),
        ),
      );

      expect(inner.canOpenAdminRoute(const _UserProfileContract('a')), isTrue);
      expect(inner.canOpenAdminRoute(const _OtherContract()), isFalse);
      inner.openAdminRoute(const _UserProfileContract('a'));

      expect(opened, ['a']);
    });
  });
}
