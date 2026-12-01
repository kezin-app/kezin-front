import 'package:admin_analytics/gen/l10n/admin_analytics_localizations.dart';
import 'package:admin_api/admin_api.dart' show AdminApiFailure;
import 'package:core/core.dart';

/// What the server's stable error codes of the analytics operations say to
/// staff (never the message text of the server).
extension AnalyticsFailureTextX on Failure {
  String? get analyticsErrorCode {
    final failure = this;
    return failure is AdminApiFailure ? failure.errorCode : null;
  }

  bool get isRangeInvalid => analyticsErrorCode == 'ANALYTICS_RANGE_INVALID';

  bool get isOffline => this is NoConnectionFailure;

  String title(AdminAnalyticsLocalizations l10n) =>
      isOffline ? l10n.analyticsOfflineTitle : l10n.analyticsErrorTitle;

  String message(AdminAnalyticsLocalizations l10n) {
    if (isOffline) return l10n.analyticsOfflineDescription;
    if (isRangeInvalid) return l10n.analyticsErrorRange;
    return l10n.analyticsErrorDescription;
  }
}
