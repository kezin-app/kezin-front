/// When the Organizer may release unconfirmed participants (BRQ-05 S4 step
/// 3, R8, AC11): from start − 2 h until the start. Before that the action is
/// not offered.
abstract final class ReleaseWindow {
  static const lead = Duration(hours: 2);

  static bool isOpen(DateTime? start, DateTime now) {
    if (start == null) return false;
    return !now.isBefore(start.subtract(lead)) && now.isBefore(start);
  }
}
