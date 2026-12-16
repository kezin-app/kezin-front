import 'package:design_system/src/common/feedback/internal/kezin_snackbar_layout.dart';
import 'package:material_ui/material_ui.dart';

/// The shape of the Material `SnackBar` around the design-system snackbar: only
/// the rectangle the snackbar occupies ([KezinSnackbarLayout]), so the
/// transparent rest of the full-width slot lets taps through to the
/// screen. Paints nothing.
class KezinSnackbarSlotBorder extends ShapeBorder {
  const KezinSnackbarSlotBorder();

  @override
  EdgeInsetsGeometry get dimensions => EdgeInsets.zero;

  @override
  Path getInnerPath(Rect rect, {TextDirection? textDirection}) =>
      getOuterPath(rect, textDirection: textDirection);

  @override
  Path getOuterPath(Rect rect, {TextDirection? textDirection}) =>
      Path()..addRect(
        KezinSnackbarLayout.of(
          rect.width,
        ).rectIn(rect, textDirection ?? TextDirection.ltr),
      );

  @override
  void paint(Canvas canvas, Rect rect, {TextDirection? textDirection}) {}

  @override
  ShapeBorder scale(double t) => this;

  @override
  bool operator ==(Object other) => other is KezinSnackbarSlotBorder;

  @override
  int get hashCode => (KezinSnackbarSlotBorder).hashCode;
}
