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
class UserProfileScreen extends StatefulWidget {
  const UserProfileScreen({super.key});

  @override
  State<UserProfileScreen> createState() => _UserProfileScreenState();
}

class _UserProfileScreenState extends State<UserProfileScreen>
    with UiFailureHandlerMixin {
  final ScrollController _scrollController = ScrollController();

  @override
  void dispose() {
    _scrollController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return BlocListener<UserProfileBloc, UserProfileState>(
      listenWhen: (previous, current) =>
          previous.avatarStatus != current.avatarStatus,
      listener: _onAvatarStatusChanged,
      child: Scaffold(
        // Re-tapping the Profile tab scrolls back to the top (BRQ-01 R18).
        body: MainTabScrollToTop(
          controller: _scrollController,
          child: CustomScrollView(
            controller: _scrollController,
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
                      onLanguageTap: () =>
                          context.read<CoreNavigationBloc>().add(
                            const CoreNavigationEvent.push(
                              UserPreferencesLocaleRoute(),
                            ),
                          ),
                    ),
                    KezinListGroup(
                      rounded: true,
                      children: [
                        KezinSettingsRow(
                          title: context.l10n.profilePreferencesDevices,
                          leadingIcon: KezinIcons.settings,
                          leadingTone: KezinSettingsLeadingTone.secondary,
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
    final image = resolveMediaImage(
      avatarUrl,
      baseUrl: Env.api.url,
      version: avatarVersion,
    );
    if (image == null) {
      return;
    }
    await KezinImageViewer.show(
      context,
      // The title names the viewer; the photo needs no second name.
      title: fullName,
      images: [KezinGalleryImage(image: image)],
    );
  }
}
