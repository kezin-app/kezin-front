import 'package:flutter/widgets.dart';

/// Marks the actions of a `KezinTable` cell: a text button there has 8 at
/// its sides instead of 24, so its label lines up with the column header
/// and the row has room for more than one action. The Cancel button of a
/// `KezinSearchHeader` uses it too, to leave the width to the field.
class KezinCellActionScope extends InheritedWidget {
  const KezinCellActionScope({required super.child, super.key});

  static bool of(BuildContext context) =>
      context.dependOnInheritedWidgetOfExactType<KezinCellActionScope>() !=
      null;

  @override
  bool updateShouldNotify(KezinCellActionScope oldWidget) => false;
}
