import 'package:design_system/src/foundation/extensions/build_context_kezin_x.dart';
import 'package:design_system/src/foundation/tokens/kezin_spacing.dart';
import 'package:material_ui/material_ui.dart';

/// `Mobile/PageHeader` of page `03 — Base · Mobile`: an app bar with a
/// persistent search under it, on `Surface`.
///
/// [appBar] is Figma's `AppBar` instance swap — `KezinLargeAppBar` (the
/// default) or `KezinAppBar`; it keeps the top safe area. [search] is
/// Figma `Show Search` (null hides the block): normally a
/// `KezinSearchBar`, inset 16 at the sides and the bottom. The header hugs
/// its height, so it sits at the top of a page body (a `Column`, or a
/// `SliverToBoxAdapter`) rather than in `Scaffold.appBar`.
class KezinPageHeader extends StatelessWidget {
  const KezinPageHeader({required this.appBar, this.search, super.key});

  /// Figma `AppBar`.
  final PreferredSizeWidget appBar;

  /// Figma `Persistent Search`; null is `Show Search` off.
  final Widget? search;

  @override
  Widget build(BuildContext context) {
    final search = this.search;
    return ColoredBox(
      color: context.kezinColors.surface,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          appBar,
          if (search != null)
            Padding(
              padding: const EdgeInsets.fromLTRB(
                KezinSpacing.spacing16,
                KezinSpacing.spacing0,
                KezinSpacing.spacing16,
                KezinSpacing.spacing16,
              ),
              child: search,
            ),
        ],
      ),
    );
  }
}
