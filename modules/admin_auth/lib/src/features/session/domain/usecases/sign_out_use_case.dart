import 'dart:async';

import 'package:admin_auth/src/features/session/domain/analytics/session_events.dart';
import 'package:admin_auth/src/features/session/domain/repositories/session_repository.dart';
import 'package:core/core.dart';
import 'package:dartz/dartz.dart';
import 'package:injectable/injectable.dart';

@lazySingleton
class SignOutUseCase extends UseCase<void, NoParams> {
  SignOutUseCase(this._repository);

  final SessionRepository _repository;

  @override
  FutureEither<void> call(NoParams params) async {
    await _repository.signOut();
    unawaited(Analytics.track(SignOutUseCaseEvent.success()));
    return const Right(null);
  }
}
