import 'package:design_system/src/foundation/tokens/kezin_illustration_colors.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_svg/flutter_svg.dart';

/// Replaces each exported colour of a status illustration while the SVG is
/// parsed: a colour bound to a Kezin role becomes that role's colour in
/// [colors]; a pinned-palette colour stays as exported, or becomes its
/// Figma `DT` value when [dark]. The alpha of the file is kept. Any other
/// colour stays as exported.
///
/// Equal mappers give equal picture cache keys, so a theme change parses
/// the file again and the same theme reuses the picture.
@immutable
class KezinIllustrationColorMapper extends ColorMapper {
  const KezinIllustrationColorMapper(this.colors, {this.dark = false});

  final Map<KezinIllustrationRole, Color> colors;
  final bool dark;

  @override
  Color substitute(
    String? id,
    String elementName,
    String attributeName,
    Color color,
  ) {
    final argb = color.toARGB32() | 0xFF000000;
    final role = KezinIllustrationColors.roles[argb];
    final pinned = dark ? KezinIllustrationColors.pinned[argb] : null;
    final replacement = role != null
        ? colors[role]
        : (pinned == null ? null : Color(pinned));
    if (replacement == null) return color;
    return replacement.withValues(alpha: replacement.a * color.a);
  }

  @override
  bool operator ==(Object other) =>
      other is KezinIllustrationColorMapper &&
      other.dark == dark &&
      mapEquals(other.colors, colors);

  @override
  int get hashCode => Object.hash(
    dark,
    Object.hashAllUnordered(
      colors.entries.map((entry) => Object.hash(entry.key, entry.value)),
    ),
  );
}
