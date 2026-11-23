import 'package:design_system/src/common/inputs/internal/kezin_field_style.dart';
import 'package:design_system/src/foundation/extensions/build_context_kezin_x.dart';
import 'package:design_system/src/foundation/tokens/kezin_spacing.dart';
import 'package:material_ui/material_ui.dart';

/// Figma frame `Supporting`: the helper, error or success message, which
/// wraps, and the optional counter at the end, 8 apart.
///
/// The helper and success messages are excluded from semantics (the input
/// reads them as its hint); an error is a live region; the counter is its
/// own node.
class KezinFieldSupporting extends StatelessWidget {
  const KezinFieldSupporting({
    required this.message,
    required this.kind,
    required this.disabled,
    this.counter,
    this.counterColor,
    super.key,
  });

  final String? message;
  final KezinSupportingKind kind;
  final bool disabled;
  final String? counter;

  /// Color of the counter; the message color when null.
  final Color? counterColor;

  @override
  Widget build(BuildContext context) {
    final color = KezinFieldStyle.supporting(
      context.kezinColors,
      kind: kind,
      disabled: disabled,
    );
    final style = context.kezinText.bodySmall;
    final message = this.message;
    final counter = this.counter;

    final messageText = message == null
        ? null
        : Text(message, style: style?.copyWith(color: color));

    return Row(
      spacing: KezinSpacing.spacing8,
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Expanded(
          child: switch (messageText) {
            null => const SizedBox.shrink(),
            // An error is announced when it appears, even while focus is
            // elsewhere; the input also reads it as its hint.
            final text when kind == KezinSupportingKind.error => Semantics(
              container: true,
              liveRegion: true,
              child: text,
            ),
            final text => ExcludeSemantics(child: text),
          },
        ),
        if (counter != null)
          // Its own node, so screen readers can reach the count.
          Semantics(
            container: true,
            child: Text(
              counter,
              style: style?.copyWith(
                color: disabled ? color : (counterColor ?? color),
              ),
            ),
          ),
      ],
    );
  }
}
