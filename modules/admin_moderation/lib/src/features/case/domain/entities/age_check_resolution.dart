/// How a moderator ends the age check of a suspected minor
/// (`AdminReportAgeCheckRequest.outcome`, BRQ-13 A7): "Refuted" restores
/// the account, "Confirmed minor" deletes it and flags the phone number for
/// 30 days. An age check nobody decides expires at 7 days with the same
/// effect as "Confirmed minor" (the server's `expired`).
enum AgeCheckResolution { refuted, confirmedMinor }
