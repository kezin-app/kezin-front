import 'package:admin_compliance/src/common/domain/analytics/compliance_events.dart';
import 'package:admin_compliance/src/common/domain/entities/compliance_guard.dart';
import 'package:admin_compliance/src/features/legal_documents/domain/entities/legal_document.dart';
import 'package:admin_compliance/src/features/legal_documents/domain/repositories/legal_document_repository.dart';
import 'package:core/core.dart';
import 'package:dartz/dartz.dart';
import 'package:injectable/injectable.dart';
import 'package:shared/admin_navigation.dart';

/// Reads one version with its texts in every language and works out whether
/// "Publish now" is offered: the version is a draft, the role may publish
/// and no version of its type is effective yet, so it would be the first
/// (BRQ-14 4.6; D-25). The server stays the authority
/// (`LEGAL_DOCUMENT_NOT_FIRST_VERSION`). When the versions of the type
/// cannot be read, "Publish now" is simply not offered.
@lazySingleton
class GetLegalVersionUseCase extends UseCase<LegalDocument, String> {
  GetLegalVersionUseCase(this._repository, this._session);

  static const _typeVersionsLimit = 100;

  final LegalDocumentRepository _repository;
  final AdminStaffSessionContract _session;

  @override
  FutureEither<LegalDocument> call(String params) async {
    final denied = ComplianceGuard.check(
      _session,
      '$runtimeType.call',
      roles: AdminStaffRole.values.toSet(),
    );
    if (denied != null) return Left(denied);
    final result = await _repository.get(params);
    final detail = result.toOption().toNullable();
    if (detail == null) {
      return trackComplianceResult('get_legal_version', result);
    }
    final canWrite = ComplianceGuard.canWrite(
      _session.currentStaff?.role ?? AdminStaffRole.support,
    );
    final canPublish =
        canWrite &&
        detail.version.status == LegalDocumentStatus.draft &&
        await _isFirstOfItsType(detail.version);
    return trackComplianceResult(
      'get_legal_version',
      Right(detail.withAccess(canWrite: canWrite, canPublishNow: canPublish)),
    );
  }

  Future<bool> _isFirstOfItsType(LegalDocumentVersion version) async {
    final siblings = await _repository.list(
      filter: LegalVersionFilter(type: version.type),
      page: 1,
      limit: _typeVersionsLimit,
    );
    return siblings.fold(
      (_) => false,
      (page) => page.items.every(
        (other) => other.status != LegalDocumentStatus.effective,
      ),
    );
  }
}
