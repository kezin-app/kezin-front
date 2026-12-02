import 'dart:async';

import 'package:client_safety/src/features/reports/domain/analytics/reports_events.dart';
import 'package:client_safety/src/features/reports/domain/entities/report_category.dart';
import 'package:client_safety/src/features/reports/domain/repositories/guest_complaints_repository.dart';
import 'package:core/core.dart';
import 'package:dartz/dartz.dart';
import 'package:injectable/injectable.dart';
import 'package:shared/shared.dart';

/// The categories a guest may choose for an event or for Kezin itself.
@lazySingleton
class ListGuestComplaintCategoriesUseCase
    extends UseCase<List<ReportCategory>, ReportTargetKind> {
  ListGuestComplaintCategoriesUseCase(this._repository);

  final GuestComplaintsRepository _repository;

  @override
  FutureEither<List<ReportCategory>> call(ReportTargetKind params) async {
    try {
      final result = await _repository.categories(params);
      result.fold(
        (failure) => unawaited(
          Analytics.track(
            ReportsUseCaseEvent.failure('guest_categories', failure),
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
