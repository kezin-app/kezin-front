import 'package:client_feed/src/common/presentation/extensions/client_feed_context_x.dart';
import 'package:design_system/design_system.dart';
import 'package:material_ui/material_ui.dart';

/// The title under the header of the feed (BRQ-03 S1 step 6): a question for
/// a signed-in user, an invitation for a guest.
class FeedTitle extends StatelessWidget {
  const FeedTitle({required this.signedIn, super.key});

  final bool signedIn;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return Semantics(
      header: true,
      child: Text(
        signedIn ? l10n.feedTitleUser : l10n.feedTitleGuest,
        style: context.kezinText.headlineSmall?.copyWith(
          color: context.kezinColors.onSurface,
        ),
      ),
    );
  }
}
