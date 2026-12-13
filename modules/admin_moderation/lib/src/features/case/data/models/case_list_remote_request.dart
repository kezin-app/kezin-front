/// The query of `admin_reports_list_cases` for the lists this module shows.
class CaseListRemoteRequest {
  const CaseListRemoteRequest({
    required this.pageNumber,
    required this.limit,
    this.caseGroupId,
    this.reporterUserId,
    this.targetOwnerUserId,
    this.caseNumber,
  });

  final int pageNumber;
  final int limit;
  final String? caseGroupId;
  final String? reporterUserId;
  final String? targetOwnerUserId;
  final String? caseNumber;
}
