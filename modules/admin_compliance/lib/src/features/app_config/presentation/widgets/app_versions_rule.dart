import 'package:admin_compliance/src/common/presentation/extensions/admin_compliance_context_x.dart';
import 'package:design_system/design_system.dart';
import 'package:material_ui/material_ui.dart';

/// The rule of the app versions, as plain text above them: raising the
/// minimum makes the update mandatory for older installs (BRQ-01 R15).
class AppVersionsRule extends StatelessWidget {
  const AppVersionsRule({super.key});

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final scheme = context.kezinColors;
    return Align(
      alignment: AlignmentDirectional.centerStart,
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: KezinSize.fieldMaxWidth),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          spacing: KezinSpacing.spacing4,
          children: [
            Text(
              l10n.appVersionsMandatoryTitle,
              style: context.kezinTextEmphasized.bodyMedium.copyWith(
                color: scheme.onSurface,
              ),
            ),
            Text(
              l10n.appVersionsMandatoryMessage,
              style: context.kezinText.bodyMedium?.copyWith(
                color: scheme.onSurfaceVariant,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
