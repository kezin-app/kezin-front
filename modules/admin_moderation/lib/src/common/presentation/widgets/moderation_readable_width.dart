import 'package:material_ui/material_ui.dart';

/// Keeps reading text, forms and images of the moderation screens at a
/// readable width at the start edge; tables take the whole page.
class ModerationReadableWidth extends StatelessWidget {
  const ModerationReadableWidth({required this.child, super.key});

  static const double maxWidth = 720;

  final Widget child;

  @override
  Widget build(BuildContext context) => Align(
    alignment: AlignmentDirectional.topStart,
    heightFactor: 1,
    child: ConstrainedBox(
      constraints: const BoxConstraints(maxWidth: maxWidth),
      child: child,
    ),
  );
}
