import 'package:admin_analytics/gen/assets.gen.dart';
import 'package:admin_analytics/gen/l10n/admin_analytics_localizations.dart';
import 'package:flutter/widgets.dart';

extension AdminAnalyticsContextX on BuildContext {
  AdminAnalyticsLocalizations get l10n => AdminAnalyticsLocalizations.of(this);

  $AssetsAdminAnalyticsGen get assets => Assets.adminAnalytics;
}
