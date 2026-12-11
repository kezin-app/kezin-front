import 'package:design_system/src/common/actions/internal/kezin_cell_action_scope.dart';
import 'package:design_system/src/common/actions/kezin_button.dart';
import 'package:design_system/src/common/actions/kezin_icon_button.dart';
import 'package:design_system/src/common/display/kezin_avatar.dart';
import 'package:design_system/src/desktop/data/kezin_table_row_menu.dart';
import 'package:design_system/src/foundation/extensions/build_context_kezin_x.dart';
import 'package:design_system/src/foundation/tokens/kezin_spacing.dart';
import 'package:material_ui/material_ui.dart';

/// Figma property `Kind` of `.Desktop/Internal/TableCell` (Selection is
/// drawn by `KezinTable` itself), plus [custom] for any other content.
enum KezinTableCellKind { text, date, user, status, actions, custom }

/// One data cell of `KezinTable`, returned by a column's `cellBuilder`.
///
/// Padding 8 · 16 (Actions 4 at the end, and at the start what lines the
/// first action up with the column header), content centred vertically in the
/// 64 row:
/// - [KezinTableCell.text]: `body/medium` `On Surface`, wrapping onto more
///   lines (the row grows) instead of cutting the text; an optional
///   secondary line (`label/small` `On Surface Variant`, gap 2) and status
///   label.
/// - [KezinTableCell.date]: `body/medium` `On Surface`, hugging.
/// - [KezinTableCell.user]: a `Shared/Avatar` Small and, gap 12, the name
///   (`body/medium` `On Surface`) over the [secondary] line (`label/small`
///   `On Surface Variant`, gap 2), each wrapping. The avatar
///   is decorative; the name is read.
/// - [KezinTableCell.status]: a status slot, for example a
///   `KezinStatusLabel` or `KezinBadge`.
/// - [KezinTableCell.actions]: small buttons, icon buttons or a
///   `KezinTableRowMenu`, gap 12; a text button has 8 at its sides here;
///   actions wider than the column wrap onto more lines (gap 8, the row grows).
/// - [KezinTableCell.custom]: any content with the default padding.
class KezinTableCell extends StatelessWidget {
  /// `Kind=Text`.
  ///
  /// [semanticLabel] is what a screen reader says instead of [value], for a
  /// short code such as `S1`. [secondary] is a second line of the same
  /// fact (a role under a name, a module under an action), and [status] a
  /// `KezinStatusLabel` after the value.
  const KezinTableCell.text(
    String this.value, {
    this.semanticLabel,
    this.secondary,
    this.emphasized = false,
    this.isAlert = false,
    Widget? status,
    super.key,
  }) : kind = KezinTableCellKind.text,
       image = null,
       child = status,
       actions = const [];

  /// `Kind=Date`.
  const KezinTableCell.date(String this.value, {super.key})
    : semanticLabel = null,
      emphasized = false,
      isAlert = false,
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
       emphasized = false,
       isAlert = false,
       kind = KezinTableCellKind.user,
       child = null,
       actions = const [];

  /// `Kind=Status`.
  const KezinTableCell.status(Widget this.child, {super.key})
    : semanticLabel = null,
      emphasized = false,
      isAlert = false,
      kind = KezinTableCellKind.status,
      value = null,
      secondary = null,
      image = null,
      actions = const [];

  /// `Kind=Actions`.
  const KezinTableCell.actions(this.actions, {super.key})
    : semanticLabel = null,
      emphasized = false,
      isAlert = false,
      kind = KezinTableCellKind.actions,
      value = null,
      secondary = null,
      image = null,
      child = null;

  /// Any other content.
  const KezinTableCell.custom(Widget this.child, {super.key})
    : semanticLabel = null,
      emphasized = false,
      isAlert = false,
      kind = KezinTableCellKind.custom,
      value = null,
      secondary = null,
      image = null,
      actions = const [];

  final KezinTableCellKind kind;

  /// Figma `Value`.
  final String? value;

  /// Figma `Secondary` of the User and Text kinds.
  final String? secondary;

  /// Avatar image of the User kind.
  final ImageProvider? image;

  /// Content of the Status and custom kinds; the status of the Text kind.
  final Widget? child;

  /// Buttons of the Actions kind.
  final List<Widget> actions;

  /// `Kind=Text` only: the value in the emphasized weight (the name of the
  /// row).
  final bool emphasized;

  /// `Kind=Text` only: the value in the error colour; the row must still
  /// say why in words.
  final bool isAlert;

  /// `Kind=Text` only: read instead of the value.
  final String? semanticLabel;

  /// The label or glyph of a borderless first action, and the outline of any
  /// other one, start at 16, where the column label starts.
  double get _actionsStart => switch (actions.firstOrNull) {
    KezinButton(type: KezinButtonType.text) ||
    KezinTableRowMenu() ||
    KezinIconButton(
      type: KezinButtonType.text,
      size: KezinButtonSize.small,
    ) => KezinSpacing.spacing8,
    KezinIconButton(type: KezinButtonType.text) => KezinSpacing.spacing4,
    _ => KezinSpacing.spacing16,
  };

  @override
  Widget build(BuildContext context) {
    final scheme = context.kezinColors;
    final text = context.kezinText;
    final value = this.value ?? '';
    final primary = text.bodyMedium?.copyWith(color: scheme.onSurface);

    final content = switch (kind) {
      KezinTableCellKind.text => _TextContent(
        value: Text(
          value,
          semanticsLabel: semanticLabel,
          style: (emphasized ? context.kezinTextEmphasized.bodyMedium : primary)
              ?.copyWith(color: isAlert ? scheme.error : scheme.onSurface),
        ),
        secondary: secondary,
        status: child,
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
      KezinTableCellKind.actions => KezinCellActionScope(
        child: Wrap(
          spacing: KezinSpacing.spacing12,
          runSpacing: KezinSpacing.spacing8,
          crossAxisAlignment: WrapCrossAlignment.center,
          children: [
            // Each action hugs its content, as it did in a row: a button
            // that fills the width it is given would take a whole line.
            for (final action in actions) IntrinsicWidth(child: action),
          ],
        ),
      ),
      KezinTableCellKind.status ||
      KezinTableCellKind.custom => child ?? const SizedBox.shrink(),
    };

    return Padding(
      padding: kind == KezinTableCellKind.actions
          ? EdgeInsetsDirectional.fromSTEB(
              _actionsStart,
              KezinSpacing.spacing8,
              KezinSpacing.spacing4,
              KezinSpacing.spacing8,
            )
          : const EdgeInsets.symmetric(
              horizontal: KezinSpacing.spacing16,
              vertical: KezinSpacing.spacing8,
            ),
      child: content,
    );
  }
}

/// The value with its status label after it, over the secondary line.
class _TextContent extends StatelessWidget {
  const _TextContent({
    required this.value,
    required this.secondary,
    required this.status,
  });

  final Widget value;
  final String? secondary;
  final Widget? status;

  @override
  Widget build(BuildContext context) {
    final secondary = this.secondary;
    final status = this.status;
    if (secondary == null && status == null) return value;
    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.start,
      spacing: KezinSpacing.spacing2,
      children: [
        if (status == null)
          value
        else
          Wrap(
            spacing: KezinSpacing.spacing8,
            runSpacing: KezinSpacing.spacing4,
            crossAxisAlignment: WrapCrossAlignment.center,
            children: [value, status],
          ),
        if (secondary != null)
          Text(
            secondary,
            style: context.kezinText.labelSmall?.copyWith(
              color: context.kezinColors.onSurfaceVariant,
            ),
          ),
      ],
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
