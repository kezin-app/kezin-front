import 'dart:ui' show SemanticsRole;

import 'package:design_system/src/common/containers/internal/kezin_finite_width.dart';
import 'package:design_system/src/common/navigation/internal/kezin_tab_item.dart';
import 'package:design_system/src/common/navigation/kezin_tab.dart';
import 'package:design_system/src/foundation/extensions/build_context_kezin_x.dart';
import 'package:design_system/src/foundation/tokens/kezin_motion.dart';
import 'package:design_system/src/foundation/tokens/kezin_size.dart';
import 'package:design_system/src/foundation/tokens/kezin_spacing.dart';
import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

/// Figma property `Appearance` of `Shared/Tabs`.
enum KezinTabsAppearance {
  /// Label in `Primary` with a 2 dp bottom indicator on the selected tab.
  primary,

  /// Selected tab filled with `Primary`, Corner/Small.
  filled,
}

/// Figma property `Layout` of `Shared/Tabs`.
enum KezinTabsLayout {
  /// Tabs share the width equally.
  fixed,

  /// Tabs hug their labels and the row scrolls horizontally.
  scrollable,
}

/// `Shared/Tabs`: switches between 2 to 5 sections of one screen. Not for
/// the main navigation between screens.
///
/// A 48 high row on `Surface`, at least 240 wide. Tapping, Enter or Space
/// on an enabled unselected tab calls [onChanged] with its index; a
/// repeated tap keeps the selection. The group is one Tab stop (the
/// selected tab); while a tab has focus, the left and right arrows
/// (mirrored in RTL) move focus and selection to the neighbouring enabled
/// tab, and Home / End to the first / last enabled tab. While the
/// selected tab is disabled, Tab reaches the first enabled tab instead.
/// Screen readers get
/// a tab bar named [semanticLabel] with one tab per item. In the
/// scrollable layout the selected tab is scrolled into view.
class KezinTabs extends StatefulWidget {
  const KezinTabs({
    required this.tabs,
    required this.selectedIndex,
    required this.onChanged,
    this.appearance = KezinTabsAppearance.primary,
    this.layout = KezinTabsLayout.fixed,
    this.semanticLabel,
    super.key,
  }) : assert(
         tabs.length >= 2 && tabs.length <= 5,
         'Tabs have 2 to 5 items',
       ),
       assert(
         selectedIndex >= 0 && selectedIndex < tabs.length,
         'selectedIndex must point to a tab',
       );

  /// Figma tabs 1–5 (`Show Tab 4` / `Show Tab 5` = a fourth / fifth item).
  final List<KezinTab> tabs;

  /// Figma `Active`.
  final int selectedIndex;

  final ValueChanged<int> onChanged;

  final KezinTabsAppearance appearance;
  final KezinTabsLayout layout;

  /// Accessible name of the tab bar.
  final String? semanticLabel;

  @override
  State<KezinTabs> createState() => _KezinTabsState();
}

class _KezinTabsState extends State<KezinTabs> {
  final List<FocusNode> _nodes = [];
  final ScrollController _scroll = ScrollController();

  @override
  void initState() {
    super.initState();
    _syncNodes();
    _revealSelected(animate: false);
  }

  @override
  void didUpdateWidget(KezinTabs oldWidget) {
    super.didUpdateWidget(oldWidget);
    _syncNodes();
    if (oldWidget.selectedIndex != widget.selectedIndex ||
        oldWidget.layout != widget.layout) {
      _revealSelected(animate: true);
    }
  }

  @override
  void dispose() {
    for (final node in _nodes) {
      node.dispose();
    }
    _scroll.dispose();
    super.dispose();
  }

  void _syncNodes() {
    while (_nodes.length < widget.tabs.length) {
      _nodes.add(FocusNode(debugLabel: 'KezinTab ${_nodes.length}'));
    }
    while (_nodes.length > widget.tabs.length) {
      // Still attached to the old item until this frame rebuilds it.
      final node = _nodes.removeLast();
      WidgetsBinding.instance.addPostFrameCallback((_) => node.dispose());
    }
    final stop = _tabStop;
    for (var i = 0; i < _nodes.length; i++) {
      _nodes[i].skipTraversal = i != stop;
    }
  }

  /// The one tab Tab reaches: the selected tab, or the first enabled tab
  /// while the selected one is disabled; -1 when every tab is disabled.
  int get _tabStop {
    if (_isEnabled(widget.selectedIndex)) return widget.selectedIndex;
    return widget.tabs.indexWhere((tab) => tab.enabled);
  }

  /// Scrolls the row's own horizontal list (never an enclosing page) so
  /// the selected tab is centred, after this frame (Scrollable layout).
  void _revealSelected({required bool animate}) {
    if (widget.layout != KezinTabsLayout.scrollable) return;
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted || widget.layout != KezinTabsLayout.scrollable) return;
      if (!_scroll.hasClients) return;
      final target = _nodes[widget.selectedIndex].context?.findRenderObject();
      if (target == null || !target.attached) return;
      final reduced = MediaQuery.maybeDisableAnimationsOf(context) ?? false;
      _scroll.position.ensureVisible(
        target,
        alignment: 0.5,
        duration: animate && !reduced
            ? KezinMotion.durationMedium
            : KezinMotion.durationReduced,
        curve: KezinMotion.easingStandard,
      );
    });
  }

  bool _isEnabled(int index) => widget.tabs[index].enabled;

  void _select(int index) {
    if (index != widget.selectedIndex) widget.onChanged(index);
  }

  void _focusAndSelect(int index) {
    _nodes[index].requestFocus();
    _select(index);
  }

  /// Moves to the next enabled tab in reading order ([step] 1) or the
  /// previous one (-1) from the focused tab.
  void _move(int step) {
    final focused = _nodes.indexWhere((node) => node.hasFocus);
    if (focused < 0) return;
    final rtl = Directionality.of(context) == TextDirection.rtl;
    final delta = rtl ? -step : step;
    for (
      var index = focused + delta;
      index >= 0 && index < widget.tabs.length;
      index += delta
    ) {
      if (!_isEnabled(index)) continue;
      _focusAndSelect(index);
      return;
    }
  }

  /// Moves to the first ([last] false) or last enabled tab.
  void _jump({required bool last}) {
    if (!_nodes.any((node) => node.hasFocus)) return;
    final count = widget.tabs.length;
    for (var i = 0; i < count; i++) {
      final index = last ? count - 1 - i : i;
      if (!_isEnabled(index)) continue;
      _focusAndSelect(index);
      return;
    }
  }

  @override
  Widget build(BuildContext context) {
    final tabs = widget.tabs;
    final scrollable = widget.layout == KezinTabsLayout.scrollable;
    final filled = widget.appearance == KezinTabsAppearance.filled;
    final gap = filled ? KezinSpacing.spacing8 : KezinSpacing.spacing0;
    final children = <Widget>[
      for (var i = 0; i < tabs.length; i++) ...[
        if (i > 0 && gap > 0) SizedBox(width: gap),
        Flexible(
          fit: scrollable ? FlexFit.loose : FlexFit.tight,
          flex: scrollable ? 0 : 1,
          child: KezinTabItem(
            tab: tabs[i],
            appearance: widget.appearance,
            selected: i == widget.selectedIndex,
            enabled: _isEnabled(i),
            hug: scrollable,
            focusNode: _nodes[i],
            onTap: () => _select(i),
          ),
        ),
      ],
    ];
    final bar = Semantics(
      role: SemanticsRole.tabBar,
      container: true,
      explicitChildNodes: true,
      label: widget.semanticLabel,
      child: Row(
        mainAxisSize: scrollable ? MainAxisSize.min : MainAxisSize.max,
        children: children,
      ),
    );
    return CallbackShortcuts(
      bindings: {
        const SingleActivator(LogicalKeyboardKey.arrowRight): () => _move(1),
        const SingleActivator(LogicalKeyboardKey.arrowLeft): () => _move(-1),
        const SingleActivator(LogicalKeyboardKey.home): () =>
            _jump(last: false),
        const SingleActivator(LogicalKeyboardKey.end): () => _jump(last: true),
      },
      child: KezinFiniteWidth(
        fallback: KezinSize.tabsDefaultWidth,
        child: ConstrainedBox(
          constraints: const BoxConstraints(minWidth: KezinSize.tabsMinWidth),
          child: ColoredBox(
            color: context.kezinColors.surface,
            child: scrollable
                ? SingleChildScrollView(
                    controller: _scroll,
                    scrollDirection: Axis.horizontal,
                    child: bar,
                  )
                : bar,
          ),
        ),
      ),
    );
  }
}
