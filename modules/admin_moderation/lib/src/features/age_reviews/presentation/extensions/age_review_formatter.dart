import 'package:admin_moderation/gen/l10n/admin_moderation_localizations.dart';
import 'package:admin_moderation/src/features/age_reviews/domain/entities/age_review.dart';
import 'package:intl/intl.dart';

/// Writes what the server sends about an age review in the interface
/// language. Display only: the dates and the flag period are the server's.
class AgeReviewFormatter {
  const AgeReviewFormatter(this.l10n);

  final AdminModerationLocalizations l10n;

  /// A calendar date (`YYYY-MM-DD`) such as a date of birth, or "Erased"
  /// once the server has erased it.
  String birthDate(String? value) {
    if (value == null) return l10n.ageReviewsDateErased;
    final parsed = DateTime.tryParse(value);
    return parsed == null
        ? value
        : DateFormat.yMMMd(l10n.localeName).format(parsed);
  }

  String date(DateTime value) =>
      DateFormat.yMMMd(l10n.localeName).format(value.toLocal());

  String dateTime(DateTime value) =>
      DateFormat.yMMMd(l10n.localeName).add_Hm().format(value.toLocal());

  /// "Name, date: note" for a decided review; empty while it is open.
  String decision(AgeReview review) {
    final decidedAt = review.decidedAt;
    final name = review.decidedByName;
    final note = review.decisionNote;
    if (decidedAt == null || name == null || note == null) return '';
    return l10n.ageReviewDecidedBy(name, dateTime(decidedAt), note);
  }
}
