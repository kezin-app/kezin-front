import 'package:client_safety/src/features/reports/domain/entities/report_draft.dart';
import 'package:core/core.dart';
import 'package:dartz/dartz.dart';

/// Reports that wait for a network on the device (BRQ-11 A4).
abstract interface class PendingReportsStore {
  FutureEither<List<ReportDraft>> readAll();

  FutureEither<Unit> add(ReportDraft draft);

  FutureEither<Unit> remove(String idempotencyKey);
}
