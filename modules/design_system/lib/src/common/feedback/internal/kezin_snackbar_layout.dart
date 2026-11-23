import 'dart:math' as math;

import 'package:design_system/src/foundation/tokens/kezin_size.dart';
import 'package:design_system/src/foundation/tokens/kezin_spacing.dart';
import 'package:material_ui/material_ui.dart';

/// Where the snackbar sits in the width the `Scaffold` gives it, worked out
/// from that width alone so it follows every resize.
///
/// Below [KezinSize.breakpointExpanded]: `Mobile/Snackbar`, 16 from the
/// sides and the bottom, 280–720 wide and centred. From it:
/// `Desktop/Snackbar`, 344–560 wide at the bottom start, 24 from the
/// edges. Never wider than the room left by the margins.
@immutable
class KezinSnackbarLayout {
  factory KezinSnackbarLayout.of(double slotWidth) {
    final desktop = slotWidth >= KezinSize.breakpointExpanded;
    final margin = desktop ? KezinSpacing.spacing24 : KezinSpacing.spacing16;
    final room = math.max<double>(0, slotWidth - 2 * margin);
    final (min, max) = desktop
        ? (KezinSize.snackbarMinWidthDesktop, KezinSize.snackbarMaxWidthDesktop)
        : (KezinSize.snackbarMinWidthMobile, KezinSize.snackbarMaxWidthMobile);
    final width = room
        .clamp(math.min(min, room), math.min(max, room))
        .toDouble();
    return KezinSnackbarLayout._(
      desktop: desktop,
      start: desktop ? margin : (slotWidth - width) / 2,
      width: width,
      bottom: margin,
    );
  }

  const KezinSnackbarLayout._({
    required this.desktop,
    required this.start,
    required this.width,
    required this.bottom,
  });

  final bool desktop;

  /// Distance from the leading edge of the slot.
  final double start;
  final double width;

  /// Distance from the bottom of the slot.
  final double bottom;

  /// The snackbar's horizontal extent inside [slot], in [direction].
  Rect rectIn(Rect slot, TextDirection direction) {
    final left = direction == TextDirection.ltr
        ? slot.left + start
        : slot.right - start - width;
    return Rect.fromLTRB(
      left,
      slot.top,
      left + width,
      math.max(slot.top, slot.bottom - bottom),
    );
  }
}
