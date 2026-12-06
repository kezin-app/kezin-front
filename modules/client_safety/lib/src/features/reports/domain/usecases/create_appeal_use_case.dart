import 'dart:async';

import 'package:client_safety/src/common/evidence/domain/repositories/evidence_repository.dart';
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
  CreateAppealUseCase(this._repository, this._evidence);

  final ReportsRepository _repository;
  final EvidenceRepository _evidence;

  @override
  FutureEither<ReportReceipt> call(AppealDraft params) async {
    final mediaIds = <String>[];
    for (final file in params.evidence) {
      final uploaded = await _evidence.upload(file);
      final failure = uploaded.fold<Failure?>((f) => f, (id) {
        mediaIds.add(id);
        return null;
      });
      if (failure != null) {
        unawaited(
          Analytics.track(ReportsUseCaseEvent.failure('appeal', failure)),
        );
        return Left(failure);
      }
    }
    final result = await _repository.createAppeal(params, mediaIds);
    result.fold(
      (failure) => unawaited(
        Analytics.track(ReportsUseCaseEvent.failure('appeal', failure)),
      ),
      (_) {},
    );
    return result;
  }
}
