import 'dart:async';

import 'package:client_safety/src/features/reports/domain/analytics/reports_events.dart';
import 'package:client_safety/src/features/reports/domain/entities/appeal_draft.dart';
import 'package:client_safety/src/features/reports/domain/entities/report_receipt.dart';
import 'package:client_safety/src/features/reports/domain/repositories/reports_repository.dart';
import 'package:core/core.dart';
import 'package:dartz/dartz.dart';
import 'package:injectable/injectable.dart';

/// Files an appeal (BRQ-11 S2 step 3, S4 step 2): a linked case with its own
/// deadline. An appeal needs the network and is never queued.
@lazySingleton
class CreateAppealUseCase extends UseCase<ReportReceipt, AppealDraft> {
  CreateAppealUseCase(this._repository);

  final ReportsRepository _repository;

  @override
  FutureEither<ReportReceipt> call(AppealDraft params) async {
    try {
      final result = await _repository.createAppeal(params);
      result.fold(
        (failure) => unawaited(
          Analytics.track(ReportsUseCaseEvent.failure('appeal', failure)),
        ),
        (_) {},
      );
      return result;
    } on Object {
      return Left(UnknownFailure(source: '$runtimeType'));
    }
  }
}
