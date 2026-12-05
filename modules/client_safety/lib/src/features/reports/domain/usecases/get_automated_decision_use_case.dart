import 'dart:async';

import 'package:client_safety/src/features/reports/domain/analytics/reports_events.dart';
import 'package:client_safety/src/features/reports/domain/entities/automated_decision.dart';
import 'package:client_safety/src/features/reports/domain/repositories/reports_repository.dart';
import 'package:core/core.dart';
import 'package:dartz/dartz.dart';
import 'package:injectable/injectable.dart';

/// Reads the notice of an automated measure about the user (BRQ-11 S4 step
/// 1, R7, AC8).
@lazySingleton
class GetAutomatedDecisionUseCase extends UseCase<AutomatedDecision, String> {
  GetAutomatedDecisionUseCase(this._repository);

  final ReportsRepository _repository;

  @override
  FutureEither<AutomatedDecision> call(String params) async {
    try {
      final result = await _repository.getAutomatedDecision(params);
      result.fold(
        (failure) => unawaited(
          Analytics.track(
            ReportsUseCaseEvent.failure('automated_decision', failure),
          ),
        ),
        (_) {},
      );
      return result;
    } on Object {
      return Left(UnknownFailure(source: '$runtimeType'));
    }
  }
}
