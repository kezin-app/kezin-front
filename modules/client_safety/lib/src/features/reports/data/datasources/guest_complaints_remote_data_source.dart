import 'package:client_safety/src/features/reports/data/api/kezin_reports_api.dart';
import 'package:core/core.dart';
import 'package:injectable/injectable.dart';

/// The guest operations. The complaint answers 201; the categories use the
/// generated client without a token.
abstract interface class GuestComplaintsRemoteDataSource {
  Future<ReportCategoryPageResponse> categories(ReportTargetType type);

  Future<ReportGuestComplaintResponse> submit(
    ReportGuestComplaintRequest body,
  );
}

@Singleton(as: GuestComplaintsRemoteDataSource)
class GuestComplaintsRemoteDataSourceImpl
    implements GuestComplaintsRemoteDataSource {
  GuestComplaintsRemoteDataSourceImpl(
    @Named('publicApiClient') this._apiClient,
    @Named('guestReportsApi') this._api,
  );

  static const complaintsPath = '/v1/reports/guest-complaints';
  static const pageSize = 100;

  final ApiClient _apiClient;
  final KezinReportsApi _api;

  @override
  Future<ReportCategoryPageResponse> categories(ReportTargetType type) =>
      _api.reports.reportsListCategories(
        targetType: type,
        pageNumber: 1,
        limit: pageSize,
      );

  @override
  Future<ReportGuestComplaintResponse> submit(
    ReportGuestComplaintRequest body,
  ) async {
    final response = await _apiClient.post<Map<String, dynamic>>(
      complaintsPath,
      data: body.toJson(),
    );
    return ReportGuestComplaintResponse.fromJson(
      response.data ??
          (throw const FormatException('Missing complaint response')),
    );
  }
}
