import 'dart:async';

import 'package:client_safety/src/features/reports/domain/analytics/reports_events.dart';
import 'package:client_safety/src/features/reports/domain/entities/report_case.dart';
import 'package:client_safety/src/features/reports/domain/repositories/reports_repository.dart';
import 'package:core/core.dart';
import 'package:injectable/injectable.dart';

/// Reads one of the user's own cases (BRQ-11 S2 step 2).
@lazySingleton
class GetReportCaseUseCase extends UseCase<ReportCase, String> {
  GetReportCaseUseCase(this._repository);

  final ReportsRepository _repository;

  @override
  FutureEither<ReportCase> call(String params) async {
    final result = await _repository.getCase(params);
    result.fold(
      (failure) => unawaited(
        Analytics.track(ReportsUseCaseEvent.failure('case', failure)),
      ),
      (_) {},
    );
    return result;
  }
}
