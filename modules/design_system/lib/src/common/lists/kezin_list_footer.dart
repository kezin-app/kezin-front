import 'package:design_system/src/common/actions/internal/kezin_action_spinner.dart';
import 'package:design_system/src/common/actions/kezin_button.dart';
import 'package:design_system/src/foundation/extensions/build_context_kezin_x.dart';
import 'package:design_system/src/foundation/tokens/kezin_size.dart';
import 'package:design_system/src/foundation/tokens/kezin_spacing.dart';
import 'package:material_ui/material_ui.dart';

/// Figma property `Status` of `Shared/ListFooter`.
enum KezinListFooterStatus { loadMore, loading, error, end }

/// `Shared/ListFooter`: the end of a paginated or infinite list.
///
/// A column, padding 16, gap 12, filling the width: an Outlined "load
/// more" button, a spinner with a loading text, an error text with an
/// Outlined retry button, or the end-of-results text. The loading and
/// error texts are announced when they appear. Every text comes from the
/// caller.
class KezinListFooter extends StatelessWidget {
  /// `Status=Load More`.
  const KezinListFooter.loadMore({
    required String label,
    required VoidCallback? onPressed,
    super.key,
  }) : status = KezinListFooterStatus.loadMore,
       text = null,
       actionLabel = label,
       onAction = onPressed;

  /// `Status=Loading`.
  const KezinListFooter.loading({required String this.text, super.key})
    : status = KezinListFooterStatus.loading,
      actionLabel = null,
      onAction = null;

  /// `Status=Error`.
  const KezinListFooter.error({
    required String message,
    required String retryLabel,
    required VoidCallback? onRetry,
    super.key,
  }) : status = KezinListFooterStatus.error,
       text = message,
       actionLabel = retryLabel,
       onAction = onRetry;

  /// `Status=End`.
  const KezinListFooter.end({required String this.text, super.key})
    : status = KezinListFooterStatus.end,
      actionLabel = null,
      onAction = null;

  final KezinListFooterStatus status;

  /// The loading, error or end text.
  final String? text;

  /// Label of the load-more or retry button.
  final String? actionLabel;

  /// Load more or retry.
  final VoidCallback? onAction;

  @override
  Widget build(BuildContext context) {
    final scheme = context.kezinColors;
    final textTheme = context.kezinText;
    final text = this.text;
    final actionLabel = this.actionLabel;

    return Padding(
      padding: const EdgeInsets.all(KezinSpacing.spacing16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        mainAxisSize: MainAxisSize.min,
        children: [
          if (status == KezinListFooterStatus.loading) ...[
            Center(
              child: SizedBox.square(
                dimension: KezinSize.icon,
                child: Center(
                  child: KezinActionSpinner(color: scheme.primary),
                ),
              ),
            ),
            const SizedBox(height: KezinSpacing.spacing12),
          ],
          if (text != null)
            Semantics(
              liveRegion:
                  status == KezinListFooterStatus.loading ||
                  status == KezinListFooterStatus.error,
              child: Text(
                text,
                textAlign: TextAlign.center,
                style: status == KezinListFooterStatus.error
                    ? textTheme.bodySmall?.copyWith(color: scheme.error)
                    : textTheme.bodyMedium?.copyWith(
                        color: scheme.onSurfaceVariant,
                      ),
              ),
            ),
          if (text != null && actionLabel != null)
            const SizedBox(height: KezinSpacing.spacing12),
          if (actionLabel != null)
            KezinButton(
              label: actionLabel,
              onPressed: onAction,
              type: KezinButtonType.outlined,
            ),
        ],
      ),
    );
  }
}
