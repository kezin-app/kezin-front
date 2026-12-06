import 'package:design_system/design_system.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared/src/common/presentation/widgets/internal/kezin_product_fallback_width.dart';

/// Figma `Status` of `Product/Shared/RequestRow` (BRQ-02 4.6 request
/// states); each has its status label tone.
enum KezinRequestStatus {
  /// Info.
  underReview(KezinStatusTone.info),

  /// Success.
  approved(KezinStatusTone.success),

  /// Error.
  rejected(KezinStatusTone.error),

  /// Neutral.
  cancelled(KezinStatusTone.neutral),

  /// Success.
  done(KezinStatusTone.success);

  const KezinRequestStatus(this.tone);

  /// Tone of the `Shared/StatusLabel` of the row.
  final KezinStatusTone tone;
}

/// `Product/Shared/RequestRow`: one request in «Мои заявки» (BRQ-02 S8) —
/// an appeal, a report or a complaint.
///
/// Padding 12 · 16, gap 12: the copy column (gap 4) with [type]
/// (`label/medium`, `On Surface Variant`), [subject] (`body/large`), [meta]
/// (`body/small`, `On Surface Variant`) and the [statusLabel] in the tone of
/// [status]; with [onTap] the whole row is a button with a trailing
/// `Arrow Forward`. [showDivider] draws `Shared/Divider` Inset Start under
/// the row (off on the last row). Texts wrap. Without a width bound the row
/// takes the Figma 408.
class KezinRequestRow extends StatelessWidget {
  const KezinRequestRow({
    required this.type,
    required this.subject,
    required this.status,
    required this.statusLabel,
    this.meta,
    this.showDivider = true,
    this.onTap,
    super.key,
  }) : assert(statusLabel != '', 'A request row needs a status label');

  /// Figma `Type`, for example «Апелляция · KZ-2026-000123».
  final String type;

  /// Figma `Subject`.
  final String subject;

  /// Figma `Meta` (dates, formatted by the screen); null hides it.
  final String? meta;

  final KezinRequestStatus status;

  /// Text of the status label, for example «На рассмотрении».
  final String statusLabel;

  /// Figma `Show Divider`.
  final bool showDivider;

  /// Opens the request.
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final scheme = context.kezinColors;
    final text = context.kezinText;
    final meta = this.meta;
    final onTap = this.onTap;
    final content = Padding(
      padding: const EdgeInsets.symmetric(
        horizontal: KezinSpacing.spacing16,
        vertical: KezinSpacing.spacing12,
      ),
      child: Row(
        spacing: KezinSpacing.spacing12,
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              spacing: KezinSpacing.spacing4,
              children: [
                Text(
                  type,
                  style: text.labelMedium?.copyWith(
                    color: scheme.onSurfaceVariant,
                  ),
                ),
                Text(
                  subject,
                  style: text.bodyLarge?.copyWith(color: scheme.onSurface),
                ),
                if (meta != null)
                  Text(
                    meta,
                    style: text.bodySmall?.copyWith(
                      color: scheme.onSurfaceVariant,
                    ),
                  ),
                KezinStatusLabel(label: statusLabel, tone: status.tone),
              ],
            ),
          ),
          if (onTap != null)
            // Arrows point to the end: mirrored in RTL.
            Transform.flip(
              flipX: Directionality.of(context) == TextDirection.rtl,
              child: KezinIcon(
                KezinIcons.arrowForward,
                color: scheme.onSurface,
              ),
            ),
        ],
      ),
    );
    return KezinProductFallbackWidth(
      width: KezinSize.productListWidth,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        mainAxisSize: MainAxisSize.min,
        children: [
          if (onTap == null)
            content
          else
            KezinPressable(
              onPressed: onTap,
              shape: KezinShape.shapeNone,
              padding: EdgeInsets.zero,
              child: content,
            ),
          if (showDivider) const KezinDivider(inset: KezinDividerInset.start),
        ],
      ),
    );
  }
}
