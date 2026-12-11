import 'package:design_system/design_system.dart';
import 'package:material_ui/material_ui.dart';

/// The head of one part of the app configuration page: its name and, as
/// plain text under it, the rule its values must follow. The page has two
/// parts, so the rules are text and not two more banners.
class AppConfigSectionHeading extends StatelessWidget {
  const AppConfigSectionHeading({
    required this.title,
    required this.ruleTitle,
    required this.ruleMessage,
    super.key,
  });

  final String title;
  final String ruleTitle;
  final String ruleMessage;

  @override
  Widget build(BuildContext context) {
    final scheme = context.kezinColors;
    final text = context.kezinText;
    return Align(
      alignment: AlignmentDirectional.centerStart,
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: KezinSize.fieldMaxWidth),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          spacing: KezinSpacing.spacing4,
          children: [
            Semantics(
              header: true,
              child: Text(
                title,
                style: text.titleLarge?.copyWith(color: scheme.onSurface),
              ),
            ),
            const SizedBox(height: KezinSpacing.spacing4),
            Text(
              ruleTitle,
              style: context.kezinTextEmphasized.bodyMedium.copyWith(
                color: scheme.onSurface,
              ),
            ),
            Text(
              ruleMessage,
              style: text.bodyMedium?.copyWith(color: scheme.onSurfaceVariant),
            ),
          ],
        ),
      ),
    );
  }
}
