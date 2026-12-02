import 'dart:async';

import 'package:client_safety/src/features/reports/domain/analytics/reports_events.dart';
import 'package:client_safety/src/features/reports/domain/entities/report_category.dart';
import 'package:client_safety/src/features/reports/domain/repositories/reports_repository.dart';
import 'package:core/core.dart';
import 'package:dartz/dartz.dart';
import 'package:injectable/injectable.dart';
import 'package:shared/shared.dart';

/// The categories the server allows for a kind of target (BRQ-11 S1 step 2).
@lazySingleton
class ListReportCategoriesUseCase
    extends UseCase<List<ReportCategory>, ReportTargetKind> {
  ListReportCategoriesUseCase(this._repository);

  final ReportsRepository _repository;

  @override
  FutureEither<List<ReportCategory>> call(ReportTargetKind params) async {
    try {
      final result = await _repository.categories(params);
      result.fold(
        (failure) => unawaited(
          Analytics.track(ReportsUseCaseEvent.failure('categories', failure)),
        ),
        (_) {},
      );
      return result;
    } on Object {
      return Left(UnknownFailure(source: '$runtimeType'));
    }
  }
}
