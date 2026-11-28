/// The kind of a case (`AdminReportCaseKind`). An objection to an automated
/// decision is an `appeal` here: the contract has no separate kind.
enum ReportCaseKind { report, appeal, guestComplaint, eventReview, staffReport }
