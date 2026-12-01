import 'package:client_feed/src/common/presentation/extensions/client_feed_context_x.dart';
import 'package:design_system/design_system.dart';
import 'package:flutter/widgets.dart';

/// The search bar at the top of the feed (BRQ-03 S4 step 1): tapping it
/// opens the search screen, so it is a button that looks like the field.
class FeedSearchEntry extends StatelessWidget {
  const FeedSearchEntry({required this.onOpen, super.key});

  final VoidCallback onOpen;

  @override
  Widget build(BuildContext context) {
    final placeholder = context.l10n.searchPlaceholder;
    return Semantics(
      button: true,
      label: placeholder,
      excludeSemantics: true,
      onTap: onOpen,
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTap: onOpen,
        child: ExcludeFocus(
          child: IgnorePointer(
            child: KezinSearchBar(placeholder: placeholder),
          ),
        ),
      ),
    );
  }
}
