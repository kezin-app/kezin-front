import 'package:material_ui/material_ui.dart';

Widget baseButtonProgressIndicator(Color color) => SizedBox(
  width: 20,
  height: 20,
  child: CircularProgressIndicator(strokeWidth: 2, color: color),
);
