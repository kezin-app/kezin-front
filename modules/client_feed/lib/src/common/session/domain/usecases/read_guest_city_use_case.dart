import 'package:client_feed/src/common/session/domain/repositories/session_status_repository.dart';
import 'package:core/core.dart';
import 'package:dartz/dartz.dart';
import 'package:injectable/injectable.dart';
import 'package:shared/shared.dart';

/// The city a guest chose on the device (BRQ-01 S1, R2); null for a
/// signed-in user, whose city comes from the profile on the server.
@lazySingleton
class ReadGuestCityUseCase extends UseCase<String?, NoParams> {
  ReadGuestCityUseCase(this._session, this._guestChoices);

  final SessionStatusRepository _session;
  final GuestChoicesStore _guestChoices;

  @override
  FutureEither<String?> call(NoParams params) async {
    final signedIn = await _session.isSignedIn();
    return signedIn.fold(
      (failure) => Future.value(Left(failure)),
      (signedIn) async => signedIn
          ? const Right(null)
          : (await _guestChoices.read()).map((choices) => choices.cityId),
    );
  }
}
