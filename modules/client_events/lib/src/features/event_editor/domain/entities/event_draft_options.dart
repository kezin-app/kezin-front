/// Who can see the event (BRQ-04 R: type, not editable after publication).
enum DraftVisibility {
  public('public'),
  private('private');

  const DraftVisibility(this.wire);

  /// The value of the contract (`EventType`).
  final String wire;

  static DraftVisibility? fromWire(Object? value) {
    for (final option in values) {
      if (option.wire == value) return option;
    }
    return null;
  }
}

/// How people join (BRQ-04 §4.7 `join_policy`).
enum DraftJoinPolicy {
  open('open'),
  approval('approval');

  const DraftJoinPolicy(this.wire);

  final String wire;

  static DraftJoinPolicy? fromWire(Object? value) {
    for (final option in values) {
      if (option.wire == value) return option;
    }
    return null;
  }
}

/// The gender of a gender-specific event (BRQ-04 R5).
enum DraftGender {
  female('female'),
  male('male');

  const DraftGender(this.wire);

  final String wire;

  static DraftGender? fromWire(Object? value) {
    for (final option in values) {
      if (option.wire == value) return option;
    }
    return null;
  }
}

/// The fixed justifications of a restriction (BRQ-04 R5).
enum DraftJustification {
  comfortAndTrust('comfort_and_trust_in_group'),
  ageAppropriate('age_appropriate_activity'),
  venueOrLegal('venue_or_legal_requirement');

  const DraftJustification(this.wire);

  final String wire;

  static DraftJustification? fromWire(Object? value) {
    for (final option in values) {
      if (option.wire == value) return option;
    }
    return null;
  }
}

/// Informational skill level (BRQ-04 R5).
enum DraftSkillLevel {
  any('any'),
  beginner('beginner'),
  intermediate('intermediate'),
  advanced('advanced');

  const DraftSkillLevel(this.wire);

  final String wire;

  static DraftSkillLevel? fromWire(Object? value) {
    for (final option in values) {
      if (option.wire == value) return option;
    }
    return null;
  }
}

/// Languages spoken at the event (Q-EVENT-LANG).
enum DraftLanguage {
  ru('ru'),
  kk('kk'),
  en('en'),
  other('other');

  const DraftLanguage(this.wire);

  final String wire;

  static DraftLanguage? fromWire(Object? value) {
    for (final option in values) {
      if (option.wire == value) return option;
    }
    return null;
  }
}
