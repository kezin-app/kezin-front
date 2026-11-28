import 'package:client_app/src/common/presentation/navigation/pending_intent_coordinator.dart';
import 'package:client_app/src/common/presentation/navigation/pending_intent_wiring.dart';
import 'package:client_app/src/common/presentation/navigation/pending_tab_selection.dart';
import 'package:client_auth/client_auth.dart';
import 'package:client_profile/client_profile.dart';
import 'package:core/core.dart';
import 'package:dartz/dartz.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:shared/shared.dart';

class _MockUserBloc extends Mock implements UserBloc {}

class _MockResolve extends Mock implements ResolvePendingIntentUseCase {}

class _MockClear extends Mock implements ClearPendingIntentUseCase {}

void main() {
  late _MockResolve resolve;
  late _MockClear clear;
  late bool reSignIn;
  late List<String> log;
  late PendingIntentWiring wiring;

  setUpAll(() {
    registerFallbackValue(const NoParams());
    registerFallbackValue(
      ResolvePendingIntentParams(
        user: User(
          id: 'u',
          email: 'e',
          role: UserRole.user,
          status: UserStatus.active,
          isVerified: true,
          createdAt: DateTime.utc(2026),
          isUserDataUploaded: true,
        ),
        handlers: PendingActionRegistry(),
      ),
    );
  });

  setUp(() {
    final userBloc = _MockUserBloc();
    final user = User(
      id: 'user-1',
      email: 'user@example.com',
      role: UserRole.user,
      status: UserStatus.active,
      isVerified: true,
      createdAt: DateTime.utc(2026),
      isUserDataUploaded: true,
    );
    when(() => userBloc.state).thenReturn(
      UserState(user: user, status: const StateStatus.success()),
    );
    when(() => userBloc.stream).thenAnswer((_) => const Stream.empty());
    resolve = _MockResolve();
    clear = _MockClear();
    log = [];
    reSignIn = false;
    when(() => resolve(any())).thenAnswer((_) async {
      log.add('resolve');
      return const Right(NoPendingResolution());
    });
    when(() => clear(any())).thenAnswer((_) async {
      log.add('clear');
      return const Right(unit);
    });
    final tabs = PendingTabSelection();
    addTearDown(tabs.dispose);
    wiring = PendingIntentWiring(
      coordinator: PendingIntentCoordinator(
        userBloc: userBloc,
        resolveUseCase: resolve,
        clearUseCase: clear,
        handlers: PendingActionRegistry(),
        routes: ClientRouteRegistry(),
        tabSelection: tabs,
        context: () => null,
      ),
      completeReSignIn: () => reSignIn,
    );
  });

  test('a sign-in completion reaches the coordinator', () async {
    wiring.onAuthenticated();
    await pumpEventQueue();

    expect(log, ['resolve']);
  });

  test('a re-sign-in after a session end resumes nothing', () async {
    reSignIn = true;

    wiring.onAuthenticated();
    await pumpEventQueue();

    expect(log, isEmpty);
  });

  test('logout clears first, then logs out', () async {
    await wiring.onLoggedOut(() => log.add('logout'));

    expect(log, ['clear', 'logout']);
  });

  test('another account after a session end reaches clear', () async {
    wiring.onOtherAccountSignedIn();
    await pumpEventQueue();

    expect(log, ['clear']);
  });
}
