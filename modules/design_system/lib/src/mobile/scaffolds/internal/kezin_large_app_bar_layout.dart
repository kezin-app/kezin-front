import 'package:design_system/src/foundation/extensions/build_context_kezin_x.dart';
import 'package:design_system/src/foundation/tokens/kezin_size.dart';
import 'package:design_system/src/foundation/tokens/kezin_spacing.dart';
import 'package:design_system/src/mobile/scaffolds/internal/kezin_system_bar_style.dart';
import 'package:material_ui/material_ui.dart';

/// The body of `Mobile/AppBar/Large`, shared by the box bar and the
/// collapsing sliver. Fills the height its parent gives (top safe area
/// included).
///
/// [collapse] runs from 0 (the Figma large bar: padding 8 · 16 · 16 · 16,
/// `headline/large` title, actions at the end of the 48 heading row) to 1
/// (the compact bar: 52 high, `title/medium` centred, actions 4 from the
/// end). Between them the large title scrolls up with the bar's bottom edge
/// and fades out in the first half while the compact title fades in in the
/// second; with reduced motion the titles switch at the end without a
/// fade. Exactly one title is in the semantics tree at every collapse value
/// (a header that names the route, as Material's).
///
/// Actions are assumed to be 48 wide icon buttons (Figma `Action 1/2`).
class KezinLargeAppBarLayout extends StatelessWidget {
  const KezinLargeAppBarLayout({
    required this.title,
    required this.actions,
    this.collapse = 0,
    this.scrolledUnder = false,
    super.key,
  });

  final String title;
  final List<Widget> actions;
  final double collapse;

  /// Content scrolls under the collapsed bar: `Surface Container`, as the
  /// compact bar's `Scroll=Scrolled`. The expanded bar keeps `Surface`.
  final bool scrolledUnder;

  @override
  Widget build(BuildContext context) {
    final colors = context.kezinColors;
    final text = context.kezinText;
    final t = collapse.clamp(0.0, 1.0);
    final collapsed = t >= 1;
    final reduce = context.kezinReduceMotion;
    final largeOpacity = reduce
        ? (collapsed ? 0.0 : 1.0)
        : (1 - 2 * t).clamp(0.0, 1.0);
    // Exactly one title is in the semantics tree at every collapse value:
    // the large one until it has faded out (or, with reduced motion, until
    // the bar is collapsed), then the compact one.
    final largeInSemantics = reduce ? !collapsed : t < 0.5;
    final compactOpacity = reduce
        ? (collapsed ? 1.0 : 0.0)
        : (2 * t - 1).clamp(0.0, 1.0);

    final count = actions.length;
    double actionsWidth(double gap) => count == 0
        ? 0
        : count * KezinSize.touchTargetMobile + (count - 1) * gap;
    double lerp(double from, double to) => from + (to - from) * t;
    final gap = lerp(KezinSpacing.spacing8, KezinSpacing.spacing4);
    final largeEnd =
        KezinSpacing.spacing16 +
        (count == 0
            ? 0
            : actionsWidth(KezinSpacing.spacing8) + KezinSpacing.spacing8);

    return KezinSystemBarStyle(
      color: collapsed && scrolledUnder
          ? colors.surfaceContainer
          : colors.surface,
      child: Padding(
        padding: EdgeInsets.only(top: MediaQuery.paddingOf(context).top),
        child: MediaQuery.withClampedTextScaling(
          maxScaleFactor: KezinSize.appBarMaxTextScale,
          child: Stack(
            children: [
              PositionedDirectional(
                start: KezinSpacing.spacing16,
                end: largeEnd,
                bottom: KezinSpacing.spacing16,
                height: KezinSize.touchTargetMobile,
                child: Align(
                  alignment: AlignmentDirectional.centerStart,
                  child: ExcludeSemantics(
                    excluding: !largeInSemantics,
                    child: Opacity(
                      opacity: largeOpacity,
                      child: Semantics(
                        header: true,
                        namesRoute: KezinSystemBarStyle.namesRoute,
                        child: Text(
                          title,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: text.headlineLarge?.copyWith(
                            color: colors.onSurface,
                          ),
                        ),
                      ),
                    ),
                  ),
                ),
              ),
              PositionedDirectional(
                top: 0,
                start: KezinSpacing.spacing4,
                end: KezinSpacing.spacing4,
                height: KezinSize.appBarCompact,
                child: NavigationToolbar(
                  middle: ExcludeSemantics(
                    excluding: largeInSemantics,
                    child: Opacity(
                      opacity: compactOpacity,
                      child: Semantics(
                        header: true,
                        namesRoute: KezinSystemBarStyle.namesRoute,
                        child: Text(
                          title,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: text.titleMedium?.copyWith(
                            color: colors.onSurface,
                          ),
                        ),
                      ),
                    ),
                  ),
                  trailing: SizedBox(
                    width: actionsWidth(KezinSpacing.spacing4),
                  ),
                ),
              ),
              if (count > 0)
                PositionedDirectional(
                  top: lerp(KezinSpacing.spacing8, KezinSpacing.spacing2),
                  end: lerp(KezinSpacing.spacing16, KezinSpacing.spacing4),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    spacing: gap,
                    children: actions,
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }
}
