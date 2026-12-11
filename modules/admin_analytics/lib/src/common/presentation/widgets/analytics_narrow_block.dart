import 'package:design_system/design_system.dart';
import 'package:flutter/widgets.dart';

/// A block with a table of two columns, at the start of the page and no
/// wider than a reading page: each value stays next to its label and the
/// block's actions stay next to its title.
class AnalyticsNarrowBlock extends StatelessWidget {
  const AnalyticsNarrowBlock({required this.child, super.key});

  final Widget child;

  @override
  Widget build(BuildContext context) => Align(
    alignment: AlignmentDirectional.topStart,
    child: ConstrainedBox(
      constraints: const BoxConstraints(
        maxWidth: KezinSize.pageContainerReading,
      ),
      child: child,
    ),
  );
}
