import 'package:client_profile/src/common/presentation/extensions/client_profile_context_x.dart';
import 'package:design_system/design_system.dart';
import 'package:material_ui/material_ui.dart';

/// The support group of the profile screen: FAQ and support, as
/// navigation rows of one `KezinListGroup`.
class AppSupportItemsList extends StatelessWidget {
  const AppSupportItemsList({
    required this.onFAQTap,
    required this.onSupportTap,
    super.key,
  });
  final VoidCallback onFAQTap;
  final VoidCallback onSupportTap;

  @override
  Widget build(BuildContext context) {
    return KezinListGroup(
      fill: context.kezinColors.surfaceContainer,
      rounded: true,
      children: [
        KezinSettingsRow(
          onTap: onFAQTap,
          title: context.l10n.profileSupportFaq,
          leadingIcon: KezinIcons.info,
          leadingTone: KezinSettingsLeadingTone.primary,
        ),
        KezinSettingsRow(
          onTap: onSupportTap,
          title: context.l10n.profileSupportSupport,
          leadingIcon: KezinIcons.chatsOutline,
          leadingTone: KezinSettingsLeadingTone.primary,
        ),
      ],
    );
  }
}
