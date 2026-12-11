import 'package:client_events/client_events.dart';
import 'package:client_test_support/client_test_support.dart';
import 'package:core/core.dart';
import 'package:design_system/design_system.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart' show SnackBar;
import 'package:shared/shared.dart';

/// Every route list the event page screens need: the page and the sharing
/// screens.
final eventPageRoutes = [
  ...clientEventsPublicRoutes,
  ...clientEventsSharingRoutes,
];

/// The localizations of [locale], for finding texts without hard-coding them.
ClientEventsLocalizations l10nOf(Locale locale) =>
    lookupClientEventsLocalizations(locale);

/// The fake server's events.
FakeEventWorld get eventWorld => sl<FakeEventWorld>();

/// The button of the design system labelled [label].
Finder buttonLabelled(String label) => find.byWidgetPredicate(
  (widget) => widget is KezinButton && widget.label == label,
  description: 'KezinButton "$label"',
);

/// The settings row titled [label] (chat, calendar and the author's actions).
Finder rowLabelled(String label) => find.byWidgetPredicate(
  (widget) => widget is KezinSettingsRow && widget.title == label,
  description: 'KezinSettingsRow "$label"',
);

/// The icon button with the semantic label [label].
Finder iconButtonLabelled(String label) => find.byWidgetPredicate(
  (widget) => widget is KezinIconButton && widget.semanticLabel == label,
  description: 'KezinIconButton "$label"',
);

/// A text of the page: [value] found as a whole text.
Finder textOf(String value) => find.text(value);

/// Opens the screen at [path] on the real routes for [viewer], with the event
/// world seeded by [seed] first (a Published, Open public event `e-1` by
/// default) and [arrange] run before the screen opens (to queue a failure or
/// hold a call).
Future<ClientTestRouter> openScreen(
  WidgetTester tester, {
  required String path,
  required ClientViewer viewer,
  void Function(FakeEventWorld world)? seed,
  void Function()? arrange,
  Locale locale = const Locale('en'),
  Size size = clientPhoneSize,
  double textScale = 1,
}) async {
  final env = await ClientFakeEnvironment.create(viewer: viewer);
  addTearDown(env.dispose);
  (seed ?? (world) => world.seedEvent())(eventWorld);
  arrange?.call();
  return pumpClientRoutes(
    tester,
    routes: eventPageRoutes,
    path: path,
    locale: locale,
    size: size,
    textScale: textScale,
  );
}

/// Opens the event page [eventId] for [viewer]; see [openScreen].
Future<ClientTestRouter> openEventPage(
  WidgetTester tester, {
  required ClientViewer viewer,
  void Function(FakeEventWorld world)? seed,
  void Function()? arrange,
  String eventId = 'e-1',
  Locale locale = const Locale('en'),
  Size size = clientPhoneSize,
  double textScale = 1,
}) => openScreen(
  tester,
  path: ClientEventsPaths.eventPageOf(eventId),
  viewer: viewer,
  seed: seed,
  arrange: arrange,
  locale: locale,
  size: size,
  textScale: textScale,
);

/// The wall-clock time in Almaty (UTC+5) of [moment], as the screens format
/// it.
DateTime almatyWall(DateTime moment) {
  final wall = moment.toUtc().add(const Duration(hours: 5));
  return DateTime(wall.year, wall.month, wall.day, wall.hour, wall.minute);
}

/// Whether a Snackbar is on the screen.
Finder get snackbar => find.byType(SnackBar);

/// Taps [target] and lets the answer reach the screen (timed pumps; a
/// Snackbar or a spinner never lets `pumpAndSettle` finish).
Future<void> tapAndSettle(WidgetTester tester, Finder target) async {
  await tester.ensureVisible(target);
  await tester.pump();
  await tester.tap(target);
  await settleClient(tester);
}

/// The calls that reached the fake of [operation].
int callsOf(String operation) => FakeCallControl.instance.calls(operation);

/// The seeded event [eventId] (the tests seed `e-1`).
FakeEvent seededEvent([String eventId = 'e-1']) =>
    eventWorld.event(eventId) ??
    (throw StateError('Event $eventId not seeded'));
