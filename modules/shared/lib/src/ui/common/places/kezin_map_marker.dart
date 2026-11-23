import 'package:design_system/design_system.dart';
import 'package:material_ui/material_ui.dart';

/// The two places of an event on the map (BRQ-14 S3.1).
enum KezinMapMarkerKind {
  /// The Meeting Point («Сбор»): `Primary` with the `Person` glyph.
  meet,

  /// The Event Location («Активность»): `Brand` with the `MapPin` glyph.
  visit,
}

/// A map marker of `Product/Shared/MapPreview`: a circle with a 2 dp
/// `Surface` ring inside its box and a glyph. The Meeting Point and the
/// Event Location differ in colour and glyph, never by colour alone
/// (BRQ-14 AC7; decision M4).
///
/// Feature screens place it on their OpenStreetMap layer; the preview also
/// shows it, [small], beside each place label. [semanticLabel] names the
/// place (for example «Сбор: парковка у Медеу»); without it the marker is
/// decorative.
class KezinMapMarker extends StatelessWidget {
  const KezinMapMarker({
    required this.kind,
    this.small = false,
    this.semanticLabel,
    super.key,
  });

  final KezinMapMarkerKind kind;

  /// 24 instead of 32 (the legend beside a label).
  final bool small;

  final String? semanticLabel;

  @override
  Widget build(BuildContext context) {
    final scheme = context.kezinColors;
    final brand = context.kezinBrand;
    final (fill, content, glyph) = switch (kind) {
      KezinMapMarkerKind.meet => (
        scheme.primary,
        scheme.onPrimary,
        KezinIcons.person,
      ),
      KezinMapMarkerKind.visit => (
        brand.brand,
        brand.onBrand,
        KezinIcons.mapPin,
      ),
    };
    final label = semanticLabel;
    final hasLabel = label != null && label.isNotEmpty;
    return Semantics(
      image: hasLabel,
      label: hasLabel ? label : null,
      excludeSemantics: true,
      child: SizedBox.square(
        dimension: small ? KezinSize.mapMarkerSmall : KezinSize.mapMarker,
        child: DecoratedBox(
          decoration: ShapeDecoration(
            color: fill,
            shape: CircleBorder(
              side: BorderSide(
                color: scheme.surface,
                width: KezinSize.strokeEmphasized,
              ),
            ),
          ),
          child: Center(
            child: KezinIcon(
              glyph,
              size: small ? KezinSize.iconSmall : KezinSize.mapMarkerIcon,
              color: content,
            ),
          ),
        ),
      ),
    );
  }
}
