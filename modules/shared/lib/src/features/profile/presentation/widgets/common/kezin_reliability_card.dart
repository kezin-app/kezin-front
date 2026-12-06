import 'package:design_system/design_system.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared/src/common/localization/shared_localization_context_x.dart';
import 'package:shared/src/common/presentation/widgets/internal/kezin_product_fallback_width.dart';
import 'package:shared/src/features/profile/presentation/widgets/common/internal/kezin_attendance_meter.dart';

/// Figma `State` of `Product/Shared/ReliabilityCard`.
enum KezinReliabilityState {
  normal,

  /// The reliability restriction applies (BRQ-02 R4): the value is drawn in
  /// `Error` and announced with «действует ограничение»; the screen's
  /// `description` says the restriction and its reason in words (BRQ-02
  /// R5).
  restricted,
}

/// `Product/Shared/ReliabilityCard`: the user's own reliability
/// (BRQ-02 S3).
///
/// **Own profile only** — reliability is never shown to other people
/// (BRQ-02 R1, R4); do not build this card for another user.
///
/// Padding 16, gap 8, 1 dp `Outline Variant`, Corner/Large: [title]
/// (`title/medium`) and [value] (`headline/small`; `Error` when
/// [state] is restricted), the attendance meter of [meterValue] filled
/// segments of 10 (hidden when null, for example before 5 confirmations),
/// [description] (`body/medium`, `On Surface Variant`) and an optional
/// `Button/Text` Small [actionLabel] («Как считается», «Подробнее и
/// обжаловать»). Without a width bound the card takes the Figma 358.
class KezinReliabilityCard extends StatelessWidget {
  const KezinReliabilityCard({
    required this.title,
    required this.value,
    required this.description,
    this.state = KezinReliabilityState.normal,
    this.meterValue,
    this.actionLabel,
    this.onAction,
    super.key,
  });

  final KezinReliabilityState state;

  /// For example «Ваша надёжность».
  final String title;

  /// Figma `Value`, formatted by the screen, for example «90 %».
  final String value;

  /// Filled meter segments, 0–10 (clamped); null hides the meter.
  final int? meterValue;

  /// Figma `Description`.
  final String description;

  final String? actionLabel;
  final VoidCallback? onAction;

  @override
  Widget build(BuildContext context) {
    final scheme = context.kezinColors;
    final text = context.kezinText;
    final meterValue = this.meterValue;
    final actionLabel = this.actionLabel;
    final restricted = state == KezinReliabilityState.restricted;
    return KezinProductFallbackWidth(
      width: KezinSize.productCardWidth,
      child: DecoratedBox(
        decoration: ShapeDecoration(
          shape: KezinShape.shapeLarge.copyWith(
            side: BorderSide(color: scheme.outlineVariant),
          ),
        ),
        child: Padding(
          padding: const EdgeInsets.all(KezinSpacing.spacing16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisSize: MainAxisSize.min,
            spacing: KezinSpacing.spacing8,
            children: [
              Row(
                spacing: KezinSpacing.spacing8,
                children: [
                  Expanded(
                    child: Text(
                      title,
                      style: text.titleMedium?.copyWith(
                        color: scheme.onSurface,
                      ),
                    ),
                  ),
                  Semantics(
                    // Restricted is not told by colour alone.
                    label: restricted
                        ? context.l10n.reliabilityRestrictedValue(value)
                        : null,
                    excludeSemantics: restricted,
                    child: Text(
                      value,
                      style: text.headlineSmall?.copyWith(
                        color: restricted ? scheme.error : scheme.onSurface,
                      ),
                    ),
                  ),
                ],
              ),
              if (meterValue != null) KezinAttendanceMeter(value: meterValue),
              Text(
                description,
                style: text.bodyMedium?.copyWith(
                  color: scheme.onSurfaceVariant,
                ),
              ),
              if (actionLabel != null)
                KezinButton(
                  label: actionLabel,
                  type: KezinButtonType.text,
                  size: KezinButtonSize.small,
                  expand: false,
                  onPressed: onAction,
                ),
            ],
          ),
        ),
      ),
    );
  }
}
