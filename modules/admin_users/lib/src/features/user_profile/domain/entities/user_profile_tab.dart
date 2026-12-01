/// The lists of a profile, each read from its owning module (BRQ-13 S3
/// step 2): blocks by and against the user, reports by and against, the
/// moderation history, events organized and events joined.
enum UserProfileTab {
  blocksBy,
  blocksAgainst,
  reportsBy,
  reportsAgainst,
  moderationHistory,
  eventsOrganized,
  eventsJoined,
}
