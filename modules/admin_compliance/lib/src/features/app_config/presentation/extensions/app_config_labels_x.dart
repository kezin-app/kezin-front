import 'package:admin_compliance/gen/l10n/admin_compliance_localizations.dart';
import 'package:admin_compliance/src/features/app_config/domain/entities/app_config.dart';

extension AppPlatformLabelX on AppPlatform {
  String label(AdminComplianceLocalizations l10n) => switch (this) {
    AppPlatform.ios => l10n.appPlatformIos,
    AppPlatform.android => l10n.appPlatformAndroid,
    AppPlatform.web => l10n.appPlatformWeb,
  };
}
