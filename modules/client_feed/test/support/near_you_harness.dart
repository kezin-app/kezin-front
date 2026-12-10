// A test-only page for the "near you" parts of the location flow: the feed
// does not place them yet (Story 103.9: "nothing is visible in the app until
// the feed uses it"), so they are pumped on a page of their own, with what
// the feed would give them.
import 'package:auto_route/auto_route.dart';
import 'package:client_feed/src/common/location/presentation/blocs/near_you/near_you_bloc.dart';
import 'package:client_feed/src/common/location/presentation/widgets/near_you_prompt_listener.dart';
import 'package:client_feed/src/common/location/presentation/widgets/near_you_settings_banner.dart';
import 'package:client_test_support/client_test_support.dart';
import 'package:core/core.dart';
import 'package:design_system/design_system.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

/// The path the page is pumped at.
const nearYouTestPath = '/near-you';

/// The key of the "near you" entry of the page.
const nearYouEntryKey = Key('near-you-entry');

final PageInfo _page = PageInfo(
  'NearYouTestRoute',
  builder: (_) => BlocProvider(
    create: (_) => sl<NearYouBloc>()..add(const NearYouEvent.started()),
    child: NearYouPromptListener(
      cityId: 'city-almaty',
      createPickerBloc: sl.call,
      child: Scaffold(
        body: Builder(
          builder: (context) => Column(
            children: [
              const NearYouSettingsBanner(),
              KezinButton(
                key: nearYouEntryKey,
                label: 'Near you',
                onPressed: () => context.read<NearYouBloc>().add(
                  const NearYouEvent.tapped(),
                ),
              ),
            ],
          ),
        ),
      ),
    ),
  ),
);

final List<AutoRoute> nearYouTestRoutes = [
  AutoRoute(page: _page, path: nearYouTestPath),
];

/// Pumps the page with the real bloc, use cases and repositories over the
/// fake location platform and the fake districts.
Future<ClientTestRouter> pumpNearYou(
  WidgetTester tester, {
  Locale locale = const Locale('en'),
  Size size = clientPhoneSize,
}) => pumpClientRoutes(
  tester,
  routes: nearYouTestRoutes,
  path: nearYouTestPath,
  locale: locale,
  size: size,
);

/// The state of the page's `NearYouBloc`.
NearYouState nearYouState(WidgetTester tester) =>
    tester.element(find.byKey(nearYouEntryKey)).read<NearYouBloc>().state;

/// The app goes to the background and comes back (the person visited the
/// settings).
Future<void> returnToApp(WidgetTester tester) async {
  [
    AppLifecycleState.inactive,
    AppLifecycleState.hidden,
    AppLifecycleState.paused,
    AppLifecycleState.hidden,
    AppLifecycleState.inactive,
    AppLifecycleState.resumed,
  ].forEach(tester.binding.handleAppLifecycleStateChanged);
  await settleClient(tester);
}
