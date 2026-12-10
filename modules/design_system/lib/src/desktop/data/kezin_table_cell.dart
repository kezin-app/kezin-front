import 'package:design_system/src/common/display/kezin_avatar.dart';
import 'package:design_system/src/foundation/extensions/build_context_kezin_x.dart';
import 'package:design_system/src/foundation/tokens/kezin_spacing.dart';
import 'package:material_ui/material_ui.dart';

/// Figma property `Kind` of `.Desktop/Internal/TableCell` (Selection is
/// drawn by `KezinTable` itself), plus [custom] for any other content.
enum KezinTableCellKind { text, date, user, status, actions, custom }

/// One data cell of `KezinTable`, returned by a column's `cellBuilder`.
///
/// Padding 8 · 16 (Actions 8 · 4), content centred vertically in the 64
/// row:
/// - [KezinTableCell.text]: `body/medium` `On Surface`, wrapping onto more
///   lines (the row grows) instead of cutting the text.
/// - [KezinTableCell.date]: `body/medium` `On Surface`, hugging.
/// - [KezinTableCell.user]: a `Shared/Avatar` Small and, gap 12, the name
///   (`body/medium` `On Surface`) over the [secondary] line (`label/small`
///   `On Surface Variant`, gap 2), each wrapping. The avatar
///   is decorative; the name is read.
/// - [KezinTableCell.status]: a status slot, for example a
///   `KezinStatusLabel` or `KezinBadge`.
/// - [KezinTableCell.actions]: icon buttons (`Shared/IconButton` Text
///   48), gap 12; actions wider than the column wrap onto more lines
///   (gap 8, the row grows).
/// - [KezinTableCell.custom]: any content with the default padding.
class KezinTableCell extends StatelessWidget {
  /// `Kind=Text`.
  ///
  /// [semanticLabel] is what a screen reader says instead of [value], for a
  /// short code such as `S1`.
  const KezinTableCell.text(
    String this.value, {
    this.semanticLabel,
    super.key,
  }) : kind = KezinTableCellKind.text,
       secondary = null,
       image = null,
       child = null,
       actions = const [];

  /// `Kind=Date`.
  const KezinTableCell.date(String this.value, {super.key})
    : semanticLabel = null,
      kind = KezinTableCellKind.date,
      secondary = null,
      image = null,
      child = null,
      actions = const [];

  /// `Kind=User`: the [value] name, an optional [secondary] line and the
  /// avatar [image] (initials of [value] while it loads or without one).
  const KezinTableCell.user(
    String this.value, {
    this.secondary,
    this.image,
    super.key,
  }) : semanticLabel = null,
       kind = KezinTableCellKind.user,
       child = null,
       actions = const [];

  /// `Kind=Status`.
  const KezinTableCell.status(Widget this.child, {super.key})
    : semanticLabel = null,
      kind = KezinTableCellKind.status,
      value = null,
      secondary = null,
      image = null,
      actions = const [];

  /// `Kind=Actions`.
  const KezinTableCell.actions(this.actions, {super.key})
    : semanticLabel = null,
      kind = KezinTableCellKind.actions,
      value = null,
      secondary = null,
      image = null,
      child = null;

  /// Any other content.
  const KezinTableCell.custom(Widget this.child, {super.key})
    : semanticLabel = null,
      kind = KezinTableCellKind.custom,
      value = null,
      secondary = null,
      image = null,
      actions = const [];

  final KezinTableCellKind kind;

  /// Figma `Value`.
  final String? value;

  /// Figma `Secondary` of the User kind.
  final String? secondary;

  /// Avatar image of the User kind.
  final ImageProvider? image;

  /// Content of the Status and custom kinds.
  final Widget? child;

  /// Buttons of the Actions kind.
  final List<Widget> actions;

  /// `Kind=Text` only: read instead of the value.
  final String? semanticLabel;

  @override
  Widget build(BuildContext context) {
    final scheme = context.kezinColors;
    final text = context.kezinText;
    final value = this.value ?? '';
    final primary = text.bodyMedium?.copyWith(color: scheme.onSurface);

    final content = switch (kind) {
      KezinTableCellKind.text => Text(
        value,
        semanticsLabel: semanticLabel,
        style: primary,
      ),
      KezinTableCellKind.date => Text(value, style: primary),
      KezinTableCellKind.user => _UserContent(
        name: value,
        secondary: secondary,
        image: image,
      ),
      // A Wrap, so actions that do not fit the column (longer labels in
      // another language) go onto the next line and the row grows, like
      // the text kinds, instead of overflowing.
      KezinTableCellKind.actions => Wrap(
        spacing: KezinSpacing.spacing12,
        runSpacing: KezinSpacing.spacing8,
        crossAxisAlignment: WrapCrossAlignment.center,
        children: [
          // Each action hugs its content, as it did in a row: a button
          // that fills the width it is given would take a whole line.
          for (final action in actions) IntrinsicWidth(child: action),
        ],
      ),
      KezinTableCellKind.status ||
      KezinTableCellKind.custom => child ?? const SizedBox.shrink(),
    };

    return Padding(
      padding: EdgeInsets.symmetric(
        horizontal: kind == KezinTableCellKind.actions
            ? KezinSpacing.spacing4
            : KezinSpacing.spacing16,
        vertical: KezinSpacing.spacing8,
      ),
      child: content,
    );
  }
}

class _UserContent extends StatelessWidget {
  const _UserContent({
    required this.name,
    required this.secondary,
    required this.image,
  });

  final String name;
  final String? secondary;
  final ImageProvider? image;

  @override
  Widget build(BuildContext context) {
    final scheme = context.kezinColors;
    final text = context.kezinText;
    final secondary = this.secondary;
    return Row(
      mainAxisSize: MainAxisSize.min,
      spacing: KezinSpacing.spacing12,
      children: [
        KezinAvatar(
          size: KezinAvatarSize.small,
          image: image,
          name: name,
          excludeFromSemantics: true,
        ),
        Flexible(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            spacing: KezinSpacing.spacing2,
            children: [
              Text(
                name,
                style: text.bodyMedium?.copyWith(color: scheme.onSurface),
              ),
              if (secondary != null)
                Text(
                  secondary,
                  style: text.labelSmall?.copyWith(
                    color: scheme.onSurfaceVariant,
                  ),
                ),
            ],
          ),
        ),
      ],
    );
  }
}
