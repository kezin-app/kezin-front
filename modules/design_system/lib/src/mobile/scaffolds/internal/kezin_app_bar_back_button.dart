import 'package:design_system/src/common/actions/kezin_button.dart';
import 'package:design_system/src/common/actions/kezin_icon_button.dart';
import 'package:design_system/src/foundation/extensions/design_system_localization_x.dart';
import 'package:design_system/src/foundation/icons/kezin_icons.dart';
import 'package:material_ui/material_ui.dart';

/// What the navigation button of `Mobile/AppBar/Compact` does.
enum KezinAppBarNavigation {
  /// `Arrow Back`: leaves the page.
  back,

  /// `Close`: leaves a full-screen dialog route.
  close,

  /// `Menu`: opens the Scaffold's drawer.
  menu,
}

/// The navigation button of `Mobile/AppBar/Compact` (Figma
/// `Show Navigation`): a Text `Shared/IconButton`. [navigation] picks the
/// glyph and name (design-system "Back", "Close", "Open menu"); the back
/// arrow mirrors in RTL. Back and Close call [onPressed], or
/// `Navigator.maybePop` when it is null; Menu opens the drawer.
class KezinAppBarBackButton extends StatelessWidget {
  const KezinAppBarBackButton({
    this.navigation = KezinAppBarNavigation.back,
    this.onPressed,
    super.key,
  });

  final KezinAppBarNavigation navigation;
  final VoidCallback? onPressed;

  /// The button a bar shows, by Material's `AppBar` rule: none when
  /// [showBack] is false; Menu when the enclosing Scaffold has a drawer;
  /// otherwise, when the route can be dismissed or [showBack] is true,
  /// Close on a full-screen dialog route and Back elsewhere.
  static KezinAppBarNavigation? resolve(BuildContext context, bool? showBack) {
    if (showBack == false) return null;
    if (Scaffold.maybeOf(context)?.hasDrawer ?? false) {
      return KezinAppBarNavigation.menu;
    }
    final route = ModalRoute.of(context);
    if (showBack != true && !(route?.impliesAppBarDismissal ?? false)) {
      return null;
    }
    return route is PageRoute && route.fullscreenDialog
        ? KezinAppBarNavigation.close
        : KezinAppBarNavigation.back;
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.designL10n;
    final (icon, label) = switch (navigation) {
      KezinAppBarNavigation.back => (KezinIcons.arrowBack, l10n.appBarBack),
      KezinAppBarNavigation.close => (KezinIcons.close, l10n.appBarClose),
      KezinAppBarNavigation.menu => (KezinIcons.menu, l10n.appBarMenu),
    };
    final action = navigation == KezinAppBarNavigation.menu
        ? () => Scaffold.of(context).openDrawer()
        : onPressed ?? () => Navigator.maybePop(context);
    return Transform.flip(
      flipX:
          navigation == KezinAppBarNavigation.back &&
          Directionality.of(context) == TextDirection.rtl,
      child: KezinIconButton(
        icon: icon,
        semanticLabel: label,
        type: KezinButtonType.text,
        onPressed: action,
      ),
    );
  }
}
