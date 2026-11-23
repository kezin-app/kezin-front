import 'package:design_system/design_system.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared/src/localization/shared_localization_context_x.dart';
import 'package:shared/src/ui/common/internal/kezin_product_fallback_width.dart';
import 'package:shared/src/ui/common/places/kezin_map_marker.dart';

/// Figma `Target` of `Product/Shared/MapPreview`: which places of the event
/// are shown.
enum KezinMapTarget {
  /// The Event Location only.
  visit,

  /// The Meeting Point only.
  meet,

  /// Both, when the Meeting Point differs from the Event Location.
  both;

  bool get _meet => this != visit;
  bool get _visit => this != meet;
}

/// `Product/Shared/MapPreview`: the map block of the event page (BRQ-14
/// S3).
///
/// Column gap 12: the map area (240 high, `Surface Container`,
/// Corner/Large) holding the caller's [map] — the feature's OpenStreetMap
/// layer with a `KezinMapMarker` per place; this component requests no
/// tiles and geocodes nothing (decision M1) — and the attribution «©
/// OpenStreetMap contributors» (`label/small`; a `Shared/Link` to the
/// copyright page with [onAttributionTap]), always visible at its bottom
/// end (BRQ-14 S3.4). Without a map the area says «Карта
/// недоступна» and the labels below keep the address (BRQ-14 A5). Then the
/// labels (gap 8; an empty label counts as none), each with its distinct
/// marker (BRQ-14 AC7): [meetLabel]
/// («Сбор: …») and [visitLabel] («Активность: …») as [target] asks, and
/// the optional `Button/Outlined` Small [routeLabel] ([onRoute] opens the
/// device's map app with the destination; Kezin draws no route, BRQ-14
/// S3.3). For a private event and a non-member the screen leaves the
/// component out (BRQ-14 A7). Without a width bound the block takes the
/// Figma 560.
class KezinMapPreview extends StatelessWidget {
  const KezinMapPreview({
    required this.target,
    this.map,
    this.meetLabel,
    this.visitLabel,
    this.routeLabel,
    this.onRoute,
    this.onAttributionTap,
    super.key,
  }) : assert(
         target == KezinMapTarget.visit || (meetLabel ?? '') != '',
         'Target meet or both needs a meetLabel',
       ),
       assert(
         target == KezinMapTarget.meet || (visitLabel ?? '') != '',
         'Target visit or both needs a visitLabel',
       );

  final KezinMapTarget target;

  /// The map layer; null shows «Карта недоступна».
  final Widget? map;

  /// For example «Сбор: парковка у Медеу».
  final String? meetLabel;

  /// For example «Активность: Көк-Жайлау».
  final String? visitLabel;

  /// For example «Маршрут»; hidden without [onRoute].
  final String? routeLabel;
  final VoidCallback? onRoute;

  /// Makes the attribution a link; the screen opens
  /// `https://www.openstreetmap.org/copyright`.
  final VoidCallback? onAttributionTap;

  @override
  Widget build(BuildContext context) {
    final meetLabel = target._meet ? _given(this.meetLabel) : null;
    final visitLabel = target._visit ? _given(this.visitLabel) : null;
    final routeLabel = this.routeLabel;
    final onRoute = this.onRoute;
    return KezinProductFallbackWidth(
      width: KezinSize.mapPreviewWidth,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        mainAxisSize: MainAxisSize.min,
        spacing: KezinSpacing.spacing12,
        children: [
          _MapArea(map: map, onAttributionTap: onAttributionTap),
          Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            mainAxisSize: MainAxisSize.min,
            spacing: KezinSpacing.spacing8,
            children: [
              if (meetLabel != null)
                _PlaceLabel(kind: KezinMapMarkerKind.meet, label: meetLabel),
              if (visitLabel != null)
                _PlaceLabel(
                  kind: KezinMapMarkerKind.visit,
                  label: visitLabel,
                ),
            ],
          ),
          if (routeLabel != null && routeLabel.isNotEmpty && onRoute != null)
            Align(
              alignment: AlignmentDirectional.centerStart,
              child: KezinButton(
                label: routeLabel,
                type: KezinButtonType.outlined,
                size: KezinButtonSize.small,
                trailingIcon: KezinIcons.openInNew,
                semanticHint: context.l10n.mapRouteHint,
                expand: false,
                onPressed: onRoute,
              ),
            ),
        ],
      ),
    );
  }
}

/// An empty label is treated like none.
String? _given(String? label) => label == null || label.isEmpty ? null : label;

/// The 240 high map area with the attribution.
class _MapArea extends StatelessWidget {
  const _MapArea({required this.map, required this.onAttributionTap});

  final Widget? map;
  final VoidCallback? onAttributionTap;

  @override
  Widget build(BuildContext context) {
    final scheme = context.kezinColors;
    final text = context.kezinText;
    final map = this.map;
    final onAttributionTap = this.onAttributionTap;
    return ClipRRect(
      borderRadius: KezinShape.radiusLarge,
      child: SizedBox(
        height: KezinSize.mapPreviewHeight,
        child: ColoredBox(
          color: scheme.surfaceContainer,
          child: Stack(
            fit: StackFit.expand,
            children: [
              map ??
                  Center(
                    child: Padding(
                      padding: const EdgeInsets.all(KezinSpacing.spacing16),
                      child: Text(
                        context.l10n.mapUnavailable,
                        textAlign: TextAlign.center,
                        style: text.bodyMedium?.copyWith(
                          color: scheme.onSurfaceVariant,
                        ),
                      ),
                    ),
                  ),
              PositionedDirectional(
                end: KezinSpacing.spacing8,
                bottom: KezinSpacing.spacing8,
                start: KezinSpacing.spacing8,
                child: Align(
                  alignment: AlignmentDirectional.bottomEnd,
                  child: DecoratedBox(
                    decoration: ShapeDecoration(
                      color: scheme.surface,
                      shape: KezinShape.shapeSmall,
                    ),
                    child: onAttributionTap == null
                        ? Padding(
                            padding: const EdgeInsets.symmetric(
                              horizontal: KezinSpacing.spacing8,
                              vertical: KezinSpacing.spacing4,
                            ),
                            child: Text(
                              context.l10n.mapAttribution,
                              style: text.labelSmall?.copyWith(
                                color: scheme.onSurfaceVariant,
                              ),
                            ),
                          )
                        : KezinLink(
                            label: context.l10n.mapAttribution,
                            showExternalIcon: true,
                            onPressed: onAttributionTap,
                          ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// A small marker and its label (`body/medium`).
class _PlaceLabel extends StatelessWidget {
  const _PlaceLabel({required this.kind, required this.label});

  final KezinMapMarkerKind kind;
  final String label;

  @override
  Widget build(BuildContext context) => Row(
    spacing: KezinSpacing.spacing8,
    children: [
      KezinMapMarker(kind: kind, small: true),
      Expanded(
        child: Text(
          label,
          style: context.kezinText.bodyMedium?.copyWith(
            color: context.kezinColors.onSurface,
          ),
        ),
      ),
    ],
  );
}
