import 'package:client_safety/src/features/reports/data/api/kezin_reports_api.dart';
import 'package:core/core.dart';
import 'package:injectable/injectable.dart';

/// The report operations. The categories use the generated `/v1` client;
/// the report goes through [ApiClient]: it answers 201 (a new case) or 200
/// (an existing case) with the same body, and the generated client accepts
/// one status.
abstract interface class ReportsRemoteDataSource {
  Future<ReportCategoryPageResponse> categories(ReportTargetType type);

  Future<ReportCaseResponse> getCase(String caseId);

  Future<ReportDecisionResponse> getDecision(String decisionId);

  Future<ReportAutomatedDecisionResponse> getAutomatedDecision(
    String decisionId,
  );

  /// Answers 201 (a new appeal) through [ApiClient].
  Future<ReportCaseCreatedResponse> createAppeal({
    required ReportAppealCreateRequest body,
    required String idempotencyKey,
  });

  Future<ReportCaseCreatedResponse> create({
    required ReportCreateRequest body,
    required String idempotencyKey,
  });
}

@Singleton(as: ReportsRemoteDataSource)
class ReportsRemoteDataSourceImpl implements ReportsRemoteDataSource {
  ReportsRemoteDataSourceImpl(
    @Named('protectedApiClient') this._apiClient,
    this._api,
  );

  static const reportsPath = '/v1/reports';
  static const appealsPath = '/v1/appeals';

  /// The list holds every category of a target (R1-R17).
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
  Future<ReportCaseResponse> getCase(String caseId) =>
      _api.reports.reportsGetCase(caseId: caseId);

  @override
  Future<ReportDecisionResponse> getDecision(String decisionId) =>
      _api.reports.reportsGetDecision(moderationActionId: decisionId);

  @override
  Future<ReportAutomatedDecisionResponse> getAutomatedDecision(
    String decisionId,
  ) => _api.reports.reportsGetAutomatedDecision(
    automatedDecisionId: decisionId,
  );

  @override
  Future<ReportCaseCreatedResponse> createAppeal({
    required ReportAppealCreateRequest body,
    required String idempotencyKey,
  }) async {
    final response = await _apiClient.post<Map<String, dynamic>>(
      appealsPath,
      data: body.toJson(),
      options: ApiOptions(headers: {'Idempotency-Key': idempotencyKey}),
    );
    return ReportCaseCreatedResponse.fromJson(
      response.data ?? (throw const FormatException('Missing appeal response')),
    );
  }

  @override
  Future<ReportCaseCreatedResponse> create({
    required ReportCreateRequest body,
    required String idempotencyKey,
  }) async {
    final response = await _apiClient.post<Map<String, dynamic>>(
      reportsPath,
      data: body.toJson(),
      options: ApiOptions(headers: {'Idempotency-Key': idempotencyKey}),
    );
    return ReportCaseCreatedResponse.fromJson(
      response.data ?? (throw const FormatException('Missing report response')),
    );
  }
}
