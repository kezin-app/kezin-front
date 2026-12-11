import 'package:design_system/src/common/containers/internal/kezin_finite_width.dart';
import 'package:design_system/src/common/display/kezin_badge.dart';
import 'package:design_system/src/desktop/data/internal/kezin_table_title_layout.dart';
import 'package:design_system/src/desktop/data/kezin_filter_field.dart';
import 'package:design_system/src/desktop/data/kezin_filter_row.dart';
import 'package:design_system/src/foundation/extensions/build_context_kezin_x.dart';
import 'package:design_system/src/foundation/tokens/kezin_size.dart';
import 'package:design_system/src/foundation/tokens/kezin_spacing.dart';
import 'package:material_ui/material_ui.dart';

/// What the title of a [KezinTableHeader] names.
enum KezinTableHeaderLevel {
  /// The whole page (Figma `Product/Desktop/AdminPageHeader`).
  page,

  /// One table or block of a page (Figma `Desktop/TableHeader`).
  section,
}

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
/// - Filters row (Figma `Show Filters Row`): a [KezinFilterRow] of the
///   [search] under its [searchLabel], the [filters], the [toggles] and the
///   [filtersAction] (Figma Additional filters, `Button/Outlined` Medium),
///   from the start edge. It wraps when it does not fit.
///
/// [level] `page` is the title of a whole page (`headline/small` with a
/// `body/medium` description, at most 720 wide), used by
/// `KezinAdminPageHeader`, so both headers share one layout. Parts left
/// null take no space.
class KezinTableHeader extends StatelessWidget {
  const KezinTableHeader({
    this.title,
    this.description,
    this.recordCount,
    this.recordCountLabel,
    this.labels = const [],
    this.actions = const [],
    this.notice,
    this.search,
    this.searchLabel,
    this.filters = const [],
    this.toggles = const [],
    this.filtersAction,
    this.level = KezinTableHeaderLevel.section,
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

  /// `KezinStatusLabel`s of the titled object ("Draft", "Suspended") after
  /// the title and the count; they wrap under a long title.
  final List<Widget> labels;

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

  /// What the [title] names.
  final KezinTableHeaderLevel level;

  @override
  Widget build(BuildContext context) {
    final title = this.title;
    final description = this.description;
    final recordCount = this.recordCount;
    final search = this.search;
    final searchLabel = this.searchLabel;
    final hasHeading =
        title != null ||
        description != null ||
        (recordCount ?? 0) > 0 ||
        labels.isNotEmpty ||
        actions.isNotEmpty;
    final hasFilters =
        search != null ||
        filters.isNotEmpty ||
        toggles.isNotEmpty ||
        filtersAction != null;

    return KezinFiniteWidth(
      fallback: KezinSize.tableDefaultWidth,
      child: Column(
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
              labels: labels,
              actions: actions,
              level: level,
            ),
          ?notice,
          if (hasFilters)
            KezinFilterRow(
              search: search == null || searchLabel == null
                  ? search
                  : KezinFilterField(label: searchLabel, child: search),
              filters: filters,
              toggles: toggles,
              action: filtersAction,
            ),
        ],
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
    required this.labels,
    required this.actions,
    required this.level,
  });

  final KezinTableHeaderLevel level;
  final String? title;
  final String? description;
  final int? recordCount;
  final String? recordCountLabel;
  final List<Widget> labels;
  final List<Widget> actions;

  @override
  Widget build(BuildContext context) {
    final scheme = context.kezinColors;
    final text = context.kezinText;
    final title = this.title;
    final description = this.description;
    final recordCount = this.recordCount ?? 0;
    final page = level == KezinTableHeaderLevel.page;

    final titleText = title == null
        ? null
        : Semantics(
            header: true,
            child: Text(
              title,
              style: (page ? text.headlineSmall : text.titleLarge)?.copyWith(
                color: scheme.onSurface,
              ),
            ),
          );
    final badge = recordCount > 0
        ? KezinBadge.count(
            recordCount,
            tone: KezinBadgeTone.neutral,
            semanticLabel: recordCountLabel,
          )
        : null;
    final parts = [?titleText, ?badge, ...labels];
    return KezinTableTitleLayout(
      titleSpacing: labels.isEmpty
          ? 0
          : KezinSpacing.spacing12 * (parts.length - 1),
      title: parts.isEmpty
          ? null
          : labels.isNotEmpty
          ? Wrap(
              spacing: KezinSpacing.spacing12,
              runSpacing: KezinSpacing.spacing4,
              crossAxisAlignment: WrapCrossAlignment.center,
              children: parts,
            )
          : Row(
              spacing: KezinSpacing.spacing12,
              children: [
                if (titleText != null) Flexible(child: titleText),
                ?badge,
              ],
            ),
      description: description == null
          ? null
          : ConstrainedBox(
              constraints: BoxConstraints(
                maxWidth: page
                    ? KezinSize.pageContainerReading
                    : double.infinity,
              ),
              child: Text(
                description,
                style: (page ? text.bodyMedium : text.bodySmall)?.copyWith(
                  color: scheme.onSurfaceVariant,
                ),
              ),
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
