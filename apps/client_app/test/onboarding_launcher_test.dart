import 'package:client_app/src/common/presentation/navigation/onboarding_launcher.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  Future<int> run({
    bool due = true,
    bool guest = true,
    bool throws = false,
  }) async {
    var opened = 0;
    await OnboardingLauncher(
      isDue: () async => throws ? throw StateError('x') : due,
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
}
