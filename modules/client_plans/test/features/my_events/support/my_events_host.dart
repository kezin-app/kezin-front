// My events is hosted in an app tab (`apps/client_app`), so the module has no
// route for `MyEventsView`. This is the same composition, test-only: the
// module's public view behind a route the pump can open. "Find an event" is
// recorded in [MyEventsHost.findEventTaps] like the app's tab switch.
import 'package:auto_route/auto_route.dart';
import 'package:client_plans/client_plans.dart';
import 'package:client_test_support/client_test_support.dart';
import 'package:core/core.dart' show sl;
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

const myEventsHostPath = '/my-events-host';
const myEventsOwnerId = 'user-1';

/// How many times "Find an event" was tapped in the current test.
int findEventTaps = 0;

final NamedRouteDef myEventsHostRoute = NamedRouteDef(
  name: 'MyEventsHostRoute',
  path: myEventsHostPath,
  builder: (context, data) => Scaffold(
    body: MyEventsView(
      ownerId: myEventsOwnerId,
      onFindEvent: () => findEventTaps += 1,
    ),
  ),
);

/// The fake servers of this module.
FakePlansRemoteDataSource get fakePlans => sl<FakePlansRemoteDataSource>();
FakeSavedEventsRemoteDataSource get fakeSaved =>
    sl<FakeSavedEventsRemoteDataSource>();

Future<ClientPlansLocalizations> plansL10n(Locale locale) =>
    ClientPlansLocalizations.delegate.load(locale);

/// Pumps My events for the viewer of the fake environment.
Future<ClientTestRouter> pumpMyEvents(
  WidgetTester tester, {
  Locale locale = const Locale('en'),
  Size size = clientPhoneSize,
  double textScale = 1,
}) {
  findEventTaps = 0;
  return pumpClientRoutes(
    tester,
    routes: [myEventsHostRoute],
    path: myEventsHostPath,
    locale: locale,
    size: size,
    textScale: textScale,
  );
}
