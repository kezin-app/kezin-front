import 'package:design_system/gen/l10n/design_system_localizations.dart';
import 'package:design_system/src/common/inputs/internal/kezin_country_flag.dart';
import 'package:design_system/src/common/inputs/phone/kezin_country.dart';
import 'package:design_system/src/foundation/extensions/build_context_kezin_x.dart';
import 'package:design_system/src/foundation/icons/kezin_icon.dart';
import 'package:design_system/src/foundation/icons/kezin_icons.dart';
import 'package:design_system/src/foundation/tokens/kezin_size.dart';
import 'package:design_system/src/foundation/tokens/kezin_spacing.dart';
import 'package:material_ui/material_ui.dart';

/// The country choice of `Shared/PhoneField`: one row per country with its
/// flag, localized name, dial code and a check on the selected one.
///
/// Holds no overlay: the caller places it in a bottom sheet (mobile) or a
/// menu (admin) and closes that in [onSelected]. Rows are 56 high, fill the
/// width and wrap long names.
class KezinCountryList extends StatelessWidget {
  const KezinCountryList({
    required this.selected,
    required this.onSelected,
    this.countries = KezinCountry.values,
    super.key,
  });

  final KezinCountry? selected;
  final ValueChanged<KezinCountry> onSelected;
  final List<KezinCountry> countries;

  @override
  Widget build(BuildContext context) => Column(
    mainAxisSize: MainAxisSize.min,
    crossAxisAlignment: CrossAxisAlignment.stretch,
    children: [
      for (final country in countries)
        _CountryRow(
          country: country,
          selected: country == selected,
          onTap: () => onSelected(country),
        ),
    ],
  );
}

class _CountryRow extends StatelessWidget {
  const _CountryRow({
    required this.country,
    required this.selected,
    required this.onTap,
  });

  final KezinCountry country;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final l10n = DesignSystemLocalizations.of(context);
    final scheme = context.kezinColors;
    final text = context.kezinText;
    final name = country.localizedName(l10n);

    return Semantics(
      container: true,
      button: true,
      selected: selected,
      inMutuallyExclusiveGroup: true,
      label: '$name ${country.dialCode}',
      excludeSemantics: true,
      onTap: onTap,
      child: InkWell(
        onTap: onTap,
        splashFactory: NoSplash.splashFactory,
        child: ConstrainedBox(
          constraints: const BoxConstraints(minHeight: KezinSize.listItem56),
          child: Padding(
            padding: const EdgeInsets.symmetric(
              horizontal: KezinSpacing.spacing16,
              vertical: KezinSpacing.spacing8,
            ),
            child: Row(
              spacing: KezinSpacing.spacing16,
              children: [
                KezinCountryFlag(country: country),
                Expanded(
                  child: Text(
                    name,
                    style: text.bodyLarge?.copyWith(color: scheme.onSurface),
                  ),
                ),
                Text(
                  country.dialCode,
                  textDirection: TextDirection.ltr,
                  style: text.bodyLarge?.copyWith(
                    color: scheme.onSurfaceVariant,
                  ),
                ),
                SizedBox.square(
                  dimension: KezinSize.icon,
                  child: selected
                      ? KezinIcon(KezinIcons.check, color: scheme.primary)
                      : null,
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
