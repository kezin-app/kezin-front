import 'package:admin_compliance/src/common/domain/analytics/compliance_events.dart';
import 'package:admin_compliance/src/common/domain/entities/compliance_guard.dart';
import 'package:admin_compliance/src/features/legal_documents/domain/entities/legal_document.dart';
import 'package:admin_compliance/src/features/legal_documents/domain/repositories/legal_document_repository.dart';
import 'package:core/core.dart';
import 'package:dartz/dartz.dart';
import 'package:injectable/injectable.dart';
import 'package:shared/admin_navigation.dart';

/// Makes the first version of a document type effective at once (BRQ-14 4.6;
/// D-25). Super admin and admin only. The server checks that it is the first
/// version and that the texts exist (`LEGAL_DOCUMENT_NOT_FIRST_VERSION`,
/// `LEGAL_DOCUMENT_TEXTS_MISSING`, `LEGAL_DOCUMENT_NOT_DRAFT`).
@lazySingleton
class PublishLegalVersionUseCase extends UseCase<LegalDocument, String> {
  PublishLegalVersionUseCase(this._repository, this._session);

  final LegalDocumentRepository _repository;
  final AdminStaffSessionContract _session;

  @override
  FutureEither<LegalDocument> call(String params) async {
    final denied = ComplianceGuard.check(_session, '$runtimeType.call');
    if (denied != null) return Left(denied);
    return trackComplianceResult(
      'publish_legal_version',
      await _repository.publish(params),
    );
  }
}
