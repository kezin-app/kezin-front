import 'package:design_system/design_system.dart';
import 'package:material_ui/material_ui.dart';

/// The field grid of the place form: up to [columns] equal columns with a gap
/// of 16, fewer where a field would get narrower than its minimum, so every
/// field of the form starts and ends on the same lines.
class PlaceFormGrid extends StatelessWidget {
  const PlaceFormGrid({required this.children, super.key, this.columns = 3})
    : assert(columns > 0, 'A grid needs a column');

  static const double _gap = KezinSpacing.spacing16;

  /// The readable width of the form: three fields of the default width.
  static const double maxWidth = 3 * KezinSize.fieldDefaultWidth + 2 * _gap;

  /// The width of a field that takes two columns, for example the address.
  static const double twoColumns = 2 * KezinSize.fieldDefaultWidth + _gap;

  final List<Widget> children;
  final int columns;

  @override
  Widget build(BuildContext context) => LayoutBuilder(
    builder: (context, constraints) {
      final fitting =
          ((constraints.maxWidth + _gap) / (KezinSize.fieldMinWidth + _gap))
              .floor()
              .clamp(1, columns);
      // Rounded down, so a fraction of a pixel never wraps the last column.
      final width = ((constraints.maxWidth - _gap * (fitting - 1)) / fitting)
          .floorToDouble();
      return Wrap(
        spacing: _gap,
        runSpacing: KezinSpacing.spacing16,
        children: [
          for (final child in children) SizedBox(width: width, child: child),
        ],
      );
    },
  );
}
