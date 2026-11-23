import 'dart:async';

import 'package:design_system/src/common/actions/kezin_button.dart';
import 'package:design_system/src/common/actions/kezin_icon_button.dart';
import 'package:design_system/src/common/containers/internal/kezin_finite_width.dart';
import 'package:design_system/src/common/feedback/kezin_progress.dart';
import 'package:design_system/src/desktop/navigation/internal/kezin_page_number.dart';
import 'package:design_system/src/desktop/navigation/internal/kezin_page_size_control.dart';
import 'package:design_system/src/desktop/navigation/internal/kezin_page_window.dart';
import 'package:design_system/src/foundation/extensions/build_context_kezin_x.dart';
import 'package:design_system/src/foundation/extensions/design_system_localization_x.dart';
import 'package:design_system/src/foundation/icons/kezin_icons.dart';
import 'package:design_system/src/foundation/tokens/kezin_shape.dart';
import 'package:design_system/src/foundation/tokens/kezin_size.dart';
import 'package:design_system/src/foundation/tokens/kezin_spacing.dart';
import 'package:design_system/src/foundation/tokens/kezin_state.dart';
import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

/// `Desktop/Pagination` of page `02 — Base · Desktop`: rows per page, the
/// range and page numbers under a table. The mobile pagination is
/// `KezinPagination`.
///
/// Fills its parent's width (the table width where it is unbounded):
/// padding 12 · 16, Corner/Medium on `Surface`; one row (gap 8, centred)
/// of the rows-per-page control (with [pageSizeLabel], [pageSize],
/// [pageSizes] and [onPageSizeChanged]), free space, the [rangeLabel]
/// (`body/medium` `On Surface Variant`, for example «1–4 из 48»), a Text
/// `Arrow Back` icon button, the page numbers (gap 4; the first two, the
/// last two and the current page, "…" in the gaps) and a Text `Arrow
/// Forward` icon button; arrows mirror in RTL. Figma `Position`: Previous
/// is disabled on the first page, Next on the last. Figma `Async=Loading`
/// ([loading]): every control disabled and an indeterminate linear
/// progress 4 high under the row. Figma `Availability=Disabled` ([enabled]
/// false): every control disabled, texts at 38 %.
///
/// Below 600 dp of its own width the rows-per-page control sits above the
/// navigation and the page numbers are hidden; the range (or, without
/// one, «Страница 2 из 12») stays.
///
/// [currentIndex] is 0-based; a tap calls [onChanged] with the new index.
/// While focus is inside, ← / → (mirrored in RTL) go to the previous /
/// next page and Home / End to the first / last; a key that changes
/// nothing is left to the parent. The range is a live region. Out-of-range
/// values assert in debug and are clamped in release.
class KezinDesktopPagination extends StatefulWidget {
  const KezinDesktopPagination({
    required this.currentIndex,
    required this.pageCount,
    required this.onChanged,
    this.rangeLabel,
    this.pageSizeLabel,
    this.pageSize,
    this.pageSizes = const [],
    this.onPageSizeChanged,
    this.loading = false,
    this.enabled = true,
    super.key,
  }) : assert(pageCount > 0, 'Pagination needs at least one page'),
       assert(
         currentIndex >= 0 && currentIndex < pageCount,
         'currentIndex must be a page',
       );

  /// The shown page, 0-based.
  final int currentIndex;
  final int pageCount;
  final ValueChanged<int> onChanged;

  /// Figma `Range`; null hides it.
  final String? rangeLabel;

  /// Figma `Page Size Label`; the rows-per-page control shows when the
  /// label, [pageSize] and [onPageSizeChanged] are given.
  final String? pageSizeLabel;
  final int? pageSize;

  /// The choices of the page-size menu (Figma 4 / 10 / 25 / 50 / 100).
  final List<int> pageSizes;
  final ValueChanged<int>? onPageSizeChanged;

  /// Figma `Async=Loading`.
  final bool loading;

  /// False is Figma `Availability=Disabled`.
  final bool enabled;

  @override
  State<KezinDesktopPagination> createState() => _KezinDesktopPaginationState();
}

class _KezinDesktopPaginationState extends State<KezinDesktopPagination> {
  final FocusNode _self = FocusNode(
    debugLabel: 'Pagination',
    skipTraversal: true,
  );

  int get _count => widget.pageCount < 1 ? 1 : widget.pageCount;

  int get _index => widget.currentIndex.clamp(0, _count - 1);

  bool get _active => widget.enabled && !widget.loading;

  @override
  void didUpdateWidget(KezinDesktopPagination oldWidget) {
    super.didUpdateWidget(oldWidget);
    // A focused control this update disables (Next on the last page, the
    // page number just selected, loading) drops its focus to the scope;
    // only then take focus back to the pagination so the arrow keys keep
    // working. The focus manager applies the drop in a microtask after
    // this frame, so check after it.
    final focused = FocusManager.instance.primaryFocus;
    if (focused == null || focused == _self || !_self.hasFocus) return;
    WidgetsBinding.instance.addPostFrameCallback((_) {
      scheduleMicrotask(() {
        if (!mounted || focused.hasFocus) return;
        final primary = FocusManager.instance.primaryFocus;
        if (primary == null || primary is FocusScopeNode) {
          _self.requestFocus();
        }
      });
    });
  }

  @override
  void dispose() {
    _self.dispose();
    super.dispose();
  }

  bool _go(int index) {
    if (!_active || index == _index || index < 0 || index >= _count) {
      return false;
    }
    widget.onChanged(index);
    return true;
  }

  KeyEventResult _onKey(KeyEvent event) {
    if (event is! KeyDownEvent && event is! KeyRepeatEvent) {
      return KeyEventResult.ignored;
    }
    final rtl = Directionality.of(context) == TextDirection.rtl;
    final key = event.logicalKey;
    final int? target;
    if (key == LogicalKeyboardKey.arrowLeft) {
      target = _index + (rtl ? 1 : -1);
    } else if (key == LogicalKeyboardKey.arrowRight) {
      target = _index + (rtl ? -1 : 1);
    } else if (key == LogicalKeyboardKey.home) {
      target = 0;
    } else if (key == LogicalKeyboardKey.end) {
      target = _count - 1;
    } else {
      target = null;
    }
    return target != null && _go(target)
        ? KeyEventResult.handled
        : KeyEventResult.ignored;
  }

  @override
  Widget build(BuildContext context) {
    final scheme = context.kezinColors;
    final l10n = context.designL10n;
    final rtl = Directionality.of(context) == TextDirection.rtl;
    final active = _active;
    final index = _index;
    final count = _count;
    final textColor = widget.enabled
        ? scheme.onSurfaceVariant
        : scheme.onSurfaceVariant.withValues(alpha: KezinState.disabledContent);
    final pageSizeLabel = widget.pageSizeLabel;
    final pageSize = widget.pageSize;
    final onPageSizeChanged = widget.onPageSizeChanged;
    final pageSizeControl =
        pageSizeLabel != null && pageSize != null && onPageSizeChanged != null
        ? KezinPageSizeControl(
            label: pageSizeLabel,
            pageSize: pageSize,
            pageSizes: widget.pageSizes,
            onChanged: onPageSizeChanged,
            enabled: active,
          )
        : null;

    final previous = Transform.flip(
      flipX: rtl,
      child: KezinIconButton(
        icon: KezinIcons.arrowBack,
        semanticLabel: l10n.paginationPrevious,
        type: KezinButtonType.text,
        onPressed: active && index > 0 ? () => _go(index - 1) : null,
      ),
    );
    final next = Transform.flip(
      flipX: rtl,
      child: KezinIconButton(
        icon: KezinIcons.arrowForward,
        semanticLabel: l10n.paginationNext,
        type: KezinButtonType.text,
        onPressed: active && index < count - 1 ? () => _go(index + 1) : null,
      ),
    );

    return KezinFiniteWidth(
      fallback: KezinSize.tableDefaultWidth,
      child: Focus(
        focusNode: _self,
        onKeyEvent: (node, event) => _onKey(event),
        child: Container(
          padding: const EdgeInsets.symmetric(
            horizontal: KezinSpacing.spacing16,
            vertical: KezinSpacing.spacing12,
          ),
          decoration: BoxDecoration(
            color: scheme.surface,
            borderRadius: KezinShape.radiusMedium,
          ),
          child: LayoutBuilder(
            builder: (context, constraints) {
              final stacked =
                  constraints.maxWidth < KezinSize.paginationStackBreakpoint;
              final range =
                  widget.rangeLabel ??
                  (stacked ? l10n.paginationLabel(index + 1, count) : null);
              final rangeText = range == null
                  ? null
                  : Semantics(
                      container: true,
                      liveRegion: true,
                      child: Text(
                        range,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: context.kezinText.bodyMedium?.copyWith(
                          color: textColor,
                        ),
                      ),
                    );
              return Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.stretch,
                spacing: KezinSpacing.spacing12,
                children: [
                  if (stacked) ...[
                    if (pageSizeControl != null)
                      Align(
                        alignment: AlignmentDirectional.centerStart,
                        child: pageSizeControl,
                      ),
                    Row(
                      spacing: KezinSpacing.spacing8,
                      children: [
                        if (rangeText != null)
                          Expanded(child: rangeText)
                        else
                          const Spacer(),
                        previous,
                        next,
                      ],
                    ),
                  ] else
                    Row(
                      spacing: KezinSpacing.spacing8,
                      children: [
                        if (pageSizeControl != null)
                          Flexible(child: pageSizeControl),
                        const Spacer(),
                        ?rangeText,
                        previous,
                        _PageNumbers(
                          index: index,
                          count: count,
                          enabled: active,
                          ellipsisColor: textColor,
                          onTap: _go,
                        ),
                        next,
                      ],
                    ),
                  if (widget.loading)
                    const SizedBox(
                      height: KezinSpacing.spacing4,
                      child: KezinProgress(),
                    ),
                ],
              );
            },
          ),
        ),
      ),
    );
  }
}

class _PageNumbers extends StatelessWidget {
  const _PageNumbers({
    required this.index,
    required this.count,
    required this.enabled,
    required this.ellipsisColor,
    required this.onTap,
  });

  final int index;
  final int count;
  final bool enabled;
  final Color ellipsisColor;
  final bool Function(int index) onTap;

  @override
  Widget build(BuildContext context) => Row(
    mainAxisSize: MainAxisSize.min,
    spacing: KezinSpacing.spacing4,
    children: [
      for (final page in KezinPageWindow.of(index, count))
        if (page == null)
          ExcludeSemantics(
            child: SizedBox(
              width: KezinSize.paginationEllipsis,
              child: Text(
                '…',
                textAlign: TextAlign.center,
                style: context.kezinText.labelLarge?.copyWith(
                  color: ellipsisColor,
                ),
              ),
            ),
          )
        else
          KezinPageNumber(
            page: page + 1,
            selected: page == index,
            enabled: enabled,
            onTap: () => onTap(page),
          ),
    ],
  );
}
