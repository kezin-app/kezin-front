import 'package:client_plans/gen/assets.gen.dart';
import 'package:client_plans/gen/l10n/client_plans_localizations.dart';
import 'package:flutter/widgets.dart';

extension ClientPlansContextX on BuildContext {
  ClientPlansLocalizations get l10n => ClientPlansLocalizations.of(this);

  $AssetsClientPlansGen get assets => Assets.clientPlans;
}
