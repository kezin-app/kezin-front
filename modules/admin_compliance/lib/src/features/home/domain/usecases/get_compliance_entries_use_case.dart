import 'package:admin_compliance/src/common/domain/analytics/compliance_events.dart';
import 'package:admin_compliance/src/features/home/domain/entities/compliance_entry.dart';
import 'package:core/core.dart';
import 'package:dartz/dartz.dart';
import 'package:injectable/injectable.dart';
import 'package:shared/admin_navigation.dart';

/// The screens of the compliance section the signed-in role sees, in the
/// order of the section (BRQ-13 4.2): the logs for the roles that read them,
/// the legal documents and the configuration for everyone (read-only for
/// support). Nobody signed in is unauthorized.
@lazySingleton
class GetComplianceEntriesUseCase
    extends UseCase<List<ComplianceEntry>, NoParams> {
  GetComplianceEntriesUseCase(this._session);

  final AdminStaffSessionContract _session;

  @override
  FutureEither<List<ComplianceEntry>> call(NoParams params) async {
    final staff = _session.currentStaff;
    if (staff == null) {
      return Left(UnauthorizedFailure(source: '$runtimeType.call'));
    }
    return trackComplianceResult(
      'get_entries',
      Right([
        for (final entry in ComplianceEntry.values)
          if (entry.roles.contains(staff.role)) entry,
      ]),
    );
  }
}
