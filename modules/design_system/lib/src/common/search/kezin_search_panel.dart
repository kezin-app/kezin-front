import 'dart:async';

import 'package:design_system/src/common/search/internal/kezin_search_dropdown.dart';
import 'package:design_system/src/common/search/internal/kezin_search_panel_scope.dart';
import 'package:design_system/src/common/search/internal/kezin_search_root.dart';
import 'package:design_system/src/common/search/kezin_search_bar.dart';
import 'package:design_system/src/common/search/kezin_search_quick_results.dart';
import 'package:design_system/src/common/search/kezin_search_result.dart';
import 'package:design_system/src/foundation/tokens/kezin_spacing.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/semantics.dart';
import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

/// Where `KezinSearchPanel` shows its results.
enum KezinSearchPanelPresentation {
  /// Below the bar, above the page content, as wide as the bar; closes on
  /// Esc or a tap outside (desktop header and hero).
  dropdown,

  /// Under the bar in the page flow (mobile search screen).
  inline,
}

/// `Shared/SearchPanel` of page `01 — Base · Shared`: a `KezinSearchBar`
/// with `KezinSearchQuickResults` 8 under it. [results] null is Figma
/// `Content=Idle`; a disabled [searchBar] is `Availability=Disabled` and
/// shows no results.
///
/// Keyboard, while the bar has focus: ↑ / ↓ move the highlighted row
/// (wrapping), Enter selects it through the results' `onSelected`, Esc
/// clears the highlight and closes the dropdown; the focus stays in the
/// text field. Without a highlighted row Enter submits the query. The
/// dropdown opens again when the bar gains focus, is tapped or the results
/// change.
///
/// No search logic lives here: the caller supplies the rows and reacts to
/// the callbacks of the bar and the results.
class KezinSearchPanel extends StatefulWidget {
  const KezinSearchPanel({
    required this.searchBar,
    this.results,
    this.presentation = KezinSearchPanelPresentation.dropdown,
    super.key,
  });

  /// Figma `Search Bar`.
  final KezinSearchBar searchBar;

  /// Figma `Results`; null is `Content=Idle`.
  final KezinSearchQuickResults? results;

  final KezinSearchPanelPresentation presentation;

  @override
  State<KezinSearchPanel> createState() => _KezinSearchPanelState();
}

class _KezinSearchPanelState extends State<KezinSearchPanel> {
  OverlayPortalController _portal = OverlayPortalController();
  final Object _tapGroup = Object();

  bool _focused = false;
  bool _open = false;
  int? _highlight;

  late final Map<Type, Action<Intent>> _actions = {
    _NextIntent: _PanelAction<_NextIntent>(
      enabled: () => _rows.isNotEmpty,
      onInvoke: () => _move(1),
    ),
    _PreviousIntent: _PanelAction<_PreviousIntent>(
      enabled: () => _rows.isNotEmpty,
      onInvoke: () => _move(-1),
    ),
    _SelectIntent: _PanelAction<_SelectIntent>(
      // Without a highlighted row or a handler, Enter submits the query.
      enabled: () => _highlight != null && widget.results?.onSelected != null,
      onInvoke: _select,
    ),
    _CloseIntent: _PanelAction<_CloseIntent>(
      enabled: () => _highlight != null || (_dropdown && _showing),
      onInvoke: _close,
    ),
  };

  static const Map<ShortcutActivator, Intent> _shortcuts = {
    SingleActivator(LogicalKeyboardKey.arrowDown): _NextIntent(),
    SingleActivator(LogicalKeyboardKey.arrowUp): _PreviousIntent(),
    SingleActivator(LogicalKeyboardKey.enter): _SelectIntent(),
    SingleActivator(LogicalKeyboardKey.numpadEnter): _SelectIntent(),
    SingleActivator(LogicalKeyboardKey.escape): _CloseIntent(),
  };

  @override
  void initState() {
    super.initState();
    // The portal stays shown; the overlay child is empty while closed.
    _portal.show();
  }

  @override
  void didUpdateWidget(KezinSearchPanel oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.presentation != widget.presentation) {
      // The portal of the previous dropdown is gone; a new one needs a
      // controller of its own.
      _portal = OverlayPortalController()..show();
    }
    final old = oldWidget.results;
    final current = widget.results;
    if (old?.content != current?.content ||
        !listEquals(old?.results, current?.results)) {
      _highlight = null;
      if (_focused) _open = true;
    }
  }

  bool get _dropdown =>
      widget.presentation == KezinSearchPanelPresentation.dropdown;

  bool get _available => widget.searchBar.enabled && widget.results != null;

  /// Whether the results are on screen.
  bool get _showing => _available && (!_dropdown || _open);

  List<KezinSearchResult> get _rows {
    final results = widget.results;
    if (!_showing || results == null || !results.content.listsRows) {
      return const [];
    }
    return results.results;
  }

  void _move(int step) {
    final count = _rows.length;
    final current = _highlight;
    final next = current == null
        ? (step > 0 ? 0 : count - 1)
        : (current + step) % count;
    setState(() => _highlight = next);
    _announce(_rows[next]);
  }

  /// Screen readers keep the focus in the field; they hear the row the
  /// keyboard moved to.
  void _announce(KezinSearchResult row) {
    final meta = row.meta;
    unawaited(
      SemanticsService.sendAnnouncement(
        View.of(context),
        meta == null ? row.text : '${row.text}, $meta',
        Directionality.of(context),
      ),
    );
  }

  void _select() {
    final index = _highlight;
    final rows = _rows;
    if (index == null || index >= rows.length) return;
    widget.results?.onSelected?.call(rows[index]);
  }

  void _close() => setState(() {
    _highlight = null;
    _open = false;
  });

  void _reopen() {
    if (!_open) setState(() => _open = true);
  }

  void _onFocusChange(bool focused) {
    _focused = focused;
    if (focused) {
      _reopen();
    } else if (_open || _highlight != null) {
      // Tab or a programmatic unfocus closes the dropdown.
      _close();
    }
  }

  @override
  Widget build(BuildContext context) {
    final results = widget.results;
    assert(
      results?.highlightedIndex == null,
      'Inside KezinSearchPanel the panel highlights rows; '
      'leave highlightedIndex null',
    );
    final showing = _showing && results != null;

    final bar = TapRegion(
      groupId: _tapGroup,
      onTapOutside: (_) {
        if (_open || _highlight != null) _close();
      },
      child: Focus(
        canRequestFocus: false,
        skipTraversal: true,
        onFocusChange: _onFocusChange,
        child: Listener(
          onPointerDown: (_) => _reopen(),
          child: Shortcuts(
            shortcuts: _shortcuts,
            child: Actions(actions: _actions, child: widget.searchBar),
          ),
        ),
      ),
    );

    if (!_dropdown) {
      return KezinSearchPanelScope(
        highlight: _highlight,
        expanded: showing,
        child: KezinSearchRoot(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            spacing: KezinSpacing.spacing8,
            children: [
              bar,
              if (showing) results,
            ],
          ),
        ),
      );
    }

    return KezinSearchPanelScope(
      highlight: _highlight,
      expanded: showing,
      child: KezinSearchRoot(
        child: OverlayPortal.overlayChildLayoutBuilder(
          controller: _portal,
          overlayChildBuilder: (context, info) => showing
              ? KezinSearchDropdown(
                  info: info,
                  gap: KezinSpacing.spacing8,
                  child: TapRegion(
                    groupId: _tapGroup,
                    // Taps on the results keep the focus in the text field.
                    child: TextFieldTapRegion(child: results),
                  ),
                )
              : const SizedBox.shrink(),
          child: bar,
        ),
      ),
    );
  }
}

class _NextIntent extends Intent {
  const _NextIntent();
}

class _PreviousIntent extends Intent {
  const _PreviousIntent();
}

class _SelectIntent extends Intent {
  const _SelectIntent();
}

class _CloseIntent extends Intent {
  const _CloseIntent();
}

/// Consumes its key only while [enabled], so arrows, Enter and Esc reach
/// the text field when the panel has nothing to do with them.
class _PanelAction<T extends Intent> extends Action<T> {
  _PanelAction({required this.enabled, required this.onInvoke});

  final bool Function() enabled;
  final VoidCallback onInvoke;

  @override
  bool isEnabled(T intent) => enabled();

  @override
  bool consumesKey(T intent) => isEnabled(intent);

  @override
  Object? invoke(T intent) {
    onInvoke();
    return null;
  }
}
