import 'package:design_system/design_system.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared/src/common/localization/shared_localization_context_x.dart';
import 'package:shared/src/common/presentation/widgets/internal/kezin_product_fallback_width.dart';

/// `Product/Shared/PlaceRoute`: where an event takes place and the way
/// there (BRQ-14 S3).
///
/// Column gap 12: the labels (gap 8; an empty label counts as none), each
/// with its distinct glyph (BRQ-14 AC7), [meetLabel] («Сбор: …») and
/// [visitLabel] («Активность: …»), then the `Button/Outlined` Small
/// [routeLabel]. [onRoute] opens another app with the destination: the app
/// shows no map and draws no route. For a private event and a non-member the
/// screen leaves the component out (BRQ-14 A7). Without a width bound the
/// block takes 560.
class KezinPlaceRoute extends StatelessWidget {
  const KezinPlaceRoute({
    this.meetLabel,
    this.visitLabel,
    this.routeLabel,
    this.onRoute,
    super.key,
  });

  /// For example «Сбор: парковка у Медеу».
  final String? meetLabel;

  /// For example «Активность: Көк-Жайлау».
  final String? visitLabel;

  /// For example «Маршрут»; hidden without [onRoute].
  final String? routeLabel;
  final VoidCallback? onRoute;

  @override
  Widget build(BuildContext context) {
    final scheme = context.kezinColors;
    final brand = context.kezinBrand;
    final meetLabel = this.meetLabel ?? '';
    final visitLabel = this.visitLabel ?? '';
    final routeLabel = this.routeLabel ?? '';
    final onRoute = this.onRoute;
    return KezinProductFallbackWidth(
      width: KezinSize.productPanelWidth,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        mainAxisSize: MainAxisSize.min,
        spacing: KezinSpacing.spacing12,
        children: [
          if (meetLabel.isNotEmpty || visitLabel.isNotEmpty)
            Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              mainAxisSize: MainAxisSize.min,
              spacing: KezinSpacing.spacing8,
              children: [
                if (meetLabel.isNotEmpty)
                  _PlaceLabel(
                    icon: KezinIcons.person,
                    fill: scheme.primary,
                    content: scheme.onPrimary,
                    label: meetLabel,
                  ),
                if (visitLabel.isNotEmpty)
                  _PlaceLabel(
                    icon: KezinIcons.mapPin,
                    fill: brand.brand,
                    content: brand.onBrand,
                    label: visitLabel,
                  ),
              ],
            ),
          if (routeLabel.isNotEmpty && onRoute != null)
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

/// A place label (`body/medium`) after its glyph on a [fill] circle; the
/// glyph is decorative, the label names the place.
class _PlaceLabel extends StatelessWidget {
  const _PlaceLabel({
    required this.icon,
    required this.fill,
    required this.content,
    required this.label,
  });

  final KezinIcons icon;
  final Color fill;
  final Color content;
  final String label;

  @override
  Widget build(BuildContext context) => Row(
    spacing: KezinSpacing.spacing8,
    children: [
      ExcludeSemantics(
        child: SizedBox.square(
          dimension: KezinSize.placeLabelMarker,
          child: DecoratedBox(
            decoration: ShapeDecoration(
              color: fill,
              shape: const CircleBorder(),
            ),
            child: Center(
              child: KezinIcon(
                icon,
                size: KezinSize.iconSmall,
                color: content,
              ),
            ),
          ),
        ),
      ),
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
