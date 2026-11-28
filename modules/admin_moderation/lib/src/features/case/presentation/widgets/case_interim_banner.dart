import 'package:admin_moderation/src/common/presentation/extensions/admin_moderation_context_x.dart';
import 'package:design_system/design_system.dart';
import 'package:material_ui/material_ui.dart';

/// The flag a triaged S1 case carries until its interim measure exists
/// (BRQ-13 S1 step 4): it comes from the case the server returned, so it
/// stays after "Apply later" and after a reload. [onApply], given to the
/// roles that may act, opens the interim measure.
class CaseInterimBanner extends StatelessWidget {
  const CaseInterimBanner({this.onApply, super.key});

  final VoidCallback? onApply;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return KezinBanner(
      tone: KezinBannerTone.warning,
      title: l10n.caseInterimBannerTitle,
      message: l10n.caseInterimBannerMessage,
      primaryActionLabel: onApply == null ? null : l10n.caseInterimBannerAction,
      onPrimaryAction: onApply,
    );
  }
}
