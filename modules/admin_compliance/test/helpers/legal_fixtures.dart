import 'package:admin_compliance/src/features/legal_documents/domain/entities/legal_document.dart';

import 'log_fixtures.dart';

LegalDocumentVersion legalVersion({
  String id = 'version-1',
  LegalDocumentType type = LegalDocumentType.termsOfService,
  String version = '1.1',
  LegalDocumentStatus status = LegalDocumentStatus.draft,
  Set<LegalLanguage> languages = const {LegalLanguage.kk, LegalLanguage.ru},
  bool reconsent = false,
  DateTime? effectiveAt,
}) => LegalDocumentVersion(
  versionId: id,
  type: type,
  version: version,
  status: status,
  requiresReconsent: reconsent,
  languages: languages,
  createdAt: fixtureNow.subtract(const Duration(days: 2)),
  effectiveAt: effectiveAt,
);

LegalDocumentText legalText(LegalLanguage language) => LegalDocumentText(
  documentId: 'doc-${language.value}',
  language: language,
  title: 'Title ${language.value}',
  summary: 'Summary ${language.value}',
  body: 'Body ${language.value}',
  updatedAt: fixtureNow,
);

LegalDocument legalDocument({
  LegalDocumentVersion? version,
  Set<LegalLanguage> texts = const {LegalLanguage.kk, LegalLanguage.ru},
  bool canWrite = true,
  bool canPublishNow = false,
}) => LegalDocument(
  version: version ?? legalVersion(languages: texts),
  texts: [for (final language in texts) legalText(language)],
  canWrite: canWrite,
  canPublishNow: canPublishNow,
);

LegalVersionPage legalPage(
  List<LegalDocumentVersion> items, {
  bool canWrite = true,
  int totalPages = 1,
}) => LegalVersionPage(
  items: items,
  page: 1,
  totalPages: totalPages,
  totalItems: items.length,
  canWrite: canWrite,
);
