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

/// The Profile tab: the own profile (BRQ-02 S1, S2, S3, S7, AC1, AC3) with the
/// settings rows below it until the settings screen takes them over.
@RoutePage()
class UserProfileScreen extends StatefulWidget implements AutoRouteWrapper {
  const UserProfileScreen({super.key});

  @override
  Widget wrappedRoute(BuildContext context) => BlocProvider(
    create: (context) =>
        context.di<OwnProfileBloc>()..add(const OwnProfileEvent.started()),
    child: this,
  );

  @override
  State<UserProfileScreen> createState() => _UserProfileScreenState();
}

class _UserProfileScreenState extends State<UserProfileScreen> {
  final ScrollController _scrollController = ScrollController();

  @override
  void dispose() {
    _scrollController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    void push(PageRouteInfo route) =>
        context.read<CoreNavigationBloc>().add(CoreNavigationEvent.push(route));
    return Scaffold(
      // Re-tapping the Profile tab scrolls back to the top (BRQ-01 R18).
      body: MainTabScrollToTop(
        controller: _scrollController,
        child: KezinRefreshIndicator(
          onRefresh: () => OwnProfileView.refresh(context),
          // The cover and the avatar stay put while the page is pulled, so
          // the spinner opens under them.
          edgeOffset: KezinProfileHeader.pinnedExtent(
            MediaQuery.sizeOf(context).width,
          ),
          displacement: KezinSpacing.spacing4,
          child: CustomScrollView(
            controller: _scrollController,
            physics: const AlwaysScrollableScrollPhysics(),
            slivers: [
              SliverToBoxAdapter(
                child: OwnProfileView(
                  onSettings: () =>
                      push(const UserPreferencesNotificationsRoute()),
                  // Until the profile editor replaces the template edit screen,
                  // which also holds Sign out.
                  onEdit: () => push(const UserProfileEditRoute()),
                ),
              ),
              SliverToBoxAdapter(
                child: KezinListView(
                  groups: [
                    UserPreferencesItemsList(
                      onNotificationsTap: () =>
                          push(const UserPreferencesNotificationsRoute()),
                      onAppearanceTap: () =>
                          push(const UserPreferencesAppearanceRoute()),
                      onLanguageTap: () =>
                          push(const UserPreferencesLocaleRoute()),
                    ),
                    KezinListGroup(
                      rounded: true,
                      children: [
                        KezinSettingsRow(
                          title: context.l10n.profilePreferencesDevices,
                          leadingIcon: KezinIcons.settings,
                          leadingTone: KezinSettingsLeadingTone.secondary,
                          onTap: () => push(const SessionsRoute()),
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
}
