import 'package:client_profile/src/common/presentation/extensions/client_profile_context_x.dart';
import 'package:design_system/design_system.dart';
import 'package:material_ui/material_ui.dart';

/// The preferences group of the profile screen: notifications, appearance
/// and language, as navigation rows of one `KezinListGroup`.
class UserPreferencesItemsList extends StatelessWidget {
  const UserPreferencesItemsList({
    required this.onNotificationsTap,
    required this.onAppearanceTap,
    required this.onLanguageTap,
    super.key,
  });
  final VoidCallback onNotificationsTap;
  final VoidCallback onAppearanceTap;
  final VoidCallback onLanguageTap;

  @override
  Widget build(BuildContext context) {
    return KezinListGroup(
      fill: context.kezinColors.surfaceContainer,
      rounded: true,
      children: [
        KezinSettingsRow(
          onTap: onNotificationsTap,
          title: context.l10n.profilePreferencesNotificationsAndSounds,
          leadingIcon: KezinIcons.bell,
          leadingTone: KezinSettingsLeadingTone.primary,
        ),
        KezinSettingsRow(
          onTap: onAppearanceTap,
          title: context.l10n.profilePreferencesAppearance,
          leadingIcon: KezinIcons.visibility,
          leadingTone: KezinSettingsLeadingTone.primary,
        ),
        KezinSettingsRow(
          onTap: onLanguageTap,
          title: context.l10n.profilePreferencesLanguage,
          leadingIcon: KezinIcons.text,
          leadingTone: KezinSettingsLeadingTone.primary,
        ),
      ],
    );
  }
}
