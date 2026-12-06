import 'package:admin_api/admin_api.dart';
import 'package:injectable/injectable.dart';

/// The `admin_legal_documents_*` operations: answers with the generated
/// client's types or throws what it throws (a `DioException`).
abstract class LegalDocumentRemoteDataSource {
  Future<AdminLegalDocumentVersionPageResponse> list({
    required int pageNumber,
    required int limit,
    LegalDocumentType? documentType,
    AdminLegalDocumentStatus? status,
  });

  Future<AdminLegalDocumentVersionResponse> get(String versionId);

  Future<AdminLegalDocumentVersionResponse> create(
    AdminLegalDocumentVersionCreateRequest body,
  );

  Future<AdminLegalDocumentVersionResponse> updateText(
    String versionId,
    Language language,
    AdminLegalDocumentTextUpdateRequest body,
  );

  Future<AdminLegalDocumentVersionResponse> announce(
    String versionId,
    AdminLegalDocumentAnnounceRequest body,
  );

  Future<AdminLegalDocumentVersionResponse> publish(String versionId);
}

/// The data source on the generated `/v1/admin` client. Registered for
/// `AdminBackend.realEnvironment`; the seeded fake serves the same interface
/// for `AdminBackend.fakeEnvironment` (`USE_FAKE_BACKEND=true`).
@LazySingleton(
  as: LegalDocumentRemoteDataSource,
  env: [AdminBackend.realEnvironment],
)
class LegalDocumentRemoteDataSourceImpl
    implements LegalDocumentRemoteDataSource {
  LegalDocumentRemoteDataSourceImpl(this._api);

  final AdminApi _api;

  @override
  Future<AdminLegalDocumentVersionPageResponse> list({
    required int pageNumber,
    required int limit,
    LegalDocumentType? documentType,
    AdminLegalDocumentStatus? status,
  }) => _api.adminLegalDocuments.adminLegalDocumentsListVersions(
    pageNumber: pageNumber,
    limit: limit,
    documentType: documentType,
    status: status,
  );

  @override
  Future<AdminLegalDocumentVersionResponse> get(String versionId) => _api
      .adminLegalDocuments
      .adminLegalDocumentsGetVersion(versionId: versionId);

  @override
  Future<AdminLegalDocumentVersionResponse> create(
    AdminLegalDocumentVersionCreateRequest body,
  ) => _api.adminLegalDocuments.adminLegalDocumentsCreateVersion(body: body);

  @override
  Future<AdminLegalDocumentVersionResponse> updateText(
    String versionId,
    Language language,
    AdminLegalDocumentTextUpdateRequest body,
  ) => _api.adminLegalDocuments.adminLegalDocumentsUpdateText(
    versionId: versionId,
    language: language,
    body: body,
  );

  @override
  Future<AdminLegalDocumentVersionResponse> announce(
    String versionId,
    AdminLegalDocumentAnnounceRequest body,
  ) => _api.adminLegalDocuments.adminLegalDocumentsAnnounceVersion(
    versionId: versionId,
    body: body,
  );

  @override
  Future<AdminLegalDocumentVersionResponse> publish(String versionId) => _api
      .adminLegalDocuments
      .adminLegalDocumentsPublishVersion(versionId: versionId);
}
