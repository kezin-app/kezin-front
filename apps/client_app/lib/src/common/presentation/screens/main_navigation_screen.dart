import 'package:auto_route/auto_route.dart';
import 'package:client_app/src/common/presentation/navigation/registration_request.dart';
import 'package:client_app/src/common/presentation/observers/bottom_nav_visibility_observer.dart';
import 'package:client_app/src/common/presentation/widgets/client_main_navigation_bar.dart';
import 'package:client_profile/client_profile.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared/shared.dart';

/// The main shell (BRQ-01 R18): the five-item navigation over the tabs,
/// for guests and users alike. A guest's ⊕ opens sign-in (AC22); a user's
/// ⊕ does nothing until event creation exists (Epic 105). Re-tapping the
/// active tab scrolls its root to the top; a route without
/// `showBottomNav: true` hides the bar. Signing out and creating an
/// account (Story 101.3, D6) land on the Feed.
@RoutePage()
class MainNavigationScreen extends StatefulWidget {
  const MainNavigationScreen({super.key});

  @override
  State<MainNavigationScreen> createState() => _MainNavigationScreenState();
}

class _MainNavigationScreenState extends State<MainNavigationScreen> {
  final ValueNotifier<bool> _bottomNavVisible = ValueNotifier(true);
  final MainTabReselection _reselection = MainTabReselection();

  @override
  void dispose() {
    _bottomNavVisible.dispose();
    _reselection.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => MainTabReselectionScope(
    reselection: _reselection,
    child: AutoTabsRouter(
      navigatorObservers: () => [
        BottomNavVisibilityObserver(onVisibilityChanged: _setBottomNavVisible),
      ],
      builder: (context, child) {
        final tabsRouter = context.tabsRouter;
        return BlocListener<UserBloc, UserState>(
          listenWhen: (previous, current) =>
              previous.user != null && current.user == null,
          listener: (context, state) {
            _bottomNavVisible.value = true;
            tabsRouter.setActiveIndex(ClientMainTab.feed.index);
          },
          child: _FeedOnRegistration(
            tabsRouter: tabsRouter,
            child: Scaffold(
              extendBody: true,
              body: child,
              bottomNavigationBar: ValueListenableBuilder<bool>(
                valueListenable: _bottomNavVisible,
                builder: (context, visible, child) => visible
                    ? ClientMainNavigationBar(
                        selectedTab:
                            ClientMainTab.values[tabsRouter.activeIndex],
                        onTabSelected: (tab) {
                          if (tab.index == tabsRouter.activeIndex) {
                            _reselection.reselect();
                          } else {
                            tabsRouter.setActiveIndex(tab.index);
                          }
                        },
                        onCreate: () => _onCreate(context),
                      )
                    : const SizedBox.shrink(),
              ),
            ),
          ),
        );
      },
    ),
  );

  void _onCreate(BuildContext context) {
    final guest = context.read<UserBloc>().state.user == null;
    if (guest) {
      context.openClientRoute(const SignInRouteContract());
    }
    // A user's ⊕ opens event creation once it exists (Epic 105).
  }

  void _setBottomNavVisible(bool visible) {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted && _bottomNavVisible.value != visible) {
        _bottomNavVisible.value = visible;
      }
    });
  }
}

/// Selects the Feed each time a registration creates an account (Story
/// 101.3, D6; BRQ-01 S5.5).
class _FeedOnRegistration extends StatefulWidget {
  const _FeedOnRegistration({required this.tabsRouter, required this.child});

  final TabsRouter tabsRouter;
  final Widget child;

  @override
  State<_FeedOnRegistration> createState() => _FeedOnRegistrationState();
}

class _FeedOnRegistrationState extends State<_FeedOnRegistration> {
  late final ValueListenable<int> _completions = context
      .read<RegistrationRequest>()
      .completions;

  @override
  void initState() {
    super.initState();
    _completions.addListener(_openFeed);
  }

  @override
  void dispose() {
    _completions.removeListener(_openFeed);
    super.dispose();
  }

  void _openFeed() =>
      widget.tabsRouter.setActiveIndex(ClientMainTab.feed.index);

  @override
  Widget build(BuildContext context) => widget.child;
}
