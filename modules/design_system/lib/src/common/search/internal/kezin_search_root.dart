import 'package:design_system/src/foundation/tokens/kezin_size.dart';
import 'package:material_ui/material_ui.dart';

/// The width rule of the search components: they fill the width their
/// parent gives (Figma `FILL`) and hug their height. Without a width bound
/// (for example in a `Row` without `Expanded`) they take the Figma default
/// field width of 320.
class KezinSearchRoot extends StatelessWidget {
  const KezinSearchRoot({required this.child, super.key});

  final Widget child;

  @override
  Widget build(BuildContext context) => LimitedBox(
    maxWidth: KezinSize.fieldDefaultWidth,
    child: SizedBox(width: double.infinity, child: child),
  );
}
