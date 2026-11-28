import 'package:admin_auth/src/common/domain/entities/staff_session_end_reason.dart';
import 'package:admin_auth/src/features/sign_in/domain/repositories/sign_in_repository.dart';
import 'package:core/core.dart';
import 'package:dartz/dartz.dart';
import 'package:injectable/injectable.dart';

/// Why the server ended the last session (idle or revoked), for the notice
/// on the sign-in screen (BRQ-13 A16); null after a sign-out or on a first
/// open.
@lazySingleton
class GetSessionEndReasonUseCase
    extends UseCase<StaffSessionEndReason?, NoParams> {
  GetSessionEndReasonUseCase(this._repository);

  final SignInRepository _repository;

  @override
  FutureEither<StaffSessionEndReason?> call(NoParams params) async =>
      Right(_repository.sessionEndReason);
}
