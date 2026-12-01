import 'package:admin_compliance/src/common/domain/analytics/compliance_events.dart';
import 'package:admin_compliance/src/common/domain/entities/compliance_guard.dart';
import 'package:admin_compliance/src/features/legal_documents/domain/entities/legal_document.dart';
import 'package:admin_compliance/src/features/legal_documents/domain/repositories/legal_document_repository.dart';
import 'package:core/core.dart';
import 'package:dartz/dartz.dart';
import 'package:equatable/equatable.dart';
import 'package:injectable/injectable.dart';
import 'package:shared/admin_navigation.dart';

class ListLegalVersionsParams extends Equatable {
  const ListLegalVersionsParams({
    this.filter = LegalVersionFilter.none,
    this.page = 1,
  });

  final LegalVersionFilter filter;
  final int page;

  @override
  List<Object?> get props => [filter, page];
}

/// Lists every version of every legal document, drafts included (BRQ-14 4.6,
/// 4.7). Every staff role reads it (support read-only); nobody signed in is
/// unauthorized.
@lazySingleton
class ListLegalVersionsUseCase
    extends UseCase<LegalVersionPage, ListLegalVersionsParams> {
  ListLegalVersionsUseCase(this._repository, this._session);

  final LegalDocumentRepository _repository;
  final AdminStaffSessionContract _session;

  @override
  FutureEither<LegalVersionPage> call(ListLegalVersionsParams params) async {
    final denied = ComplianceGuard.check(
      _session,
      '$runtimeType.call',
      roles: AdminStaffRole.values.toSet(),
    );
    if (denied != null) return Left(denied);
    final result = await _repository.list(
      filter: params.filter,
      page: params.page < 1 ? 1 : params.page,
    );
    final canWrite = ComplianceGuard.canWrite(
      _session.currentStaff?.role ?? AdminStaffRole.support,
    );
    return trackComplianceResult(
      'list_legal_versions',
      result.map((page) => page.withCanWrite(value: canWrite)),
      properties: {'filtered': params.filter.isActive},
    );
  }
}
