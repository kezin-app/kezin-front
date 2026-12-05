import 'package:design_system/src/common/containers/internal/kezin_finite_width.dart';
import 'package:design_system/src/common/display/kezin_badge.dart';
import 'package:design_system/src/desktop/data/internal/kezin_table_title_layout.dart';
import 'package:design_system/src/foundation/extensions/build_context_kezin_x.dart';
import 'package:design_system/src/foundation/tokens/kezin_size.dart';
import 'package:design_system/src/foundation/tokens/kezin_spacing.dart';
import 'package:material_ui/material_ui.dart';

/// `Desktop/TableHeader`: the title, actions, search and filters above a
/// `KezinTable`.
///
/// A column (gap 24) of two optional rows:
/// - Title row (Figma `Show Title Row`), gap 12: the [title]
///   (`title/large`, a heading) with the [recordCount] as a `Shared/Badge`
///   Small Neutral (gap 12), the [description] under it (`body/small` `On
///   Surface Variant`, gap 4), and the [actions] flush with the end, gap 8
///   (Figma Reset `Button/Text`, Export `Button/Outlined`, Primary action
///   `Button/Primary`, all Medium — pass them in that order). The actions
///   wrap, still at the end, only when they do not fit next to the title,
///   and drop under the heading when not even one fits there.
/// - Filters row (Figma `Show Filters Row`), gap 12, bottom-aligned: the
///   [search] field under [searchLabel] (`label/large` `On Surface
///   Variant`, gap 8) filling the row, the [filters] (Figma Date from /
///   Date to, 288 each), the [toggles] and the [filtersAction] (Figma
///   Additional filters, `Button/Outlined` Medium). Without a search the
///   rest of the row sits at the end.
///
/// Below 840 dp of its own width the header is Figma `Size=Compact`: the
/// search and the filters action share the first row and the [filters]
/// share the rows below (two per row at 688). Regular
/// also falls back to Compact when the search (280), the filters (288
/// each) and the filters button do not fit in one row. Parts left null
/// take no space.
class KezinTableHeader extends StatelessWidget {
  const KezinTableHeader({
    this.title,
    this.description,
    this.recordCount,
    this.recordCountLabel,
    this.actions = const [],
    this.notice,
    this.search,
    this.searchLabel,
    this.filters = const [],
    this.toggles = const [],
    this.filtersAction,
    super.key,
  }) : assert(
         searchLabel == null || search != null,
         'A search label needs its field',
       );

  /// Figma `Title` (`Show Title`).
  final String? title;

  /// Figma `Description` (`Show Description`).
  final String? description;

  /// Figma `Record count` (`Show Record Count`); 0 shows no badge.
  final int? recordCount;

  /// What the record count means to a screen reader, for example
  /// «48 участников»; null reads the number.
  final String? recordCountLabel;

  /// Figma Reset, Export and Primary action buttons.
  final List<Widget> actions;

  /// A banner or note under the title row and above the filters, for
  /// example a `KezinBanner`; none when null.
  final Widget? notice;

  /// Figma `Search` field, for example a `KezinTextField` or
  /// `KezinSearchBar`.
  final Widget? search;

  /// Figma `Search label`.
  final String? searchLabel;

  /// Figma `Date from` / `Date to` fields, or other filter fields.
  final List<Widget> filters;

  /// Filter controls that size to their label, such as a `KezinCheckbox`:
  /// after the [filters] in the filters row (they share what the row has
  /// left, so a long label wraps only when the row is full), and in a
  /// wrapping row under the filters when Compact.
  final List<Widget> toggles;

  /// Figma `Additional filters` button.
  final Widget? filtersAction;

  @override
  Widget build(BuildContext context) {
    final title = this.title;
    final description = this.description;
    final recordCount = this.recordCount;
    final search = this.search;
    final hasHeading =
        title != null ||
        description != null ||
        (recordCount ?? 0) > 0 ||
        actions.isNotEmpty;
    final hasFilters =
        search != null ||
        filters.isNotEmpty ||
        toggles.isNotEmpty ||
        filtersAction != null;

    return KezinFiniteWidth(
      fallback: KezinSize.tableDefaultWidth,
      child: LayoutBuilder(
        builder: (context, constraints) {
          final width = constraints.maxWidth;
          // Regular needs the search's minimum, every 288 filter and room
          // for the filters button in one row; otherwise Compact.
          final regularWidth =
              KezinSize.fieldMinWidth +
              filters.length *
                  (KezinSize.tableFilterWidth + KezinSpacing.spacing12) +
              (filtersAction == null
                  ? 0
                  : KezinSpacing.spacing12 +
                        KezinSize.tableHeaderActionReserve);
          final compact =
              width < KezinSize.breakpointExpanded || width < regularWidth;
          return Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            spacing: KezinSpacing.spacing24,
            children: [
              if (hasHeading)
                _TitleRow(
                  title: title,
                  description: description,
                  recordCount: recordCount,
                  recordCountLabel: recordCountLabel,
                  actions: actions,
                ),
              ?notice,
              if (hasFilters)
                _FiltersRow(
                  search: search == null
                      ? null
                      : _SearchControl(label: searchLabel, field: search),
                  filters: filters,
                  toggles: toggles,
                  filtersAction: filtersAction,
                  compact: compact,
                ),
            ],
          );
        },
      ),
    );
  }
}

class _TitleRow extends StatelessWidget {
  const _TitleRow({
    required this.title,
    required this.description,
    required this.recordCount,
    required this.recordCountLabel,
    required this.actions,
  });

  final String? title;
  final String? description;
  final int? recordCount;
  final String? recordCountLabel;
  final List<Widget> actions;

  @override
  Widget build(BuildContext context) {
    final scheme = context.kezinColors;
    final text = context.kezinText;
    final title = this.title;
    final description = this.description;
    final recordCount = this.recordCount ?? 0;

    return KezinTableTitleLayout(
      title: title == null && recordCount == 0
          ? null
          : Row(
              spacing: KezinSpacing.spacing12,
              children: [
                if (title != null)
                  Flexible(
                    child: Semantics(
                      header: true,
                      child: Text(
                        title,
                        style: text.titleLarge?.copyWith(
                          color: scheme.onSurface,
                        ),
                      ),
                    ),
                  ),
                if (recordCount > 0)
                  KezinBadge.count(
                    recordCount,
                    tone: KezinBadgeTone.neutral,
                    semanticLabel: recordCountLabel,
                  ),
              ],
            ),
      description: description == null
          ? null
          : Text(
              description,
              style: text.bodySmall?.copyWith(color: scheme.onSurfaceVariant),
            ),
      actions: actions.isEmpty
          ? null
          : Wrap(
              alignment: WrapAlignment.end,
              spacing: KezinSpacing.spacing8,
              runSpacing: KezinSpacing.spacing8,
              children: [
                // IntrinsicWidth sizes each action to its content, so a
                // button that fills its parent hugs its label here, but never
                // past the width the actions have: a label too long for a
                // narrow header ellipsizes instead of overflowing.
                for (final action in actions) IntrinsicWidth(child: action),
              ],
            ),
    );
  }
}

/// Figma `Search control`: the label over the field, gap 8.
class _SearchControl extends StatelessWidget {
  const _SearchControl({required this.label, required this.field});

  final String? label;
  final Widget field;

  @override
  Widget build(BuildContext context) {
    final label = this.label;
    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: KezinSpacing.spacing8,
      children: [
        if (label != null)
          Text(
            label,
            style: context.kezinText.labelLarge?.copyWith(
              color: context.kezinColors.onSurfaceVariant,
            ),
          ),
        field,
      ],
    );
  }
}

class _FiltersRow extends StatelessWidget {
  const _FiltersRow({
    required this.search,
    required this.filters,
    required this.toggles,
    required this.filtersAction,
    required this.compact,
  });

  final Widget? search;
  final List<Widget> filters;
  final List<Widget> toggles;
  final Widget? filtersAction;
  final bool compact;

  @override
  Widget build(BuildContext context) {
    final search = this.search;
    final filtersAction = this.filtersAction;
    if (!compact) {
      // Without a search the controls sit at the end, as when the search
      // fills the start.
      return Row(
        mainAxisAlignment: MainAxisAlignment.end,
        crossAxisAlignment: CrossAxisAlignment.end,
        spacing: KezinSpacing.spacing12,
        children: [
          if (search != null) Expanded(child: search),
          for (final filter in filters)
            SizedBox(width: KezinSize.tableFilterWidth, child: filter),
          // IntrinsicWidth hugs the label of a control that fills its
          // parent; Flexible caps it at what the row has left, where a long
          // label wraps.
          for (final toggle in toggles)
            Flexible(child: IntrinsicWidth(child: toggle)),
          ?filtersAction,
        ],
      );
    }
    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: KezinSpacing.spacing12,
      children: [
        if (search != null || filtersAction != null)
          Row(
            crossAxisAlignment: CrossAxisAlignment.end,
            spacing: KezinSpacing.spacing12,
            children: [
              if (search != null) Expanded(child: search) else const Spacer(),
              ?filtersAction,
            ],
          ),
        if (filters.isNotEmpty) _FilterGrid(filters: filters),
        if (toggles.isNotEmpty)
          Wrap(
            spacing: KezinSpacing.spacing12,
            runSpacing: KezinSpacing.spacing12,
            children: toggles,
          ),
      ],
    );
  }
}

/// Compact filters: as many per row as fit at their 256 minimum (two at
/// the Figma 688), sharing the row width; the rest wrap.
class _FilterGrid extends StatelessWidget {
  const _FilterGrid({required this.filters});

  final List<Widget> filters;

  @override
  Widget build(BuildContext context) => LayoutBuilder(
    builder: (context, constraints) {
      const gap = KezinSpacing.spacing12;
      final width = constraints.maxWidth;
      final fit = ((width + gap) / (KezinSize.tableFilterMinWidth + gap))
          .floor();
      final perRow = fit.clamp(1, filters.length);
      final itemWidth = (width - gap * (perRow - 1)) / perRow;
      return Wrap(
        spacing: gap,
        runSpacing: gap,
        crossAxisAlignment: WrapCrossAlignment.end,
        children: [
          for (final filter in filters)
            SizedBox(width: itemWidth, child: filter),
        ],
      );
    },
  );
}
