import 'package:admin_compliance/gen/l10n/admin_compliance_localizations.dart';
import 'package:admin_compliance/src/common/presentation/extensions/compliance_labels_x.dart';
import 'package:core/core.dart';

/// What the server's stable error codes of the app configuration operations
/// say to staff (BRQ-01 S9; BRQ-14 S3 step 4).
extension AppConfigFailureTextX on Failure {
  String appConfigMessage(AdminComplianceLocalizations l10n) {
    if (details?.statusCode == 403) return l10n.complianceErrorForbidden;
    if (this is NoConnectionFailure) return l10n.complianceOfflineTitle;
    return switch (complianceErrorCode) {
      'APP_CONFIG_VERSION_ORDER_INVALID' => l10n.appConfigErrorVersionOrder,
      'APP_CONFIG_TILE_URL_INVALID' => l10n.appConfigErrorTileUrl,
      'APP_CONFIG_ATTRIBUTION_REQUIRED' => l10n.appConfigErrorAttribution,
      'APP_CONFIG_KEY_UNKNOWN' => l10n.appConfigErrorKeyUnknown,
      'APP_CONFIG_VALUE_TYPE_MISMATCH' => l10n.appConfigErrorValueType,
      'VALIDATION_ERROR' => l10n.appConfigErrorValidation,
      _ => l10n.complianceErrorDescription,
    };
  }
}
