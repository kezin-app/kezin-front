import 'dart:async';

import 'package:client_events/client_events.dart';
import 'package:client_test_support/client_test_support.dart';
import 'package:core/core.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';

/// The organizer of the events the tests seed.
const organizer = ClientViewer.signedIn();

/// Another signed-in user: not the organizer of the seeded events.
const otherUser = ClientViewer.signedIn(userId: 'user-2');

/// Who can open the organizer's pages, as a test lists them.
const organizerViewers = [organizer, otherUser, ClientViewer.guest];

/// The names of the seeded people (data, not UI text).
const requesterName = 'Aigerim Nurlanovna';
const confirmedName = 'Dana Sadykova';
const unconfirmedName = 'Ruslan Omarov';
const waitlistedName = 'Timur Bekov';

/// The start the release window is open for: 1 hour from now (opens at
/// start - 2 h, BRQ-05 R8).
DateTime inReleaseWindow() =>
    DateTime.now().toUtc().add(const Duration(hours: 1));

/// A start the release window is not open for yet.
DateTime beforeReleaseWindow() =>
    DateTime.now().toUtc().add(const Duration(days: 3));

/// A start that has passed.
DateTime alreadyStarted() =>
    DateTime.now().toUtc().subtract(const Duration(hours: 1));

FakeOrganizerEvents get serverEvents => sl<FakeOrganizerEvents>();

/// Seeds the usual people of an event: a pending request, a confirmed and an
/// unconfirmed participant, and one waitlisted person.
FakeOrganizerEvent seedPeople(
  FakeOrganizerEvent event, {
  bool requests = true,
  bool roster = true,
  bool waitlist = true,
}) {
  if (requests) {
    event.requests.add(FakeOrganizerPerson(id: 'req-1', name: requesterName));
  }
  if (roster) {
    event.roster
      ..add(
        FakeOrganizerPerson(
          id: 'p-1',
          name: confirmedName,
          confirmation: 'confirmed',
        ),
      )
      ..add(FakeOrganizerPerson(id: 'p-2', name: unconfirmedName));
  }
  if (waitlist) {
    event.waitlist.add(FakeOrganizerPerson(id: 'w-1', name: waitlistedName));
  }
  return event;
}

/// Pumps the organizer screen of [eventId] the way the event page opens it:
/// pushed over the app with the event start.
Future<ClientTestRouter> pumpOrganizerScreen(
  WidgetTester tester, {
  required ClientViewer viewer,
  void Function(FakeOrganizerEvents events)? seed,
  String eventId = 'e-1',
  DateTime? startAt,
  Locale locale = const Locale('en'),
  Size size = clientPhoneSize,
  double textScale = 1,
}) async {
  final env = await ClientFakeEnvironment.create(viewer: viewer);
  addTearDown(env.dispose);
  seed?.call(serverEvents);
  final shell = await pumpClientRoutes(
    tester,
    routes: clientEventsOrganizerRoutes,
    path: '/blank',
    locale: locale,
    size: size,
    textScale: textScale,
  );
  unawaited(
    shell.root.push(EventOrganizerRoute(eventId: eventId, startAt: startAt)),
  );
  await settleClient(tester);
  return shell;
}

Future<ClientEventsLocalizations> l10nOf(Locale locale) =>
    ClientEventsLocalizations.delegate.load(locale);
