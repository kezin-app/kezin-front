import 'package:auto_route/auto_route.dart';
import 'package:client_app/src/common/client_app_localization_x.dart';
import 'package:client_app/src/common/presentation/widgets/app_support_items_list.dart';
import 'package:client_app/src/common/presentation/widgets/app_version_view.dart';
import 'package:client_app/src/common/presentation/widgets/user_preferences_items_list.dart';
import 'package:client_preferences/client_preferences.dart';
import 'package:client_profile/client_profile.dart';
import 'package:core/core.dart';
import 'package:design_system/design_system.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared/shared.dart';

@RoutePage()
class UserProfileScreen extends StatelessWidget with UiFailureHandlerMixin {
  const UserProfileScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocListener<UserProfileBloc, UserProfileState>(
      listenWhen: (previous, current) =>
          previous.avatarStatus != current.avatarStatus,
      listener: _onAvatarStatusChanged,
      child: Scaffold(
        body: CustomScrollView(
          slivers: [
            BlocBuilder<UserProfileBloc, UserProfileState>(
              builder: (context, state) {
                final profile = state.profile;
                final avatarUrl = profile?.avatarUrl;
                return UserProfileAppBar(
                  fullName: state.profile?.fullName,
                  email: state.user?.email,
                  avatarUrl: state.profile?.avatarUrl,
                  avatarVersion: profile?.updatedAt,
                  avatarLoading: state.avatarStatus.isLoading,
                  avatarLoadingProgress: state.avatarUploadProgress,
                  onShare: () {},
                  onEdit: () => context.read<CoreNavigationBloc>().add(
                    const CoreNavigationEvent.push(UserProfileEditRoute()),
                  ),
                  onViewAvatar: avatarUrl == null || avatarUrl.trim().isEmpty
                      ? null
                      : () => _showAvatar(
                          context,
                          profile?.fullName,
                          avatarUrl,
                          profile?.updatedAt,
                        ),
                  onChangeAvatar: () => _pickAvatar(context),
                  onRemoveAvatar: profile?.avatarUrl == null
                      ? null
                      : () => _confirmRemoveAvatar(context),
                  phoneNumber: profile?.phoneNumber?.displayValue,
                );
              },
            ),

            SliverToBoxAdapter(
              child: KezinListView(
                groups: [
                  UserPreferencesItemsList(
                    onNotificationsTap: () =>
                        context.read<CoreNavigationBloc>().add(
                          const CoreNavigationEvent.push(
                            UserPreferencesNotificationsRoute(),
                          ),
                        ),
                    onAppearanceTap: () =>
                        context.read<CoreNavigationBloc>().add(
                          const CoreNavigationEvent.push(
                            UserPreferencesAppearanceRoute(),
                          ),
                        ),
                    onLanguageTap: () => context.read<CoreNavigationBloc>().add(
                      const CoreNavigationEvent.push(
                        UserPreferencesLocaleRoute(),
                      ),
                    ),
                  ),
                  KezinListGroup(
                    children: [
                      KezinSettingsRow(
                        title: context.l10n.profilePreferencesDevices,
                        leadingIcon: KezinIcons.settings,
                        onTap: () => context.read<CoreNavigationBloc>().add(
                          const CoreNavigationEvent.push(SessionsRoute()),
                        ),
                      ),
                    ],
                  ),
                  AppSupportItemsList(onFAQTap: () {}, onSupportTap: () {}),
                ],
              ),
            ),
            Builder(
              builder: (context) {
                final appInfo = context.select<UserProfileBloc, AppInfo?>(
                  (bloc) => bloc.state.appInfo,
                );
                final showAppBuildDetails = context
                    .select<UserProfileBloc, bool>(
                      (bloc) => bloc.state.showAppBuildDetails,
                    );
                return AppVersionView(
                  version: appInfo?.version,
                  buildNumber: appInfo?.buildNumber,
                  appName: appInfo?.appName,
                  packageName: appInfo?.packageName,
                  showBuildDetails: showAppBuildDetails,
                );
              },
            ),
          ],
        ),
      ),
    );
  }

  Future<void> _onAvatarStatusChanged(
    BuildContext context,
    UserProfileState state,
  ) async {
    switch (state.avatarStatus) {
      case ErrorStateStatus(:final failure):
        await handleFailure(failure, context);
      case SuccessStateStatus():
        final message = state.avatarAction == UserProfileAvatarAction.remove
            ? context.l10n.profileAvatarRemovedSuccessMessage
            : context.l10n.profileAvatarUpdatedSuccessMessage;
        KezinSnackbar.show(
          context,
          message: message,
          tone: KezinSnackbarTone.success,
        );
      default:
        return;
    }

    if (!context.mounted) {
      return;
    }
    context.read<UserProfileBloc>().add(
      const UserProfileEvent.avatarStatusReset(),
    );
  }

  Future<void> _pickAvatar(BuildContext context) async {
    final file = await AppFilePicker.pickFile(
      maxWidth: 1024,
      maxHeight: 1024,
      imageQuality: 85,
    );
    if (file == null || !context.mounted) {
      return;
    }

    context.read<UserProfileBloc>().add(
      UserProfileEvent.avatarUploadRequested(file),
    );
  }

  Future<void> _confirmRemoveAvatar(BuildContext context) async {
    final shouldRemove = await KezinAlert.show<bool>(
      context,
      title: context.l10n.profileAvatarRemoveDialogTitle,
      description: context.l10n.profileAvatarRemoveDialogMessage,
      tone: KezinOverlayTone.error,
      primaryAction: KezinOverlayAction(
        label: context.l10n.profileAvatarActionRemove,
        value: true,
        destructive: true,
      ),
      secondaryAction: KezinOverlayAction(
        label: context.l10n.dismiss,
        value: false,
      ),
    );
    if (shouldRemove != true || !context.mounted) {
      return;
    }
    context.read<UserProfileBloc>().add(
      const UserProfileEvent.avatarRemoveRequested(),
    );
  }

  Future<void> _showAvatar(
    BuildContext context,
    String? fullName,
    String avatarUrl,
    DateTime? avatarVersion,
  ) async {
    // Until Mobile/ImageViewer exists (story 11b), the photo opens in the
    // slot of a bottom sheet.
    await KezinBottomSheet.show<void>(
      context,
      useRootNavigator: true,
      builder: (_) => KezinBottomSheet<void>(
        showClose: true,
        child: switch (resolveMediaImage(
          avatarUrl,
          baseUrl: context.di<CoreAppConfig>().baseUrl,
          version: avatarVersion,
        )) {
          // The photo itself, as large as the sheet allows.
          final image? => Image(
            image: image,
            fit: BoxFit.contain,
            semanticLabel: fullName,
          ),
          null => const SizedBox.shrink(),
        },
      ),
    );
  }
}
