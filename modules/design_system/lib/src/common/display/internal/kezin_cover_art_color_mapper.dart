import 'package:design_system/src/foundation/tokens/kezin_cover_art_colors.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_svg/flutter_svg.dart';

/// Replaces each exported colour of the default cover art with the colour
/// of its role in [colors]; the alpha of the file is kept and any other
/// colour stays as exported. Equal mappers give equal picture cache keys.
@immutable
class KezinCoverArtColorMapper extends ColorMapper {
  const KezinCoverArtColorMapper(this.colors);

  final Map<KezinCoverArtRole, Color> colors;

  @override
  Color substitute(
    String? id,
    String elementName,
    String attributeName,
    Color color,
  ) {
    final role = KezinCoverArtColors.roles[color.toARGB32() | 0xFF000000];
    final replacement = role == null ? null : colors[role];
    if (replacement == null) return color;
    return replacement.withValues(alpha: replacement.a * color.a);
  }

  @override
  bool operator ==(Object other) =>
      other is KezinCoverArtColorMapper && mapEquals(other.colors, colors);

  @override
  int get hashCode => Object.hashAllUnordered(
    colors.entries.map((entry) => Object.hash(entry.key, entry.value)),
  );
}
