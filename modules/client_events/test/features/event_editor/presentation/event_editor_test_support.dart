import 'dart:async';

import 'package:auto_route/auto_route.dart';
import 'package:client_events/client_events.dart';
import 'package:client_events/src/features/event_editor/domain/entities/draft_photo.dart';
import 'package:client_events/src/features/event_editor/domain/entities/event_draft.dart';
import 'package:client_events/src/features/event_editor/domain/entities/event_draft_options.dart';
import 'package:client_events/src/features/event_editor/domain/repositories/event_draft_repository.dart';
import 'package:client_test_support/client_test_support.dart';
import 'package:core/core.dart';
import 'package:design_system/design_system.dart';
import 'package:flutter/widgets.dart';
import 'package:material_ui/material_ui.dart' show Scaffold;
import 'package:flutter_test/flutter_test.dart';
import 'package:shared/shared.dart';

/// Signed in, active, phone verified, both acknowledgments given.
const member = ClientViewer.signedIn();

/// Another signed-in user: not the organizer of the seeded events.
const stranger = ClientViewer.signedIn(userId: 'user-2');

FakeOrganizerEvents get serverEvents => sl<FakeOrganizerEvents>();

Future<ClientEventsLocalizations> l10nFor(Locale locale) =>
    ClientEventsLocalizations.delegate.load(locale);

/// A Draft that passes every rule, five days ahead of the real clock (the
/// publication checks "in the future" against it).
EventDraft readyDraft({
  DraftVisibility visibility = DraftVisibility.public,
  String title = 'Sunday hike in Kok-Zhailau',
  String description =
      'An easy hike with a picnic on top. Bring water and a warm jacket.',
  int capacity = 8,
  DraftJoinPolicy joinPolicy = DraftJoinPolicy.open,
  DateTime? startAt,
  DateTime? endAt,
  List<DraftPhoto> photos = const [],
  String photosAltText = '',
}) {
  final start =
      startAt ??
      DateTime.now()
          .toUtc()
          .add(const Duration(days: 5))
          .copyWith(
            hour: 8,
            minute: 0,
            second: 0,
            millisecond: 0,
            microsecond: 0,
          );
  return EventDraft(
    visibility: visibility,
    title: title,
    description: description,
    categoryId: 'cat-outdoors',
    startAt: start,
    endAt: endAt ?? start.add(const Duration(hours: 3)),
    location: const DraftLocation(
      address: 'Kok-Zhailau, Almaty',
      placeId: 'place-kz',
      placeName: 'Kok-Zhailau',
      latitude: 43.2,
      longitude: 77,
    ),
    capacity: capacity,
    joinPolicy: joinPolicy,
    languages: const {DraftLanguage.ru},
    photos: photos,
    photosAltText: photosAltText,
  );
}

/// Keeps [draft] on the device for [ownerId], as an earlier session did.
Future<void> keepDraft(EventDraft draft, {String ownerId = 'user-1'}) async {
  await sl<EventDraftRepository>().write(ownerId, draft);
}

/// The Draft kept on the device for [ownerId], or null.
Future<EventDraft?> keptDraft({String ownerId = 'user-1'}) async =>
    (await sl<EventDraftRepository>().read(
      ownerId,
    )).fold((_) => null, (draft) => draft);

const _basePage = PageInfo('EventEditorTestBase', builder: _buildBase);

Widget _buildBase(RouteData<dynamic> _) => const Scaffold(body: SizedBox());

/// The module's routes and a page with a scaffold, which the form is opened
/// over, as the section ⊕ was tapped in: it shows what the form says when it
/// closes (a snackbar belongs to a scaffold).
final List<AutoRoute> editorTestRoutes = [
  ...clientEventsOrganizerRoutes,
  AutoRoute(page: _basePage, path: '/base'),
];

/// Pumps the event form (`/create-event`, create, edit, or duplicate by
/// [query]) through the module's real routes.
Future<ClientTestRouter> pumpEditor(
  WidgetTester tester, {
  required ClientViewer viewer,
  EventDraft? draft,
  String query = '',
  void Function(FakeOrganizerEvents events)? seed,
  Locale locale = const Locale('en'),
  Size size = clientPhoneSize,
  double textScale = 1,
  Future<void> Function()? beforePump,
}) async {
  final env = await ClientFakeEnvironment.create(viewer: viewer);
  addTearDown(env.dispose);
  if (draft != null) await keepDraft(draft, ownerId: viewer.userId ?? '');
  seed?.call(serverEvents);
  await beforePump?.call();
  // The form is opened over a page, as ⊕ opens it over the section it was
  // tapped in, so that closing it goes back (BRQ-04 R16).
  final shell = await pumpClientRoutes(
    tester,
    routes: editorTestRoutes,
    path: '/base',
    locale: locale,
    size: size,
    textScale: textScale,
  );
  bindPublishGate(shell);
  unawaited(shell.root.pushPath('/create-event$query'));
  await settleClient(tester);
  return shell;
}

/// Hands the gate of the pumped shell to the publish use case (which
/// resolves it from the container, as the real app registers it).
void bindPublishGate(ClientTestRouter shell) {
  final gate = sl<BeforeFirstJoinGate>();
  if (gate is ForwardingBeforeFirstJoinGate) {
    gate.target = shell.beforeFirstJoinGate;
  }
}

Finder buttonLabelled(String label) => find.widgetWithText(KezinButton, label);

/// The text field labelled [label]; its editable text takes the input.
Finder fieldLabelled(String label) => find.byWidgetPredicate(
  (widget) =>
      (widget is KezinTextField && widget.label == label) ||
      (widget is KezinTextArea && widget.label == label),
);

/// Scrolls [finder] into the middle of its list: a button at the very edge
/// would sit under the bottom bar, and the tap would miss it.
Future<void> reveal(WidgetTester tester, Finder finder) async {
  final context = tester.element(finder.first);
  await Scrollable.ensureVisible(context, alignment: 0.4);
  await tester.pump();
}

Future<void> typeInto(WidgetTester tester, String label, String text) async {
  final field = fieldLabelled(label);
  await reveal(tester, field);
  await tester.enterText(
    find.descendant(of: field, matching: find.byType(EditableText)),
    text,
  );
  await settleClient(tester);
}

Future<void> tapAndSettle(WidgetTester tester, Finder finder) async {
  await reveal(tester, finder);
  await tester.tap(finder);
  await settleClient(tester);
}
