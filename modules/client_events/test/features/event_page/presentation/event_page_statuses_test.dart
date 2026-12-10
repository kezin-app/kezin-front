import 'package:client_events/client_events.dart';
import 'package:client_test_support/client_test_support.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared/shared.dart';

import '../support/event_page_ui_support.dart';

/// The statuses an event page can be opened in (BRQ-04 6, BRQ-05 A7,
/// BRQ-07 A2, BRQ-03 A8): "full" and "started" are derived by the server from
/// the seats and the clock, "returned" is a Draft with the moderator's reason.
enum _Status {
  published,
  full,
  started,
  completed,
  cancelled,
  hidden,
  underReview,
  returned,
}

/// How the viewer relates to the event.
enum _Kind { guest, notMember, pending, waitlisted, going, organizer }

typedef _Case = (_Status, _Kind);

FakeEvent _seed(FakeEventWorld world, _Case value) {
  final (status, kind) = value;
  final relation = switch (kind) {
    _Kind.guest || _Kind.notMember => FakeEventRelation.none,
    _Kind.pending => FakeEventRelation.pending,
    _Kind.waitlisted => FakeEventRelation.waitlisted,
    _Kind.going => FakeEventRelation.going,
    _Kind.organizer => FakeEventRelation.organizer,
  };
  final now = world.now();
  return world.seedEvent(
    relation: relation,
    state: switch (status) {
      _Status.completed => 'completed',
      _Status.cancelled => 'cancelled',
      _Status.hidden => 'hidden',
      _Status.underReview => 'under_review',
      _Status.returned => 'draft',
      _ => 'published',
    },
    startAt: switch (status) {
      _Status.started => now.subtract(const Duration(hours: 1)),
      _Status.completed => now.subtract(const Duration(days: 1)),
      _ => now.add(const Duration(days: 3)),
    },
    // A waitlisted viewer needs a full event.
    full: status == _Status.full || kind == _Kind.waitlisted,
    returnReason: status == _Status.returned
        ? 'Add the exact meeting place'
        : null,
    cancelReasonLabel: status == _Status.cancelled ? 'Bad weather' : null,
  );
}

ClientViewer _viewerOf(_Kind kind) =>
    kind == _Kind.guest ? ClientViewer.guest : const ClientViewer.signedIn();

/// A status the Organizer alone can open: anyone else gets "not found"
/// (BRQ-03 A8, BRQ-07 A2, BR-020).
bool _organizerOnly(_Status status) => const {
  _Status.hidden,
  _Status.underReview,
  _Status.returned,
}.contains(status);

bool _visible(_Case value) =>
    !_organizerOnly(value.$1) || value.$2 == _Kind.organizer;

/// Joining is open: Published, not started, not cancelled or ended.
bool _joinable(_Status status) =>
    status == _Status.published || status == _Status.full;

final _cases = <_Case>[
  for (final status in _Status.values)
    for (final kind in _Kind.values) (status, kind),
];

Set<_Case> _where(bool Function(_Status status, _Kind kind) test) => {
  for (final value in _cases)
    if (test(value.$1, value.$2)) value,
};

/// The matrix of the statuses: a row is present exactly for the listed
/// (status, viewer) pairs. `applies` narrows a row to the pairs the
/// requirements speak about.
List<({ShownWhen<_Case> row, bool Function(_Case value) applies})> _rows(
  ClientEventsLocalizations l10n,
) => [
  (
    row: ShownWhen(
      'Event not found state',
      brq: 'BRQ-03 A8, BRQ-07 A2, BR-020',
      when: {
        for (final value in _cases)
          if (!_visible(value)) value,
      },
      finder: () => find.text(l10n.eventPageNotFoundTitle),
    ),
    applies: (_) => true,
  ),
  (
    row: ShownWhen(
      'Event title',
      brq: 'BRQ-03 A8, BR-020',
      when: {
        for (final value in _cases)
          if (_visible(value)) value,
      },
      finder: () => find.text('Sunday hike to Kok-Zhailau'),
    ),
    applies: (_) => true,
  ),
  (
    row: ShownWhen(
      'Event description',
      brq: 'BRQ-03 A8, BR-020',
      when: {
        for (final value in _cases)
          if (_visible(value)) value,
      },
      finder: () => find.textContaining('An easy hike with a picnic'),
    ),
    applies: (_) => true,
  ),
  (
    row: ShownWhen(
      'Event ended label',
      brq: 'BRQ-07 A2',
      when: _where((status, kind) => status == _Status.completed),
      finder: () => find.text(l10n.eventPageEnded),
    ),
    applies: (_) => true,
  ),
  (
    row: ShownWhen(
      'Cancelled label',
      brq: 'BRQ-07 A2, BRQ-04 S3',
      when: _where((status, kind) => status == _Status.cancelled),
      finder: () => find.text(l10n.eventPageCancelled),
    ),
    applies: (_) => true,
  ),
  (
    row: ShownWhen(
      'Cancellation reason',
      brq: 'BRQ-07 A2',
      when: _where((status, kind) => status == _Status.cancelled),
      finder: () => find.text(l10n.eventPageCancelledReason('Bad weather')),
    ),
    applies: (_) => true,
  ),
  (
    row: ShownWhen(
      'Under review label',
      brq: 'BRQ-07 A2, BRQ-04 S4',
      when: _where(
        (status, kind) =>
            status == _Status.underReview && kind == _Kind.organizer,
      ),
      finder: () => find.text(l10n.eventPageUnderReview),
    ),
    applies: (_) => true,
  ),
  (
    row: ShownWhen(
      'Hidden label',
      brq: 'BR-020, BRQ-04 A16',
      when: _where(
        (status, kind) => status == _Status.hidden && kind == _Kind.organizer,
      ),
      finder: () => find.text(l10n.eventPageHidden),
    ),
    applies: (_) => true,
  ),
  (
    row: ShownWhen(
      'Returned to draft label',
      brq: 'BRQ-04 S4.2',
      when: _where(
        (status, kind) => status == _Status.returned && kind == _Kind.organizer,
      ),
      finder: () => find.text(l10n.eventPageReturnedToDraft),
    ),
    applies: (_) => true,
  ),
  (
    row: ShownWhen(
      'Return reason',
      brq: 'BRQ-04 S4.2',
      when: _where(
        (status, kind) => status == _Status.returned && kind == _Kind.organizer,
      ),
      finder: () => find.text(
        l10n.eventPageReturnReason('Add the exact meeting place'),
      ),
    ),
    applies: (_) => true,
  ),
  (
    row: ShownWhen(
      'Join',
      brq: 'BRQ-05 4.3, S1, A7; BRQ-01 A1',
      when: _where(
        (status, kind) =>
            status == _Status.published &&
            (kind == _Kind.guest || kind == _Kind.notMember),
      ),
      finder: () => buttonLabelled(l10n.eventActionJoin),
    ),
    applies: (_) => true,
  ),
  (
    row: ShownWhen(
      'Join waitlist',
      brq: 'BRQ-05 S3, A7',
      when: _where(
        (status, kind) =>
            status == _Status.full &&
            (kind == _Kind.guest || kind == _Kind.notMember),
      ),
      finder: () => buttonLabelled(l10n.eventActionJoinWaitlist),
    ),
    applies: (_) => true,
  ),
  (
    row: ShownWhen(
      'Cancel request',
      brq: 'BRQ-05 S2 step 3, A7',
      when: _where(
        (status, kind) => _joinable(status) && kind == _Kind.pending,
      ),
      finder: () => buttonLabelled(l10n.eventActionCancelRequest),
    ),
    applies: _visible,
  ),
  (
    row: ShownWhen(
      'Leave waitlist',
      brq: 'BRQ-05 S3, A7',
      when: _where(
        (status, kind) => _joinable(status) && kind == _Kind.waitlisted,
      ),
      finder: () => buttonLabelled(l10n.eventActionLeaveWaitlist),
    ),
    applies: _visible,
  ),
  (
    row: ShownWhen(
      'Leave',
      brq: 'BRQ-05 S5, 4.3, A7',
      when: _where(
        (status, kind) => _joinable(status) && kind == _Kind.going,
      ),
      finder: () => buttonLabelled(l10n.eventActionLeave),
    ),
    applies: _visible,
  ),
  (
    row: ShownWhen(
      'You are going',
      brq: 'BRQ-05 S1',
      when: _where(
        (status, kind) =>
            kind == _Kind.going &&
            (_joinable(status) || status == _Status.started),
      ),
      finder: () => find.text(l10n.eventActionGoing),
    ),
    // A going participant of a completed or cancelled event: the BRQ gives no
    // text for it.
    applies: (value) =>
        value.$2 != _Kind.going ||
        value.$1 != _Status.completed && value.$1 != _Status.cancelled,
  ),
  (
    row: ShownWhen(
      'Chat entry',
      brq: 'BRQ-09 4.3, A1',
      when: _where(
        (status, kind) =>
            (kind == _Kind.going || kind == _Kind.organizer) &&
            !_organizerOnly(status),
      ),
      finder: () => buttonLabelled(l10n.eventPageChatEntry),
    ),
    applies: _visible,
  ),
  (
    row: ShownWhen(
      'Add to calendar',
      brq: 'BRQ-08 S3',
      when: _where(
        (status, kind) =>
            (kind == _Kind.going || kind == _Kind.organizer) &&
            (_joinable(status) || status == _Status.started),
      ),
      finder: () => buttonLabelled(l10n.eventCalendarAdd),
    ),
    applies: _visible,
  ),
  (
    row: ShownWhen(
      "Organizer's Actions",
      brq: 'BRQ-04 S8, R15',
      when: _where(
        (status, kind) =>
            kind == _Kind.organizer &&
            (_joinable(status) || status == _Status.underReview),
      ),
      finder: () => buttonLabelled(l10n.eventActionsButton),
    ),
    // Started, hidden: the BRQ names only Published and Under review.
    applies: (value) =>
        value.$2 != _Kind.organizer ||
        value.$1 != _Status.started && value.$1 != _Status.hidden,
  ),
];

void main() {
  for (final locale in const [Locale('en'), Locale('ru')]) {
    final l10n = l10nOf(locale);
    group('event page statuses (${locale.languageCode})', () {
      for (final value in _cases) {
        testWidgets('${value.$1.name} event, ${value.$2.name}', (tester) async {
          final env = await ClientFakeEnvironment.create(
            viewer: _viewerOf(value.$2),
          );
          addTearDown(env.dispose);
          _seed(eventWorld, value);
          await pumpClientRoutes(
            tester,
            routes: eventPageRoutes,
            path: ClientEventsPaths.eventPageOf('e-1'),
            locale: locale,
          );
          for (final entry in _rows(l10n)) {
            if (entry.applies(value)) expectShownWhen([entry.row], value);
          }
          // The Organizer's attendance summary belongs to client_attendance,
          // whose fakes are not part of this suite.
          expect(
            env.apiRequestsWithoutFake.where(
              (request) => !request.contains('/attendance/'),
            ),
            isEmpty,
          );
        });
      }
    });
  }
}
