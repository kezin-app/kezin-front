import 'dart:async';

import 'package:client_safety/src/common/blocking/domain/repositories/user_blocker.dart';
import 'package:client_safety/src/common/evidence/domain/repositories/evidence_repository.dart';
import 'package:client_safety/src/features/reports/domain/analytics/reports_events.dart';
import 'package:client_safety/src/features/reports/domain/entities/report_draft.dart';
import 'package:client_safety/src/features/reports/domain/entities/report_receipt.dart';
import 'package:client_safety/src/features/reports/domain/entities/submit_report_outcome.dart';
import 'package:client_safety/src/features/reports/domain/repositories/pending_reports_store.dart';
import 'package:client_safety/src/features/reports/domain/repositories/reports_repository.dart';
import 'package:core/core.dart';
import 'package:dartz/dartz.dart';
import 'package:injectable/injectable.dart';

/// Sends a report (BRQ-11 S1 step 3, A3, A4): uploads the screenshots, then
/// `reports_create_report` with the draft's `Idempotency-Key`. A success
/// that opened a new case is counted as the anonymous `report` counter
/// (BRQ-14 S4). Without a network the draft is kept on the device and sent
/// later by `FlushPendingReportsUseCase`; no acknowledgment is shown until
/// the server's receipt. With `alsoBlockUserId` the author of a reported
/// message is blocked after the receipt (BRQ-09 S2, A8).
@lazySingleton
class SubmitReportUseCase extends UseCase<SubmitReportOutcome, ReportDraft> {
  SubmitReportUseCase(
    this._reports,
    this._evidence,
    this._pending,
    this._blocker,
  );

  final ReportsRepository _reports;
  final EvidenceRepository _evidence;
  final PendingReportsStore _pending;
  final UserBlocker _blocker;

  @override
  FutureEither<SubmitReportOutcome> call(ReportDraft params) async {
    try {
      final sent = await send(params);
      return await sent.fold(
        (failure) async {
          if (failure is NoConnectionFailure || failure is TimeoutFailure) {
            final queued = await _pending.add(params);
            return queued.fold<Either<Failure, SubmitReportOutcome>>(
              Left.new,
              (_) => const Right(ReportQueued()),
            );
          }
          unawaited(
            Analytics.track(ReportsUseCaseEvent.failure('submit', failure)),
          );
          return Left(failure);
        },
        (receipt) async {
          // "Also block" is a separate call (R6); a failed block does not
          // undo the report, and the user can block from the profile.
          final blockId = params.alsoBlockUserId;
          final blocked = blockId == null
              ? false
              : (await _blocker.block(blockId)).isRight();
          return Right(ReportSent(receipt, blocked: blocked));
        },
      );
    } on Object {
      return Left(UnknownFailure(source: '$runtimeType'));
    }
  }

  /// Uploads the evidence and creates the case; counts a new case.
  FutureEither<ReportReceipt> send(ReportDraft draft) async {
    final mediaIds = <String>[];
    for (final file in draft.evidence) {
      final uploaded = await _evidence.upload(file);
      final failure = uploaded.fold<Failure?>((f) => f, (id) {
        mediaIds.add(id);
        return null;
      });
      if (failure != null) return Left(failure);
    }
    final created = await _reports.create(draft, mediaIds);
    created.fold((_) {}, (receipt) {
      if (!receipt.isExisting) {
        unawaited(
          Analytics.track(ProductAnalyticsEvent(ProductAnalyticsName.report)),
        );
      }
    });
    return created;
  }
}
