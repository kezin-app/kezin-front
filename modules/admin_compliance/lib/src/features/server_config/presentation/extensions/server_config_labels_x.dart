import 'package:admin_compliance/gen/l10n/admin_compliance_localizations.dart';
import 'package:admin_compliance/src/common/presentation/extensions/app_config_failure_x.dart';
import 'package:core/core.dart';

/// What the server's stable error codes of the parameter and calendar
/// operations say to staff; the codes and texts are those of the app
/// configuration (`APP_CONFIG_*`).
extension ServerConfigFailureTextX on Failure {
  String serverConfigMessage(AdminComplianceLocalizations l10n) =>
      appConfigMessage(l10n);
}
