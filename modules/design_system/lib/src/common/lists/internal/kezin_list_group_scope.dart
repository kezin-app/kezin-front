import 'package:material_ui/material_ui.dart';

/// Gives a row of a list group the corners it sits in: Corner/Large on
/// top for the first row, at the bottom for the last, none in between. The
/// row shapes its state layer and focus ring with it, so the ring is not
/// cut by the group's rounded surface.
class KezinListGroupScope extends InheritedWidget {
  const KezinListGroupScope({
    required this.radius,
    required super.child,
    super.key,
  });

  final BorderRadius radius;

  /// The corners of the enclosing group row; none outside a group.
  static BorderRadius radiusOf(BuildContext context) =>
      context
          .dependOnInheritedWidgetOfExactType<KezinListGroupScope>()
          ?.radius ??
      BorderRadius.zero;

  @override
  bool updateShouldNotify(KezinListGroupScope oldWidget) =>
      radius != oldWidget.radius;
}
