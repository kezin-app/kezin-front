import 'package:admin_compliance/src/common/domain/analytics/compliance_events.dart';
import 'package:admin_compliance/src/common/domain/entities/compliance_guard.dart';
import 'package:admin_compliance/src/common/domain/entities/log_filter_rules.dart';
import 'package:admin_compliance/src/features/legal_documents/domain/entities/legal_document.dart';
import 'package:admin_compliance/src/features/legal_documents/domain/repositories/legal_document_repository.dart';
import 'package:core/core.dart';
import 'package:dartz/dartz.dart';
import 'package:injectable/injectable.dart';
import 'package:shared/admin_navigation.dart';

/// Saves the title, short summary and full text (Markdown) of a draft in one
/// language (BRQ-14 S2 step 2, R4). Super admin and admin only. A text with
/// an empty field or beyond the contract's limits is refused before any
/// request as `VALIDATION_ERROR`; whether the version is still a draft is
/// the server's to say (`LEGAL_DOCUMENT_NOT_DRAFT`).
@lazySingleton
class UpdateLegalTextUseCase extends UseCase<LegalDocument, LegalTextEdit> {
  UpdateLegalTextUseCase(this._repository, this._session);

  final LegalDocumentRepository _repository;
  final AdminStaffSessionContract _session;

  @override
  FutureEither<LegalDocument> call(LegalTextEdit params) async {
    final source = '$runtimeType.call';
    final denied = ComplianceGuard.check(_session, source);
    if (denied != null) return Left(denied);
    final title = params.title.trim();
    final summary = params.summary.trim();
    final body = params.body.trim();
    if (title.isEmpty ||
        title.length > LegalDocumentRules.titleMaxLength ||
        summary.isEmpty ||
        summary.length > LegalDocumentRules.summaryMaxLength ||
        body.isEmpty ||
        body.length > LegalDocumentRules.bodyMaxLength) {
      return Left(LogFilterRules.invalid(source));
    }
    return trackComplianceResult(
      'update_legal_text',
      await _repository.updateText(
        LegalTextEdit(
          versionId: params.versionId,
          language: params.language,
          title: title,
          summary: summary,
          body: body,
        ),
      ),
      properties: {'language': params.language.value},
    );
  }
}
