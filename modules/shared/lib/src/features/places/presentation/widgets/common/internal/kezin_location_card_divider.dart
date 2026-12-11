import 'package:design_system/design_system.dart';
import 'package:material_ui/material_ui.dart';

/// The divider of `Product/Shared/LocationCard` above the activity count:
/// a 1 dp dashed `Outline Variant` line (dash 4, gap 6), edge to edge.
class KezinLocationCardDivider extends StatelessWidget {
  const KezinLocationCardDivider({super.key});

  @override
  Widget build(BuildContext context) => SizedBox(
    height: KezinSize.strokeDefault,
    width: double.infinity,
    child: CustomPaint(
      painter: _DashPainter(color: context.kezinColors.outlineVariant),
    ),
  );
}

class _DashPainter extends CustomPainter {
  const _DashPainter({required this.color});

  final Color color;

  @override
  void paint(Canvas canvas, Size size) {
    final line = Paint()
      ..color = color
      ..strokeWidth = size.height;
    final middle = size.height / 2;
    for (
      var x = 0.0;
      x < size.width;
      x += KezinSize.locationCardDash + KezinSize.locationCardDashGap
    ) {
      final to = x + KezinSize.locationCardDash;
      canvas.drawLine(
        Offset(x, middle),
        Offset(to < size.width ? to : size.width, middle),
        line,
      );
    }
  }

  @override
  bool shouldRepaint(_DashPainter oldDelegate) => oldDelegate.color != color;
}
