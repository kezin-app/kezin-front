import 'package:auto_route/auto_route.dart';
import 'package:client_app/src/common/client_app_localization_x.dart';
import 'package:client_app/src/common/presentation/widgets/app_version_view.dart';
import 'package:client_preferences/client_preferences.dart';
import 'package:client_profile/client_profile.dart';
import 'package:core/core.dart';
import 'package:design_system/design_system.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared/shared.dart';

/// The Profile tab: the own profile (BRQ-02 S1, S2, S3, S7, S8, AC1, AC3).
/// Everything a person sets up is behind the Settings action on the cover.
@RoutePage()
class UserProfileScreen extends StatefulWidget implements AutoRouteWrapper {
  const UserProfileScreen({super.key});

  @override
  Widget wrappedRoute(BuildContext context) => MultiBlocProvider(
    providers: [
      BlocProvider(
        create: (context) =>
            context.di<OwnProfileBloc>()..add(const OwnProfileEvent.started()),
      ),
      BlocProvider(create: (context) => context.di<ProfilePhotosBloc>()),
      BlocProvider(
        create: (context) =>
            context.di<RequestsSummaryBloc>()
              ..add(const RequestsSummaryEvent.started()),
      ),
    ],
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

  /// The photo of [kind] on the profile now shown (Story 102.4).
  static ProfilePhoto? _photoOf(BuildContext context, PhotoKind kind) {
    final profile = context.read<OwnProfileBloc>().state.profile;
    final image = switch (kind) {
      PhotoKind.avatar => profile?.avatar,
      PhotoKind.cover => profile?.cover,
    };
    return image == null
        ? null
        : ProfilePhoto(
            url: image.url,
            mediaId: image.mediaId,
            altText: image.altText,
          );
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
          // The cover stays put while the page is pulled; the spinner slides
          // out of its bottom edge.
          edgeOffset: KezinProfileHeader.coverExtent(
            MediaQuery.sizeOf(context).width,
          ),
          child: CustomScrollView(
            controller: _scrollController,
            physics: const AlwaysScrollableScrollPhysics(),
            slivers: [
              SliverToBoxAdapter(
                child: ProfilePhotosHost(
                  photoOf: (kind) => _photoOf(context, kind),
                  builder: (context, photos) => OwnProfileView(
                    onSettings: () => push(const SettingsRoute()),
                    onEdit: () => push(const ProfileEditorRoute()),
                    requestsRow: MyRequestsRow(
                      onTap: () => push(const MyRequestsRoute()),
                    ),
                    photos: photos,
                  ),
                ),
              ),
              SliverToBoxAdapter(
                child: _SettingsFallback(
                  onSettings: () => push(const SettingsRoute()),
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

/// The way to Settings (and so to signing out) while there is no profile and
/// no cover with the Settings action: after the profile failed to load.
class _SettingsFallback extends StatelessWidget {
  const _SettingsFallback({required this.onSettings});

  final VoidCallback onSettings;

  @override
  Widget build(BuildContext context) {
    final visible = context.select<OwnProfileBloc, bool>(
      (bloc) => bloc.state.profile == null && bloc.state.failure != null,
    );
    if (!visible) return const SizedBox.shrink();
    return KezinListView(
      groups: [
        KezinListGroup(
          rounded: true,
          children: [
            KezinSettingsRow(
              title: context.l10n.profileSettings,
              leadingIcon: KezinIcons.settings,
              leadingTone: KezinSettingsLeadingTone.primary,
              onTap: onSettings,
            ),
          ],
        ),
      ],
    );
  }
}
