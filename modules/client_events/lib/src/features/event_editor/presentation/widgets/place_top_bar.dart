import 'package:design_system/design_system.dart';
import 'package:material_ui/material_ui.dart';

/// The top bar of a place page: Back on a round surface over the photo; once
/// the content has scrolled past [solidAt] the bar turns to `Surface` and
/// shows the [title].
class PlaceTopBar extends StatelessWidget {
  const PlaceTopBar({
    required this.title,
    required this.scroll,
    required this.solidAt,
    required this.onBack,
    super.key,
  });

  final String title;
  final ScrollController scroll;

  /// The scroll offset at which the sheet reaches the bar.
  final double solidAt;
  final VoidCallback onBack;

  @override
  Widget build(BuildContext context) {
    final scheme = context.kezinColors;
    return ListenableBuilder(
      listenable: scroll,
      builder: (context, back) {
        final solid = scroll.hasClients && scroll.offset >= solidAt;
        return AnimatedContainer(
          duration: MediaQuery.disableAnimationsOf(context)
              ? Duration.zero
              : KezinMotion.durationMedium,
          curve: KezinMotion.easingStandard,
          color: scheme.surface.withValues(alpha: solid ? 1 : 0),
          padding: EdgeInsets.only(
            top: MediaQuery.paddingOf(context).top + KezinSpacing.spacing4,
            bottom: KezinSpacing.spacing4,
            left: KezinSpacing.spacing16,
            right: KezinSpacing.spacing16,
          ),
          child: Row(
            spacing: KezinSpacing.spacing12,
            children: [
              ?back,
              Expanded(
                child: solid
                    // The name in the sheet is the heading of the page.
                    ? ExcludeSemantics(
                        child: MediaQuery.withClampedTextScaling(
                          maxScaleFactor: KezinSize.appBarMaxTextScale,
                          child: Text(
                            title,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: context.kezinText.titleMedium?.copyWith(
                              color: scheme.onSurface,
                            ),
                          ),
                        ),
                      )
                    : const SizedBox.shrink(),
              ),
            ],
          ),
        );
      },
      child: KezinIconButton(
        icon: KezinIcons.arrowBack,
        semanticLabel: MaterialLocalizations.of(context).backButtonTooltip,
        type: KezinButtonType.secondary,
        onPressed: onBack,
      ),
    );
  }
}
