import 'dart:math' as math;

import 'package:design_system/src/common/feedback/internal/kezin_loop.dart';
import 'package:design_system/src/foundation/extensions/build_context_kezin_x.dart';
import 'package:design_system/src/foundation/icons/kezin_icon.dart';
import 'package:design_system/src/foundation/icons/kezin_icons.dart';
import 'package:design_system/src/foundation/tokens/kezin_size.dart';
import 'package:design_system/src/foundation/tokens/kezin_spacing.dart';
import 'package:material_ui/material_ui.dart';

/// `Status Symbol` of `Shared/AnswerPage` `Status=Loading`: the
/// `Status/Loading` icon, 56 in `Primary`, in a 64 box (padding 4), turning
/// once per loop. Under reduced motion it stands still; the title says
/// what is loading. Decorative.
class KezinAnswerPageStatusSymbol extends StatelessWidget {
  const KezinAnswerPageStatusSymbol({super.key});

  @override
  Widget build(BuildContext context) {
    final color = context.kezinColors.primary;
    return SizedBox.square(
      dimension: KezinSize.answerPageStatusSymbol,
      child: Padding(
        padding: const EdgeInsets.all(KezinSpacing.spacing4),
        child: KezinLoop(
          builder: (context, phase) => Transform.rotate(
            angle: phase * 2 * math.pi,
            child: KezinIcon(
              KezinIcons.statusLoading,
              size: KezinSize.answerPageStatusIcon,
              color: color,
            ),
          ),
        ),
      ),
    );
  }
}
