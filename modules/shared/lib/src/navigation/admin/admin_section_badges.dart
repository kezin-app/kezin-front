import 'package:flutter/foundation.dart';
import 'package:shared/src/navigation/admin/admin_section.dart';

/// The counts shown as a badge on a sidebar item (for example the unread
/// staff alerts of the moderation section, Story 202.11).
///
/// A section without a count shows no badge: the owning module sets a count
/// with [setCount] when it has one and clears it with `null`. The shell
/// listens and redraws. A count of zero shows no badge either.
class AdminSectionBadges extends ChangeNotifier {
  final Map<AdminSection, int> _counts = {};

  /// The badge count of [section], or null while none is provided.
  int? countOf(AdminSection section) {
    final count = _counts[section];
    return count == null || count <= 0 ? null : count;
  }

  /// Sets or, with null, clears the badge count of [section].
  void setCount(AdminSection section, int? count) {
    if (count == null) {
      if (_counts.remove(section) == null) return;
    } else {
      if (_counts[section] == count) return;
      _counts[section] = count;
    }
    notifyListeners();
  }
}
