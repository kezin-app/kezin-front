import 'package:admin_compliance/src/features/legal_documents/domain/entities/legal_document.dart';
import 'package:core/core.dart';

abstract interface class LegalDocumentRepository {
  /// `admin_legal_documents_list_versions`.
  FutureEither<LegalVersionPage> list({
    required LegalVersionFilter filter,
    required int page,
    int limit = LegalDocumentRules.pageSize,
  });

  /// `admin_legal_documents_get_version`.
  FutureEither<LegalDocument> get(String versionId);

  /// `admin_legal_documents_create_version`.
  FutureEither<LegalDocument> create(LegalVersionDraft draft);

  /// `admin_legal_documents_update_text`.
  FutureEither<LegalDocument> updateText(LegalTextEdit edit);

  /// `admin_legal_documents_announce_version`.
  FutureEither<LegalDocument> announce(LegalAnnouncement announcement);

  /// `admin_legal_documents_publish_version`.
  FutureEither<LegalDocument> publish(String versionId);
}
