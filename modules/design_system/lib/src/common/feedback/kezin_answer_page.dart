import 'dart:math' as math;

import 'package:design_system/src/common/actions/kezin_button.dart';
import 'package:design_system/src/common/feedback/internal/kezin_answer_page_announcer.dart';
import 'package:design_system/src/common/feedback/internal/kezin_answer_page_status_symbol.dart';
import 'package:design_system/src/foundation/extensions/build_context_kezin_x.dart';
import 'package:design_system/src/foundation/illustrations/kezin_illustration.dart';
import 'package:design_system/src/foundation/illustrations/kezin_illustrations.dart';
import 'package:design_system/src/foundation/tokens/kezin_size.dart';
import 'package:design_system/src/foundation/tokens/kezin_spacing.dart';
import 'package:material_ui/material_ui.dart';

/// Figma property `Status` of `Shared/AnswerPage` and the illustration it
/// shows by default.
enum KezinAnswerPageStatus {
  /// The operation succeeded; next step as the primary action.
  success(KezinIllustrations.success),

  /// The operation or the data failed; retry as the primary action.
  error(KezinIllustrations.error),

  /// There is nothing yet; creation as the primary action.
  empty(KezinIllustrations.empty),

  /// No connection; retry as the primary action. Not a loss of data.
  offline(KezinIllustrations.offline),

  /// Still working: a turning status symbol, no actions.
  loading(null);

  const KezinAnswerPageStatus(this.illustration);

  /// The Figma default `Illustration`; null for [loading], which shows the
  /// status symbol.
  final KezinIllustrations? illustration;
}

/// `Shared/AnswerPage`: the full-screen result of an operation or state of
/// the data. A state inside a section is `KezinStateView`.
///
/// A `Surface` page, padding 24 inside the safe area. The content (max 480
/// wide) is centred in the height above the actions: the illustration of
/// the [status] at 240 × 180 (for [KezinAnswerPageStatus.loading] the
/// turning status symbol), then, gap 12 apart, the [title] (`headline/small`
/// `On Surface`, a heading), the [description] (`body/large` `On Surface
/// Variant`) and the optional [details] (`body/small` `On Surface
/// Variant`). The actions (max 480, gap 8) sit at the bottom:
/// `Shared/Button/Primary` and `Shared/Button/Text` Medium across the
/// width. Texts wrap and are never cut; the page scrolls when they do not
/// fit. Loading has no actions and its texts are a polite live region;
/// when the same page then shows a result, the result texts are announced.
/// Meant to fill a screen; in an unbounded height it is as tall as its
/// content.
class KezinAnswerPage extends StatelessWidget {
  const KezinAnswerPage({
    required this.status,
    required this.title,
    required this.description,
    this.details,
    this.illustration,
    this.primaryActionLabel,
    this.onPrimaryAction,
    this.primaryActionLoading = false,
    this.secondaryActionLabel,
    this.onSecondaryAction,
    super.key,
  }) : assert(
         status != KezinAnswerPageStatus.loading ||
             (primaryActionLabel == null &&
                 secondaryActionLabel == null &&
                 illustration == null),
         'Status=Loading has no actions and no illustration',
       ),
       assert(
         (primaryActionLabel == null || onPrimaryAction != null) &&
             (secondaryActionLabel == null || onSecondaryAction != null),
         'An action label needs its callback',
       );

  final KezinAnswerPageStatus status;

  /// Figma `Title`.
  final String title;

  /// Figma `Description`.
  final String description;

  /// Figma `Details`; null is `Show Details=false`.
  final String? details;

  /// Figma `Illustration` swap; null uses the illustration of the
  /// [status]. Not allowed for [KezinAnswerPageStatus.loading], which shows
  /// the status symbol.
  final KezinIllustrations? illustration;

  /// Figma `Primary Action`; null hides it. Both labels null is
  /// `Show Actions=false`. A label needs its callback.
  final String? primaryActionLabel;
  final VoidCallback? onPrimaryAction;

  /// The primary action is running (for example a retry): its button shows
  /// its loading state and ignores taps while the page stays as it is.
  final bool primaryActionLoading;

  /// Figma `Secondary Action`; null is `Show Secondary Action=false`.
  final String? secondaryActionLabel;
  final VoidCallback? onSecondaryAction;

  @override
  Widget build(BuildContext context) {
    final scheme = context.kezinColors;
    final text = context.kezinText;
    final loading = status == KezinAnswerPageStatus.loading;
    final details = this.details;
    // Null only for loading (asserted above).
    final scene = illustration ?? status.illustration;
    final primaryLabel = loading ? null : primaryActionLabel;
    final secondaryLabel = loading ? null : secondaryActionLabel;
    final hasActions = primaryLabel != null || secondaryLabel != null;

    final content = ConstrainedBox(
      constraints: const BoxConstraints(maxWidth: KezinSize.answerPageMaxWidth),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        spacing: KezinSpacing.spacing24,
        children: [
          Center(
            child: scene == null
                ? const KezinAnswerPageStatusSymbol()
                : KezinIllustration(scene),
          ),
          KezinAnswerPageAnnouncer(
            status: status,
            message: details == null
                ? '$title. $description'
                : '$title. $description. $details',
            child: Semantics(
              container: true,
              liveRegion: loading,
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.stretch,
                spacing: KezinSpacing.spacing12,
                children: [
                  Semantics(
                    header: true,
                    child: Text(
                      title,
                      textAlign: TextAlign.center,
                      style: text.headlineSmall?.copyWith(
                        color: scheme.onSurface,
                      ),
                    ),
                  ),
                  Text(
                    description,
                    textAlign: TextAlign.center,
                    style: text.bodyLarge?.copyWith(
                      color: scheme.onSurfaceVariant,
                    ),
                  ),
                  if (details != null)
                    Text(
                      details,
                      textAlign: TextAlign.center,
                      style: text.bodySmall?.copyWith(
                        color: scheme.onSurfaceVariant,
                      ),
                    ),
                ],
              ),
            ),
          ),
        ],
      ),
    );

    final actions = hasActions
        ? ConstrainedBox(
            constraints: const BoxConstraints(
              maxWidth: KezinSize.answerPageMaxWidth,
            ),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              spacing: KezinSpacing.spacing8,
              children: [
                if (primaryLabel != null)
                  KezinButton(
                    label: primaryLabel,
                    onPressed: onPrimaryAction,
                    loading: primaryActionLoading,
                  ),
                if (secondaryLabel != null)
                  KezinButton(
                    label: secondaryLabel,
                    onPressed: onSecondaryAction,
                    type: KezinButtonType.text,
                  ),
              ],
            ),
          )
        : null;

    // The column is at least as tall as the viewport: `spaceBetween` puts
    // the actions at the bottom and centres the content in the height
    // above them (equal free space over and under it). Taller content
    // scrolls.
    return Material(
      color: scheme.surface,
      child: SafeArea(
        child: LayoutBuilder(
          builder: (context, constraints) => SingleChildScrollView(
            padding: const EdgeInsets.all(KezinSpacing.spacing24),
            child: ConstrainedBox(
              constraints: BoxConstraints(
                // Unbounded (inside a list): as tall as the content.
                minHeight: constraints.hasBoundedHeight
                    ? math.max(
                        0,
                        constraints.maxHeight - 2 * KezinSpacing.spacing24,
                      )
                    : 0,
              ),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  const SizedBox.shrink(),
                  if (actions == null)
                    content
                  else
                    Padding(
                      padding: const EdgeInsets.only(
                        bottom: KezinSpacing.spacing24,
                      ),
                      child: content,
                    ),
                  actions ?? const SizedBox.shrink(),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
