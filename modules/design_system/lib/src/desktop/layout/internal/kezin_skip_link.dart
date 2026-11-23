import 'package:design_system/src/common/actions/kezin_button.dart';
import 'package:material_ui/material_ui.dart';

/// The skip link of `Desktop/PageLayout`: a Small Primary button that is
/// drawn and takes pointer input only while keyboard focus is on it, and
/// stays in semantics so screen readers can use it at any time.
/// Activating it calls [onPressed].
class KezinSkipLink extends StatefulWidget {
  const KezinSkipLink({
    required this.label,
    required this.onPressed,
    super.key,
  });

  final String label;
  final VoidCallback onPressed;

  @override
  State<KezinSkipLink> createState() => _KezinSkipLinkState();
}

class _KezinSkipLinkState extends State<KezinSkipLink> {
  bool _focused = false;

  @override
  Widget build(BuildContext context) => Focus(
    canRequestFocus: false,
    skipTraversal: true,
    onFocusChange: (focused) => setState(() => _focused = focused),
    child: IgnorePointer(
      ignoring: !_focused,
      child: Opacity(
        opacity: _focused ? 1 : 0,
        alwaysIncludeSemantics: true,
        child: KezinButton(
          label: widget.label,
          size: KezinButtonSize.small,
          expand: false,
          onPressed: widget.onPressed,
        ),
      ),
    ),
  );
}
