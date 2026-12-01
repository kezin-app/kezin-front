import 'package:admin_analytics/admin_analytics.dart';
import 'package:admin_app/gen/l10n/admin_app_localizations.dart';
import 'package:admin_auth/admin_auth.dart';
import 'package:admin_compliance/admin_compliance.dart';
import 'package:admin_events/admin_events.dart';
import 'package:admin_moderation/admin_moderation.dart';
import 'package:admin_places/admin_places.dart';
import 'package:admin_users/admin_users.dart';
import 'package:design_system/gen/l10n/design_system_localizations.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared/shared.dart';

final class AppLocalizationConfig {
  static const Locale english = Locale('en');
  static const Locale russian = Locale('ru');
  static const Locale kazakh = Locale('kk');

  /// Used when the system language is not supported.
  static const defaultLocale = english;
  static const supportedLocales = [english, russian, kazakh];

  static const List<LocalizationsDelegate<dynamic>> appLocalizationsDelegates =
      [
        ...GlobalMaterialLocalizations.delegates,
        AdminAnalyticsLocalizations.delegate,
        AdminAuthLocalizations.delegate,
        AdminEventsLocalizations.delegate,
        AdminModerationLocalizations.delegate,
        AdminComplianceLocalizations.delegate,
        AdminPlacesLocalizations.delegate,
        AdminUsersLocalizations.delegate,
        DesignSystemLocalizations.delegate,
        SharedLocalizations.delegate,
        AdminAppLocalizations.delegate,
      ];
}
