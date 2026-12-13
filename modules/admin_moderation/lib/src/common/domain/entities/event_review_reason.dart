/// Why an event is in review (`AdminEventReview.reasons`,
/// `AdminReportQueueItem.review_reasons`; BRQ-04 S4, S5.3, S5.4; BRQ-13 R3).
enum EventReviewReason {
  pilot,
  twoPerson,
  genderRestricted,
  stopWordAmbiguous,
  stopWordAutoHidden,
  postReviewFlagged,
  stopWordMatch,
}
