import 'package:admin_moderation/src/common/presentation/extensions/admin_moderation_context_x.dart';
import 'package:admin_moderation/src/common/presentation/extensions/back_to_queue_x.dart';
import 'package:design_system/design_system.dart';
import 'package:material_ui/material_ui.dart';

/// A page whose subject did not load: the state itself and, under its retry,
/// the way back to the queue, since retrying a wrong address never helps.
class ModerationErrorState extends StatelessWidget {
  const ModerationErrorState({
    required this.illustration,
    required this.title,
    required this.description,
    required this.onRetry,
    super.key,
  });

  final KezinIllustrationArt illustration;
  final String title;
  final String description;

  /// Null when there is nothing to retry (the subject does not exist): the
  /// action of the state is then the way back.
  final VoidCallback? onRetry;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final onRetry = this.onRetry;
    return Center(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          KezinStateView(
            illustration: illustration,
            title: title,
            description: description,
            actionLabel: onRetry == null
                ? l10n.moderationBackToQueue
                : l10n.caseRetry,
            onAction: onRetry ?? context.backToQueue,
          ),
          if (onRetry != null)
            KezinButton(
              label: l10n.moderationBackToQueue,
              type: KezinButtonType.text,
              expand: false,
              onPressed: context.backToQueue,
            ),
        ],
      ),
    );
  }
}
