import 'package:admin_users/gen/l10n/admin_users_localizations.dart';
import 'package:admin_users/src/common/presentation/extensions/admin_users_context_x.dart';
import 'package:admin_users/src/features/users/presentation/extensions/admin_user_localization_x.dart';
import 'package:admin_users/src/features/users/presentation/widgets/user_actions.dart';
import 'package:admin_users/src/features/users/presentation/widgets/user_header_card.dart';
import 'package:design_system/design_system.dart';
import 'package:flutter/semantics.dart';
import 'package:flutter/services.dart';
import 'package:intl/intl.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared/shared.dart';

class UserDetailsView extends StatelessWidget {
  const UserDetailsView({
    required this.user,
    required this.profile,
    required this.actionLoading,
    required this.onApproveDeletionRequest,
    required this.onBlockUser,
    required this.onUnblockUser,
    super.key,
  });

  final User user;
  final UserProfile? profile;
  final bool actionLoading;
  final VoidCallback onApproveDeletionRequest;
  final VoidCallback onBlockUser;
  final VoidCallback onUnblockUser;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final dateFormat = DateFormat.yMd(l10n.localeName).add_Hm();
    final profile = this.profile;
    final completedAt = profile?.completedAt;
    final hasActions = user.status != UserStatus.deleted;
    final userCard = KezinListGroup(
      header: l10n.userCardTitle,
      children: [
        KezinSettingsRow(
          title: l10n.userId,
          value: user.id,
          onTap: () => _copy(context, user.id),
          accessory: KezinSettingsAccessory.none,
          valueMaxLines: null,
        ),
        KezinSettingsRow(
          title: l10n.usersColumnEmail,
          value: user.email,
          onTap: () => _copy(context, user.email),
          accessory: KezinSettingsAccessory.none,
          valueMaxLines: null,
        ),
        KezinSettingsRow(
          title: l10n.usersColumnRole,
          value: user.role.localizedName(l10n),
          onTap: () => _copy(context, user.role.localizedName(l10n)),
          accessory: KezinSettingsAccessory.none,
          valueMaxLines: null,
        ),
        KezinSettingsRow(
          title: l10n.usersColumnVerified,
          value: user.isVerified ? l10n.usersYes : l10n.usersNo,
          accessory: KezinSettingsAccessory.none,
          valueMaxLines: null,
        ),
        KezinSettingsRow(
          title: l10n.usersColumnProfileCompleted,
          value: user.isUserDataUploaded ? l10n.usersYes : l10n.usersNo,
          accessory: KezinSettingsAccessory.none,
          valueMaxLines: null,
        ),
        KezinSettingsRow(
          title: l10n.usersColumnCreatedAt,
          value: dateFormat.format(user.createdAt.toLocal()),
          accessory: KezinSettingsAccessory.none,
          valueMaxLines: null,
        ),
      ],
    );
    final profileCard = profile == null
        ? null
        : KezinListGroup(
            header: l10n.userProfileCardTitle,
            children: [
              KezinSettingsRow(
                title: l10n.userProfileFullName,
                value: profile.fullName,
                onTap: () => _copy(context, profile.fullName),
                accessory: KezinSettingsAccessory.none,
                valueMaxLines: null,
              ),
              KezinSettingsRow(
                title: l10n.userProfilePhone,
                value: _phone(profile.phoneNumber, l10n),
                onTap: () => _copy(context, _phone(profile.phoneNumber, l10n)),
                accessory: KezinSettingsAccessory.none,
                valueMaxLines: null,
              ),
              KezinSettingsRow(
                title: l10n.userProfileAvatar,
                value: profile.avatarUrl == null ? l10n.usersNo : l10n.usersYes,
                accessory: KezinSettingsAccessory.none,
                valueMaxLines: null,
              ),
              KezinSettingsRow(
                title: l10n.userProfileCreatedAt,
                value: dateFormat.format(profile.createdAt.toLocal()),
                accessory: KezinSettingsAccessory.none,
                valueMaxLines: null,
              ),
              KezinSettingsRow(
                title: l10n.userProfileUpdatedAt,
                value: dateFormat.format(profile.updatedAt.toLocal()),
                accessory: KezinSettingsAccessory.none,
                valueMaxLines: null,
              ),
              KezinSettingsRow(
                title: l10n.userProfileCompletedAt,
                value: completedAt == null
                    ? l10n.usersNo
                    : dateFormat.format(completedAt.toLocal()),
                accessory: KezinSettingsAccessory.none,
                valueMaxLines: null,
              ),
            ],
          );

    return SelectionArea(
      child: SingleChildScrollView(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            UserHeaderCard(user: user, profile: profile),
            if (hasActions) ...[
              const SizedBox(height: DesignSpacingTokens.md),
              UserActions(
                user: user,
                loading: actionLoading,
                onApproveDeletionRequest: onApproveDeletionRequest,
                onBlockUser: onBlockUser,
                onUnblockUser: onUnblockUser,
              ),
            ],
            const SizedBox(height: DesignSpacingTokens.md),
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Expanded(child: userCard),
                if (profileCard != null) ...[
                  const SizedBox(width: DesignSpacingTokens.md),
                  Expanded(child: profileCard),
                ],
              ],
            ),
          ],
        ),
      ),
    );
  }

  String _phone(
    UserPhoneNumber? phoneNumber,
    AdminUsersLocalizations l10n,
  ) {
    if (phoneNumber == null) {
      return l10n.usersNo;
    }
    return '${phoneNumber.dialCode} ${phoneNumber.number}';
  }

  /// Copies [value] and announces it, in place of the former copy icon.
  Future<void> _copy(BuildContext context, String value) async {
    final view = View.of(context);
    final direction = Directionality.of(context);
    final message = context.l10n.userValueCopied;
    await Clipboard.setData(ClipboardData(text: value));
    await SemanticsService.sendAnnouncement(view, message, direction);
  }
}
