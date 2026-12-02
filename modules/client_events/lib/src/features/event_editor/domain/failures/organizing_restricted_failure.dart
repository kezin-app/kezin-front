import 'package:core/core.dart';

/// `ORGANIZING_RESTRICTED` (403): the account may not publish; the reason
/// and the appeal are shown and the Draft is kept (BRQ-04 A24, R1).
final class OrganizingRestrictedFailure extends Failure {
  const OrganizingRestrictedFailure({
    required super.source,
    super.details,
    this.reason,
    this.appealCaseId,
  });

  final String? reason;
  final String? appealCaseId;
}
