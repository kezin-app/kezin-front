import 'package:admin_api/admin_api.dart' as api;
import 'package:admin_compliance/src/features/legal_documents/domain/entities/legal_document.dart';

LegalDocumentType _typeOf(api.LegalDocumentType type) =>
    LegalDocumentType.values.firstWhere((item) => item.value == type.value);

LegalDocumentStatus _statusOf(api.AdminLegalDocumentStatus status) =>
    LegalDocumentStatus.values.firstWhere((item) => item.value == status.value);

LegalLanguage _languageOf(api.Language language) =>
    LegalLanguage.values.firstWhere((item) => item.value == language.value);

extension LegalDocumentTypeApiX on LegalDocumentType {
  api.LegalDocumentType toApi() => api.LegalDocumentType.fromJson(value);
}

extension LegalDocumentStatusApiX on LegalDocumentStatus {
  api.AdminLegalDocumentStatus toApi() =>
      api.AdminLegalDocumentStatus.fromJson(value);
}

extension LegalLanguageApiX on LegalLanguage {
  api.Language toApi() => api.Language.fromJson(value);
}

extension LegalVersionSummaryMapper on api.AdminLegalDocumentVersionSummary {
  LegalDocumentVersion toEntity() => LegalDocumentVersion(
    versionId: versionId,
    type: _typeOf(documentType),
    version: version,
    status: _statusOf(status),
    requiresReconsent: requiresReconsent,
    languages: {for (final language in languages) _languageOf(language)},
    createdAt: createdAt,
    announcedAt: announcedAt,
    effectiveAt: effectiveAt,
    supersededAt: supersededAt,
  );
}

extension LegalVersionResponseMapper on api.AdminLegalDocumentVersionResponse {
  LegalDocument toEntity() => LegalDocument(
    version: version.toEntity(),
    texts: [
      for (final text in texts)
        LegalDocumentText(
          documentId: text.documentId,
          language: _languageOf(text.language),
          title: text.title,
          summary: text.summary,
          body: text.body,
          updatedAt: text.updatedAt,
        ),
    ],
  );
}

extension LegalVersionPageMapper on api.AdminLegalDocumentVersionPageResponse {
  LegalVersionPage toEntity() => LegalVersionPage(
    items: [for (final item in items) item.toEntity()],
    page: pagination.page,
    totalPages: pagination.totalPages < 1 ? 1 : pagination.totalPages,
    totalItems: pagination.totalItems,
  );
}
