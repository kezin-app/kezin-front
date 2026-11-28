import 'package:client_auth/src/common/presentation/extensions/client_auth_context_x.dart';
import 'package:design_system/design_system.dart';
import 'package:design_system/ui_mobile.dart';
import 'package:material_ui/material_ui.dart';

/// Opens the country list of the phone field over the whole app; null
/// when it was closed without a choice.
Future<KezinCountry?> pickAuthCountry(
  BuildContext context, {
  required KezinCountry selected,
}) => KezinBottomSheet.show<KezinCountry>(
  context,
  useRootNavigator: true,
  builder: (sheetContext) => KezinBottomSheet<KezinCountry>(
    title: context.l10n.authCountryTitle,
    child: KezinCountryList(
      selected: selected,
      onSelected: (country) => Navigator.of(sheetContext).pop(country),
    ),
  ),
);
