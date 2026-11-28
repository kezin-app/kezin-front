import 'package:client_auth/src/features/registration/domain/failures/registration_age_failure.dart';
import 'package:client_auth/src/features/registration/domain/rules/registration_age.dart';
import 'package:clock/clock.dart';
import 'package:core/core.dart';
import 'package:dartz/dartz.dart';
import 'package:injectable/injectable.dart';

/// The date-of-birth step (BRQ-01 S5.3, R10, A14, AC10): under 18 on
/// today's date in Asia/Almaty fails with [UnderMinimumAgeFailure] and
/// sends nothing (D5); otherwise returns the date.
@lazySingleton
class CheckRegistrationAgeUseCase extends UseCase<DateTime, DateTime> {
  @override
  FutureEither<DateTime> call(DateTime params) async {
    if (RegistrationAge.isAdultAt(params, clock.now())) return Right(params);
    return Left(
      UnderMinimumAgeFailure(
        minimumAge: RegistrationAge.minimum,
        source: '$runtimeType',
      ),
    );
  }
}
