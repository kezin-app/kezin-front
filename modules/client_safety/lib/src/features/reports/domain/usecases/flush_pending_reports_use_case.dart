import 'package:client_safety/src/features/reports/domain/entities/report_receipt.dart';
import 'package:client_safety/src/features/reports/domain/repositories/pending_reports_store.dart';
import 'package:client_safety/src/features/reports/domain/usecases/submit_report_use_case.dart';
import 'package:core/core.dart';
import 'package:dartz/dartz.dart';
import 'package:injectable/injectable.dart';

/// Sends the reports that waited for a network (BRQ-11 A4), oldest first,
/// with the `Idempotency-Key` they were queued with. A report the server
/// received leaves the queue and its receipt is returned, so the app can
/// show the case number; a report that still finds no network stays and
/// stops the run, like a signed-out session or a busy server; a final 4xx
/// refusal drops it, because a retry would repeat the same answer.
@lazySingleton
class FlushPendingReportsUseCase
    extends UseCase<List<ReportReceipt>, NoParams> {
  FlushPendingReportsUseCase(this._pending, this._submit);

  final PendingReportsStore _pending;
  final SubmitReportUseCase _submit;

  @override
  FutureEither<List<ReportReceipt>> call(NoParams params) async {
    final queued = await _pending.readAll();
    final drafts = queued.getOrElse(() => const []);
    final receipts = <ReportReceipt>[];
    for (final draft in drafts) {
      final sent = await _submit.send(draft);
      final failure = sent.fold<Failure?>((f) => f, (receipt) {
        receipts.add(receipt);
        return null;
      });
      if (failure == null || _isFinalRefusal(failure)) {
        await _pending.remove(draft.idempotencyKey);
      } else {
        // No network, a signed-out session or a busy server: the report
        // stays and the next run tries again.
        break;
      }
    }
    return Right(receipts);
  }

  /// A refusal a retry would repeat: the server's 4xx domain answers, not
  /// the session (401), a timeout (408), a repeat in progress (409) or the
  /// rate limit (429).
  static bool _isFinalRefusal(Failure failure) {
    if (failure is! BackendFailure) return false;
    final status = failure.details?.statusCode ?? 0;
    return status >= 400 &&
        status < 500 &&
        const {401, 408, 409, 429}.every((retry) => retry != status);
  }
}
