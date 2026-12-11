import 'package:client_feed/src/features/onboarding/domain/usecases/should_show_onboarding_use_case.dart';
import 'package:client_feed/src/features/onboarding/presentation/helpers/onboarding_launcher.dart';
import 'package:core/core.dart';
import 'package:dartz/dartz.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';

class _MockShouldShow extends Mock implements ShouldShowOnboardingUseCase {}

void main() {
  late _MockShouldShow shouldShow;

  setUpAll(() => registerFallbackValue(const NoParams()));

  setUp(() {
    shouldShow = _MockShouldShow();
    sl.registerSingleton<ShouldShowOnboardingUseCase>(shouldShow);
  });

  tearDown(() async {
    if (sl.isRegistered<ShouldShowOnboardingUseCase>()) {
      await sl.unregister<ShouldShowOnboardingUseCase>();
    }
  });

  Future<int> run({
    bool due = true,
    bool guest = true,
    bool throws = false,
    bool failure = false,
  }) async {
    when(() => shouldShow(any())).thenAnswer((_) async {
      if (throws) throw StateError('x');
      if (failure) return const Left(NoConnectionFailure(source: 'test'));
      return Right(due);
    });
    var opened = 0;
    await OnboardingLauncher(
      isGuest: () async => guest,
      open: () => opened++,
    ).run();
    return opened;
  }

  test('the first launch of a guest opens the onboarding', () async {
    expect(await run(), 1);
  });

  test('once finished or skipped it does not open again', () async {
    expect(await run(due: false), 0);
  });

  test('a signed-in user never sees it', () async {
    expect(await run(guest: false), 0);
  });

  test('a failure leaves the app where it is', () async {
    expect(await run(throws: true), 0);
  });

  test('an unreadable answer leaves the app where it is', () async {
    expect(await run(failure: true), 0);
  });

  test('without the use case in the container it opens nothing', () async {
    await sl.unregister<ShouldShowOnboardingUseCase>();
    var opened = 0;

    await OnboardingLauncher(
      isGuest: () async => true,
      open: () => opened++,
    ).run();

    expect(opened, 0);
  });
}
