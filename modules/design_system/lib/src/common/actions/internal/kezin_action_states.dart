import 'package:material_ui/material_ui.dart';

/// What a `KezinActionFrame` with `delegateStates` hands to its content:
/// the resolved `State Layer` color (null when no interaction) and whether
/// the keyboard focus ring shows, so a part of the content (for example the
/// indicator of a vertical navigation item) can paint them itself.
class KezinActionStates extends InheritedWidget {
  const KezinActionStates({
    required this.stateLayer,
    required this.focusRing,
    required super.child,
    super.key,
  });

  final Color? stateLayer;

  /// The focus ring side to draw, or null while it is hidden.
  final BorderSide? focusRing;

  static KezinActionStates? maybeOf(BuildContext context) =>
      context.dependOnInheritedWidgetOfExactType<KezinActionStates>();

  @override
  bool updateShouldNotify(KezinActionStates oldWidget) =>
      stateLayer != oldWidget.stateLayer || focusRing != oldWidget.focusRing;
}
