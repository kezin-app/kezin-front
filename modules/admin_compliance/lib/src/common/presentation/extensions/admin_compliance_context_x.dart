import 'package:admin_compliance/gen/assets.gen.dart';
import 'package:admin_compliance/gen/l10n/admin_compliance_localizations.dart';
import 'package:flutter/widgets.dart';

extension AdminComplianceContextX on BuildContext {
  AdminComplianceLocalizations get l10n =>
      AdminComplianceLocalizations.of(this);

  $AssetsAdminComplianceGen get assets => Assets.adminCompliance;
}
