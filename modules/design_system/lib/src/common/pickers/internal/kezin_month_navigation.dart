import 'package:design_system/src/common/actions/kezin_button.dart';
import 'package:design_system/src/common/actions/kezin_icon_button.dart';
import 'package:design_system/src/common/pickers/internal/kezin_calendar_text.dart';
import 'package:design_system/src/foundation/extensions/build_context_kezin_x.dart';
import 'package:design_system/src/foundation/extensions/design_system_localization_x.dart';
import 'package:design_system/src/foundation/icons/kezin_icons.dart';
import 'package:design_system/src/foundation/tokens/kezin_size.dart';
import 'package:design_system/src/foundation/tokens/kezin_spacing.dart';
import 'package:material_ui/material_ui.dart';

/// `Month navigation` of the date pickers: Text IconButtons for the
/// previous and next month at the ends and the month label (`title/medium`
/// `On Surface`) centred between them, 48 high. A null callback disables
/// its arrow (the bound of the calendar). [showPrevious] / [showNext] false
/// leave an empty 48 slot instead (the inner sides of Two Months).
///
/// With [announcement] the label is a live region that reads it (the
/// visible month or months); without, the label is not announced on
/// change.
class KezinMonthNavigation extends StatelessWidget {
  const KezinMonthNavigation({
    required this.month,
    required this.onPrevious,
    required this.onNext,
    this.showPrevious = true,
    this.showNext = true,
    this.announcement,
    super.key,
  });

  final DateTime month;
  final VoidCallback? onPrevious;
  final VoidCallback? onNext;
  final bool showPrevious;
  final bool showNext;
  final String? announcement;

  @override
  Widget build(BuildContext context) {
    final l10n = context.designL10n;
    final rtl = Directionality.of(context) == TextDirection.rtl;
    return Row(
      spacing: KezinSpacing.spacing8,
      children: [
        if (showPrevious)
          KezinIconButton(
            icon: rtl ? KezinIcons.arrowForward : KezinIcons.arrowBack,
            semanticLabel: l10n.pickerPreviousMonth,
            type: KezinButtonType.text,
            onPressed: onPrevious,
          )
        else
          const SizedBox(width: KezinSize.touchTargetMobile),
        Expanded(
          child: Semantics(
            liveRegion: announcement != null,
            label: announcement,
            excludeSemantics: announcement != null,
            child: Text(
              KezinCalendarText.of(context).month(month),
              textAlign: TextAlign.center,
              style: context.kezinText.titleMedium?.copyWith(
                color: context.kezinColors.onSurface,
              ),
            ),
          ),
        ),
        if (showNext)
          KezinIconButton(
            icon: rtl ? KezinIcons.arrowBack : KezinIcons.arrowForward,
            semanticLabel: l10n.pickerNextMonth,
            type: KezinButtonType.text,
            onPressed: onNext,
          )
        else
          const SizedBox(width: KezinSize.touchTargetMobile),
      ],
    );
  }
}
