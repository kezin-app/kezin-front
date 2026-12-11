import 'package:design_system/src/common/actions/kezin_button.dart';
import 'package:design_system/src/desktop/data/kezin_table_message.dart';
import 'package:design_system/src/foundation/extensions/build_context_kezin_x.dart';
import 'package:design_system/src/foundation/icons/kezin_icon.dart';
import 'package:design_system/src/foundation/icons/kezin_icons.dart';
import 'package:design_system/src/foundation/tokens/kezin_spacing.dart';
import 'package:material_ui/material_ui.dart';

/// The Empty / Error status of `Desktop/Table` under the header row: a
/// centred column (padding 24, gap 8) of the `Status/Empty` or
/// `Status/Error` icon, the heading (`title/medium` `On Surface`), the
/// optional description (`body/medium` `On Surface`) and, with an action label, a
/// `Shared/Button/Secondary` Medium. Texts wrap. The block is a live
/// region so the new state is announced.
class KezinTableStatus extends StatelessWidget {
  const KezinTableStatus({
    required this.message,
    required this.error,
    super.key,
  });

  final KezinTableMessage message;
  final bool error;

  @override
  Widget build(BuildContext context) {
    final scheme = context.kezinColors;
    final text = context.kezinText;
    final actionLabel = message.actionLabel;
    final description = message.description;
    return Semantics(
      liveRegion: true,
      container: true,
      child: Padding(
        padding: const EdgeInsets.all(KezinSpacing.spacing24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          spacing: KezinSpacing.spacing8,
          children: [
            KezinIcon(
              error ? KezinIcons.statusError : KezinIcons.statusEmpty,
              color: error ? scheme.error : scheme.onSurfaceVariant,
            ),
            Semantics(
              header: true,
              child: Text(
                message.title,
                textAlign: TextAlign.center,
                style: text.titleMedium?.copyWith(color: scheme.onSurface),
              ),
            ),
            if (description != null)
              Text(
                description,
                textAlign: TextAlign.center,
                style: text.bodyMedium?.copyWith(color: scheme.onSurface),
              ),
            if (actionLabel != null)
              KezinButton(
                label: actionLabel,
                type: KezinButtonType.secondary,
                expand: false,
                onPressed: message.onAction,
              ),
          ],
        ),
      ),
    );
  }
}
