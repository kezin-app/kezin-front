import 'package:client_safety/src/features/reports/data/api/kezin_reports_api.dart'
    as api;
import 'package:client_safety/src/features/reports/data/datasources/guest_complaints_remote_data_source.dart';
import 'package:client_safety/src/features/reports/domain/entities/guest_complaint_draft.dart';
import 'package:client_safety/src/features/reports/domain/entities/guest_complaint_receipt.dart';
import 'package:client_safety/src/features/reports/domain/entities/report_category.dart';
import 'package:client_safety/src/features/reports/domain/repositories/guest_complaints_repository.dart';
import 'package:core/core.dart';
import 'package:dartz/dartz.dart';
import 'package:injectable/injectable.dart';
import 'package:shared/shared.dart';

@Singleton(as: GuestComplaintsRepository)
class GuestComplaintsRepositoryImpl implements GuestComplaintsRepository {
  GuestComplaintsRepositoryImpl(this._remote);

  final GuestComplaintsRemoteDataSource _remote;

  @override
  FutureEither<List<ReportCategory>> categories(ReportTargetKind kind) =>
      _run('categories', () async {
        final page = await _remote.categories(
          kind == ReportTargetKind.event
              ? api.ReportTargetType.event
              : api.ReportTargetType.platform,
        );
        return [
          for (final item in page.items)
            ReportCategory(
              code: item.code.value,
              label: item.label,
              showsEmergencyHint: item.showsEmergencyHint,
              allowsImageRightsClaim: item.allowsImageRightsClaim,
            ),
        ];
      });

  @override
  FutureEither<GuestComplaintReceipt> submit(GuestComplaintDraft draft) =>
      _run('submit', () async {
        final date = draft.offlineDate;
        final response = await _remote.submit(
          api.ReportGuestComplaintRequest(
            email: draft.email,
            targetType: draft.eventId == null
                ? api.ReportGuestTargetType.platform
                : api.ReportGuestTargetType.event,
            eventId: draft.eventId,
            category: api.ReportCategoryCode.fromJson(draft.categoryCode),
            description: draft.description,
            happenedOffline: draft.happenedOffline,
            offlineDate: draft.happenedOffline && date != null
                ? _isoDate(date)
                : null,
          ),
        );
        return GuestComplaintReceipt(
          caseNumber: response.caseNumber,
          dueAt: response.dueAt,
        );
      });

  static String _isoDate(DateTime date) => [
    date.year.toString().padLeft(4, '0'),
    date.month.toString().padLeft(2, '0'),
    date.day.toString().padLeft(2, '0'),
  ].join('-');

  FutureEither<T> _run<T>(String operation, Future<T> Function() body) async {
    try {
      return Right(await body());
    } on Object catch (error) {
      if (error is Exception) {
        return Left(await error.toFailure(source: '$runtimeType.$operation'));
      }
      return Left(InvalidResponseFailure(source: '$runtimeType.$operation'));
    }
  }
}
