import 'package:admin_compliance/src/common/domain/analytics/compliance_events.dart';
import 'package:admin_compliance/src/common/domain/entities/compliance_guard.dart';
import 'package:admin_compliance/src/common/domain/entities/log_filter_rules.dart';
import 'package:admin_compliance/src/features/legal_documents/domain/entities/legal_document.dart';
import 'package:admin_compliance/src/features/legal_documents/domain/repositories/legal_document_repository.dart';
import 'package:core/core.dart';
import 'package:dartz/dartz.dart';
import 'package:injectable/injectable.dart';
import 'package:shared/admin_navigation.dart';

/// Creates a draft version of a document (BRQ-14 4.6, 4.7; BRQ-13 R6).
/// Super admin and admin only; with another role it makes no request and
/// fails as forbidden. A version that is not `major.minor` is refused before
/// any request as `VALIDATION_ERROR`; whether it is greater than every
/// existing version is the server's to say
/// (`LEGAL_DOCUMENT_VERSION_EXISTS`, `LEGAL_DOCUMENT_VERSION_NOT_INCREASING`).
@lazySingleton
class CreateLegalVersionUseCase
    extends UseCase<LegalDocument, LegalVersionDraft> {
  CreateLegalVersionUseCase(this._repository, this._session);

  final LegalDocumentRepository _repository;
  final AdminStaffSessionContract _session;

  @override
  FutureEither<LegalDocument> call(LegalVersionDraft params) async {
    final source = '$runtimeType.call';
    final denied = ComplianceGuard.check(_session, source);
    if (denied != null) return Left(denied);
    final version = params.version.trim();
    if (version.length > LegalDocumentRules.versionMaxLength ||
        !LegalDocumentRules.versionPattern.hasMatch(version)) {
      return Left(LogFilterRules.invalid(source));
    }
    return trackComplianceResult(
      'create_legal_version',
      await _repository.create(
        LegalVersionDraft(
          type: params.type,
          version: version,
          requiresReconsent: params.requiresReconsent,
        ),
      ),
      properties: {'type': params.type.value},
    );
  }
}
