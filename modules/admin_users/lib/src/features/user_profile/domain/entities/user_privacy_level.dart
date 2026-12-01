/// How much of a profile the server let the caller see (BRQ-13 R7, AC8,
/// Q-ADMIN-USERS-3).
enum UserPrivacyLevel {
  /// Admin, super admin: the full phone and the consents.
  full,

  /// A moderator with a linked case: the masked phone and the consents.
  caseLinked,

  /// A moderator without a case link, support: the masked phone, no
  /// consents.
  basic;

  bool get showsConsents => this != basic;
  bool get showsFullPhone => this == full;
}
