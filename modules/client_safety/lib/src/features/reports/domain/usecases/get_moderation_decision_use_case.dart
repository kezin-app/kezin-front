import 'dart:async';

import 'package:client_safety/src/features/reports/domain/analytics/reports_events.dart';
import 'package:client_safety/src/features/reports/domain/entities/moderation_decision.dart';
import 'package:client_safety/src/features/reports/domain/repositories/reports_repository.dart';
import 'package:core/core.dart';
import 'package:dartz/dartz.dart';
import 'package:injectable/injectable.dart';

/// Reads a moderation action about the user (BRQ-11 4.2, AC6).
@lazySingleton
class GetModerationDecisionUseCase extends UseCase<ModerationDecision, String> {
  GetModerationDecisionUseCase(this._repository);

  final ReportsRepository _repository;

  @override
  FutureEither<ModerationDecision> call(String params) async {
    try {
      final result = await _repository.getDecision(params);
      result.fold(
        (failure) => unawaited(
          Analytics.track(ReportsUseCaseEvent.failure('decision', failure)),
        ),
        (_) {},
      );
      return result;
    } on Object {
      return Left(UnknownFailure(source: '$runtimeType'));
    }
  }
}
