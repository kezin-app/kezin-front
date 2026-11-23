import 'package:design_system/src/common/inputs/internal/kezin_options_panel.dart';
import 'package:design_system/src/common/overlays/internal/kezin_overlay_route.dart';
import 'package:design_system/src/common/overlays/kezin_overlay_action.dart';
import 'package:design_system/src/common/overlays/kezin_popover.dart';
import 'package:design_system/src/foundation/tokens/kezin_size.dart';
import 'package:design_system/src/mobile/overlays/kezin_bottom_sheet.dart';
import 'package:flutter/foundation.dart';
import 'package:material_ui/material_ui.dart';

/// Opens the list of a picker row or a MultiSelect (Figma: `Shared/Popover`
/// + `Shared/Menu` on desktop, `Mobile/BottomSheet` with the Sheet menu on
/// mobile): from 840 dp window width a popover 280 wide under the anchor,
/// its end edge on the anchor's; below 840 a bottom sheet titled with the
/// field's label. Both scroll a long list within the window. Focus moves
/// into the list and returns to the opener when it closes. The source keeps
/// the open list in step with the field (see [KezinOptionsPanel]).
abstract final class KezinOptionsOverlay {
  static bool _wide(BuildContext context) =>
      MediaQuery.sizeOf(context).width >= KezinSize.breakpointExpanded;

  /// Completes with the chosen value, or null when the list is dismissed.
  static Future<T?> chooseOne<T extends Object>(
    BuildContext anchor, {
    required String title,
    required ValueListenable<KezinOptionsSnapshot<T>> source,
    ValueChanged<String>? onQueryChanged,
    String? searchPlaceholder,
    String? emptyText,
    bool useRootNavigator = false,
  }) {
    if (_wide(anchor)) {
      return KezinPopover.show<T>(
        anchor,
        padded: false,
        showArrow: false,
        alignEnd: true,
        builder: (overlay) => SizedBox(
          width: KezinSize.pickerListWidth,
          child: KezinOptionsPanel<T>(
            source: source,
            multiple: false,
            sheet: false,
            onQueryChanged: onQueryChanged,
            searchPlaceholder: searchPlaceholder,
            emptyText: emptyText,
            onChosen: (value) => KezinOverlayRoute.close<T>(overlay, value),
          ),
        ),
      );
    }
    return KezinBottomSheet.show<T>(
      anchor,
      useRootNavigator: useRootNavigator,
      builder: (_) => KezinBottomSheet<T>(
        title: title,
        child: Builder(
          builder: (overlay) => KezinOptionsPanel<T>(
            source: source,
            multiple: false,
            sheet: true,
            onQueryChanged: onQueryChanged,
            searchPlaceholder: searchPlaceholder,
            emptyText: emptyText,
            onChosen: (value) => KezinOverlayRoute.close<T>(overlay, value),
          ),
        ),
      ),
    );
  }

  /// Reports every change through [onChanged]; completes when the list is
  /// closed (the sheet's [doneLabel] button, Escape, a tap outside).
  static Future<void> chooseMany<T extends Object>(
    BuildContext anchor, {
    required String title,
    required ValueListenable<KezinOptionsSnapshot<T>> source,
    required ValueChanged<List<T>> onChanged,
    required String doneLabel,
    String? searchPlaceholder,
    String? emptyText,
    bool useRootNavigator = false,
  }) async {
    if (_wide(anchor)) {
      await KezinPopover.show<void>(
        anchor,
        padded: false,
        showArrow: false,
        alignEnd: true,
        builder: (_) => SizedBox(
          width: KezinSize.pickerListWidth,
          child: KezinOptionsPanel<T>(
            source: source,
            multiple: true,
            sheet: false,
            searchPlaceholder: searchPlaceholder,
            emptyText: emptyText,
            onToggled: onChanged,
          ),
        ),
      );
      return;
    }
    await KezinBottomSheet.show<void>(
      anchor,
      useRootNavigator: useRootNavigator,
      builder: (_) => KezinBottomSheet<void>(
        title: title,
        primaryAction: KezinOverlayAction<void>(label: doneLabel),
        child: KezinOptionsPanel<T>(
          source: source,
          multiple: true,
          sheet: true,
          searchPlaceholder: searchPlaceholder,
          emptyText: emptyText,
          onToggled: onChanged,
        ),
      ),
    );
  }
}
