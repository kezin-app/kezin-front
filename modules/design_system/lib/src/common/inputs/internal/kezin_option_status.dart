import 'package:design_system/src/common/actions/internal/kezin_action_spinner.dart';
import 'package:design_system/src/foundation/extensions/build_context_kezin_x.dart';
import 'package:design_system/src/foundation/tokens/kezin_size.dart';
import 'package:design_system/src/foundation/tokens/kezin_spacing.dart';
import 'package:material_ui/material_ui.dart';

/// What a selection list says instead of rows.
enum KezinOptionStatusKind { loading, empty, error }

/// Figma frame `Result` of `Shared/Combobox` (`Menu=Loading`,
/// `No Results`, `Error`): padding 16, gap 12; the spinner in a 24 box
/// while loading; the text in `body/medium`, `On Surface Variant`
/// (`Error` for an error). A live region, so the change is announced.
class KezinOptionStatus extends StatelessWidget {
  const KezinOptionStatus({required this.kind, required this.text, super.key});

  final KezinOptionStatusKind kind;
  final String text;

  @override
  Widget build(BuildContext context) {
    final scheme = context.kezinColors;
    final color = kind == KezinOptionStatusKind.error
        ? scheme.error
        : scheme.onSurfaceVariant;
    return Semantics(
      container: true,
      liveRegion: true,
      child: Padding(
        padding: const EdgeInsets.all(KezinSpacing.spacing16),
        child: Row(
          spacing: KezinSpacing.spacing12,
          children: [
            if (kind == KezinOptionStatusKind.loading)
              SizedBox.square(
                dimension: KezinSize.icon,
                child: Center(
                  child: KezinActionSpinner(color: scheme.onSurface),
                ),
              ),
            Expanded(
              child: Text(
                text,
                style: context.kezinText.bodyMedium?.copyWith(color: color),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
