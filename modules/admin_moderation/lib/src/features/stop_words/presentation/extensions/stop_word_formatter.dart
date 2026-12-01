import 'package:admin_moderation/gen/l10n/admin_moderation_localizations.dart';
import 'package:admin_moderation/src/features/stop_words/domain/entities/stop_word.dart';
import 'package:intl/intl.dart';

/// Writes what the server sends about a stop word in the interface
/// language. Display only.
class StopWordFormatter {
  const StopWordFormatter(this.l10n);

  final AdminModerationLocalizations l10n;

  String _date(DateTime value) =>
      DateFormat.yMMMd(l10n.localeName).format(value.toLocal());

  /// "Nov 27, 2026, Admin".
  String added(StopWord word) =>
      l10n.stopWordDateBy(_date(word.addedAt), word.addedByName);

  /// The last change and who made it; empty while the term is unchanged.
  String updated(StopWord word) {
    final at = word.updatedAt;
    final by = word.updatedByName;
    if (at == null || by == null) return '';
    return l10n.stopWordDateBy(_date(at), by);
  }
}
