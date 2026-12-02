/// A row of the author's «Действия» menu (BRQ-04 S8, contract
/// `EventAuthorAction`); the server decides which rows an event has.
enum EventAuthorAction {
  edit('edit'),
  duplicate('duplicate'),
  inviteLink('invite_link'),
  cancel('cancel');

  const EventAuthorAction(this.wire);

  final String wire;

  static EventAuthorAction? fromWire(String? value) {
    for (final action in values) {
      if (action.wire == value) return action;
    }
    return null;
  }
}
