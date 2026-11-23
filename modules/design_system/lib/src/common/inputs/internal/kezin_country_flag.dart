import 'package:design_system/src/common/inputs/phone/kezin_country.dart';
import 'package:design_system/src/foundation/tokens/kezin_size.dart';
import 'package:material_ui/material_ui.dart';

/// The flag of [country] at icon size; decorative, the country is named
/// next to it.
class KezinCountryFlag extends StatelessWidget {
  const KezinCountryFlag({required this.country, this.opacity = 1, super.key});

  final KezinCountry country;
  final double opacity;

  @override
  Widget build(BuildContext context) => ExcludeSemantics(
    child: country.flag.image(
      width: KezinSize.icon,
      height: KezinSize.icon,
      opacity: AlwaysStoppedAnimation(opacity),
      errorBuilder: (context, error, stackTrace) =>
          const SizedBox.square(dimension: KezinSize.icon),
    ),
  );
}
