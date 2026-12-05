import 'package:core/core.dart';
import 'package:dartz/dartz.dart';
import 'package:injectable/injectable.dart';
import 'package:shared/shared.dart';

/// Whether the guest onboarding is due: the first launch, until it was
/// finished or skipped (BRQ-01 S1 step 1). Unreadable storage reads as "done",
/// so a broken device never traps the user in the onboarding.
@lazySingleton
class ShouldShowOnboardingUseCase extends UseCase<bool, NoParams> {
  ShouldShowOnboardingUseCase(this._store);

  final GuestChoicesStore _store;

  @override
  FutureEither<bool> call(NoParams params) async {
    final done = await _store.isOnboardingDone();
    // An unreadable state skips the onboarding rather than block the app.
    return Right(!done.getOrElse(() => true));
  }
}
