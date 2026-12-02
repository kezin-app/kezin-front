/// What sharing an event ended with.
sealed class ShareOutcome {
  const ShareOutcome();
}

/// The OS share sheet was opened.
final class ShareOpened extends ShareOutcome {
  const ShareOpened();
}

/// A Private Event has no active link (BRQ-07 A1): the Organizer is offered
/// to create one, a member is told to ask the Organizer.
final class ShareNeedsLink extends ShareOutcome {
  const ShareNeedsLink({required this.canManageLink});

  final bool canManageLink;
}
