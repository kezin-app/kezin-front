/// Why staff open a profile; the server stores it in the access log
/// (BRQ-13 R7, `AdminUserAccessReason`).
enum UserAccessReason {
  caseReview,
  dataSubjectRequest,
  authorityRequest,
  userSupport,
  legalHoldReview,
}
