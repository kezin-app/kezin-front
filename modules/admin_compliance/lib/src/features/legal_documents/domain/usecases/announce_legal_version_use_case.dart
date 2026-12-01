import 'package:admin_compliance/src/common/domain/analytics/compliance_events.dart';
import 'package:admin_compliance/src/common/domain/entities/compliance_guard.dart';
import 'package:admin_compliance/src/features/legal_documents/domain/entities/legal_document.dart';
import 'package:admin_compliance/src/features/legal_documents/domain/repositories/legal_document_repository.dart';
import 'package:core/core.dart';
import 'package:dartz/dartz.dart';
import 'package:injectable/injectable.dart';
import 'package:shared/admin_navigation.dart';

/// Announces a draft with its effective date, at least 10 calendar days
/// ahead (BRQ-14 A3, 4.6; BRQ-01 A22). Super admin and admin only. The
/// server checks the texts and the notice
/// (`LEGAL_DOCUMENT_TEXTS_MISSING`, `LEGAL_DOCUMENT_NOTICE_TOO_SHORT`,
/// `LEGAL_DOCUMENT_ALREADY_ANNOUNCED`, `LEGAL_DOCUMENT_NOT_DRAFT`); the form
/// only offers dates it will accept.
@lazySingleton
class AnnounceLegalVersionUseCase
    extends UseCase<LegalDocument, LegalAnnouncement> {
  AnnounceLegalVersionUseCase(this._repository, this._session);

  final LegalDocumentRepository _repository;
  final AdminStaffSessionContract _session;

  @override
  FutureEither<LegalDocument> call(LegalAnnouncement params) async {
    final denied = ComplianceGuard.check(_session, '$runtimeType.call');
    if (denied != null) return Left(denied);
    return trackComplianceResult(
      'announce_legal_version',
      await _repository.announce(params),
      properties: {'requires_reconsent': params.requiresReconsent},
    );
  }
}
