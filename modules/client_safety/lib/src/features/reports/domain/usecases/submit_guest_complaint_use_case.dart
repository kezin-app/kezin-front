import 'dart:async';

import 'package:client_safety/src/features/reports/domain/analytics/reports_events.dart';
import 'package:client_safety/src/features/reports/domain/entities/guest_complaint_draft.dart';
import 'package:client_safety/src/features/reports/domain/entities/guest_complaint_receipt.dart';
import 'package:client_safety/src/features/reports/domain/repositories/guest_complaints_repository.dart';
import 'package:core/core.dart';
import 'package:dartz/dartz.dart';
import 'package:injectable/injectable.dart';

/// Sends the complaint of a guest (BRQ-11 A1, AC3). A guest has no queue:
/// without a network the form stays and says so.
@lazySingleton
class SubmitGuestComplaintUseCase
    extends UseCase<GuestComplaintReceipt, GuestComplaintDraft> {
  SubmitGuestComplaintUseCase(this._repository);

  final GuestComplaintsRepository _repository;

  @override
  FutureEither<GuestComplaintReceipt> call(GuestComplaintDraft params) async {
    try {
      final result = await _repository.submit(params);
      result.fold(
        (failure) => unawaited(
          Analytics.track(
            ReportsUseCaseEvent.failure('guest_submit', failure),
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
