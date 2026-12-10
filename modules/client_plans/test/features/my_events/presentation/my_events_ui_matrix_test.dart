// My events, Upcoming and Past (BRQ-08 S1, A3, A4, A10, R1, R2, R7, AC1,
// AC2, AC10, AC12, AC13; BRQ-09 4.2, R3, R8): what each item shows for the
// viewer's relation to the event and the event state, on the real bloc, use
// cases and repository with the server faked. The server decides which items
// are listed and which carry a chat entry (the fake plays those rules); the
// screen must show exactly the status, next action and chat entry of the
// item it is given.
import 'package:client_plans/client_plans.dart';
import 'package:client_test_support/client_test_support.dart';
import 'package:core/core.dart' show sl;
import 'package:design_system/design_system.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared/shared.dart';

import '../support/my_events_host.dart';

const _member = ClientViewer.signedIn();
final _start = DateTime.utc(2030, 6, 12, 14);

/// One item of a list and what the screen must show for it.
enum _Item {
  // Upcoming.
  organizerPublished(upcoming: true, status: _S.organizing, chat: 2),
  organizerStarted(
    upcoming: true,
    status: _S.organizing,
    chat: 0,
    action: _A.scanQr,
  ),
  organizerDraftReturned(upcoming: true, status: _S.draft),
  organizerUnderReview(upcoming: true, status: _S.underReview),
  organizerCancelled(upcoming: true, status: _S.cancelledReason, chat: 1),
  goingUnconfirmed(
    upcoming: true,
    status: _S.going,
    action: _A.confirm,
    chat: 3,
  ),
  confirmed(upcoming: true, status: _S.going, action: _A.showQr, chat: 0),
  goingCancelled(upcoming: true, status: _S.cancelledReason, chat: 0),
  pending(upcoming: true, status: _S.pending),
  waitlisted(upcoming: true, status: _S.waitlistedPosition),
  // Past.
  attended(upcoming: false, status: _S.attended, chat: 0, chatReadOnly: true),
  missed(upcoming: false, status: _S.missed, chat: 0, chatReadOnly: true),
  unrecorded(upcoming: false, status: _S.unrecorded, chat: 0),
  authorRecorded(
    upcoming: false,
    status: _S.authorRecorded,
    chat: 0,
    chatReadOnly: true,
  ),
  authorNotRecorded(
    upcoming: false,
    status: _S.authorNotRecorded,
    chat: 0,
    chatReadOnly: true,
  ),
  authorCheckOffOpen(
    upcoming: false,
    status: _S.author,
    action: _A.checkOff,
    chat: 0,
  ),
  pastCancelled(upcoming: false, status: _S.cancelledReason, chat: 0);

  const _Item({
    required this.upcoming,
    required this.status,
    this.action,
    this.chat,
    this.chatReadOnly = false,
  });

  final bool upcoming;
  final _S status;
  final _A? action;

  /// The unread count of the chat entry; null: no chat entry.
  final int? chat;
  final bool chatReadOnly;

  FakePlanItem get seed => switch (this) {
    organizerPublished => FakePlanItem.of(
      eventId: 'e',
      title: name,
      startAt: _start,
      relation: FakePlanRelation.organizer,
      unread: 2,
    ),
    organizerStarted => FakePlanItem.of(
      eventId: 'e',
      title: name,
      startAt: _start,
      relation: FakePlanRelation.organizer,
      nextAction: 'scan_qr',
    ),
    organizerDraftReturned => FakePlanItem.of(
      eventId: 'e',
      title: name,
      startAt: _start,
      relation: FakePlanRelation.organizer,
      state: 'draft',
    ),
    organizerUnderReview => FakePlanItem.of(
      eventId: 'e',
      title: name,
      startAt: _start,
      relation: FakePlanRelation.organizer,
      state: 'under_review',
    ),
    organizerCancelled => FakePlanItem.of(
      eventId: 'e',
      title: name,
      startAt: _start,
      relation: FakePlanRelation.organizer,
      state: 'cancelled',
      cancellationReason: _reason,
      unread: 1,
    ),
    goingUnconfirmed => FakePlanItem.of(
      eventId: 'e',
      title: name,
      startAt: _start,
      relation: FakePlanRelation.going,
      unread: 3,
    ),
    confirmed => FakePlanItem.of(
      eventId: 'e',
      title: name,
      startAt: _start,
      relation: FakePlanRelation.confirmed,
      nextAction: 'show_qr',
    ),
    goingCancelled => FakePlanItem.of(
      eventId: 'e',
      title: name,
      startAt: _start,
      relation: FakePlanRelation.going,
      state: 'cancelled',
      cancellationReason: _reason,
    ),
    pending => FakePlanItem.of(
      eventId: 'e',
      title: name,
      startAt: _start,
      relation: FakePlanRelation.pending,
    ),
    waitlisted => FakePlanItem.of(
      eventId: 'e',
      title: name,
      startAt: _start,
      relation: FakePlanRelation.waitlisted,
      waitlistPosition: 3,
    ),
    attended => FakePlanItem.of(
      eventId: 'e',
      title: name,
      startAt: _start,
      relation: FakePlanRelation.going,
      state: 'completed',
      participationStatus: 'attended',
      chatReadOnly: true,
    ),
    missed => FakePlanItem.of(
      eventId: 'e',
      title: name,
      startAt: _start,
      relation: FakePlanRelation.going,
      state: 'completed',
      participationStatus: 'missed',
      chatReadOnly: true,
    ),
    unrecorded => FakePlanItem.of(
      eventId: 'e',
      title: name,
      startAt: _start,
      relation: FakePlanRelation.going,
      state: 'completed',
      participationStatus: 'unrecorded',
    ),
    authorRecorded => FakePlanItem.of(
      eventId: 'e',
      title: name,
      startAt: _start,
      relation: FakePlanRelation.organizer,
      state: 'completed',
      organizerCheckOff: 'recorded',
      chatReadOnly: true,
    ),
    authorNotRecorded => FakePlanItem.of(
      eventId: 'e',
      title: name,
      startAt: _start,
      relation: FakePlanRelation.organizer,
      state: 'completed',
      organizerCheckOff: 'not_recorded',
      chatReadOnly: true,
    ),
    authorCheckOffOpen => FakePlanItem.of(
      eventId: 'e',
      title: name,
      startAt: _start,
      relation: FakePlanRelation.organizer,
      state: 'completed',
      organizerCheckOff: 'check_off_open',
      nextAction: 'check_off',
    ),
    pastCancelled => FakePlanItem.of(
      eventId: 'e',
      title: name,
      startAt: _start,
      relation: FakePlanRelation.going,
      state: 'cancelled',
      cancellationReason: _reason,
    ),
  };
}

const _reason = 'The organizer is ill';

/// The status texts of an item.
enum _S {
  going,
  pending,
  waitlistedPosition,
  organizing,
  draft,
  underReview,
  cancelledReason,
  attended,
  missed,
  unrecorded,
  author,
  authorRecorded,
  authorNotRecorded,
}

/// The next actions of an item.
enum _A { confirm, showQr, scanQr, checkOff }

String _statusText(ClientPlansLocalizations l10n, _S status) =>
    switch (status) {
      _S.going => l10n.planStatusGoing,
      _S.pending => l10n.planStatusPending,
      _S.waitlistedPosition => l10n.planStatusWaitlistedPosition(3),
      _S.organizing => l10n.planStatusOrganizing,
      _S.draft => l10n.planStatusDraft,
      _S.underReview => l10n.planStatusUnderReview,
      _S.cancelledReason => l10n.planStatusCancelledWithReason(_reason),
      _S.attended => l10n.planStatusAttended,
      _S.missed => l10n.planStatusMissed,
      _S.unrecorded => l10n.planStatusUnrecorded,
      _S.author => l10n.planStatusAuthor,
      _S.authorRecorded => l10n.planStatusAuthorRecorded,
      _S.authorNotRecorded => l10n.planStatusAuthorNotRecorded,
    };

String _actionText(ClientPlansLocalizations l10n, _A action) =>
    switch (action) {
      _A.confirm => l10n.planActionConfirm,
      _A.showQr => l10n.planActionShowQr,
      _A.scanQr => l10n.planActionScanQr,
      _A.checkOff => l10n.planActionCheckOff,
    };

Finder _button(String label) => find.byWidgetPredicate(
  (widget) => widget is KezinButton && widget.label == label,
);

List<ShownWhen<_Item>> _matrix(ClientPlansLocalizations l10n) => [
  for (final action in _A.values)
    ShownWhen(
      'the "${action.name}" action',
      brq: 'BRQ-08 S1 step 1-2, R2',
      when: {
        for (final item in _Item.values)
          if (item.action == action) item,
      },
      finder: () => _button(_actionText(l10n, action)),
    ),
  ShownWhen(
    'a chat entry',
    brq: 'BRQ-08 S1 step 3-4, A10, AC13; BRQ-09 4.2',
    when: {
      for (final item in _Item.values)
        if (item.chat != null) item,
    },
    finder: () => find.byWidgetPredicate(
      (widget) =>
          widget is KezinButton &&
          (widget.label == l10n.planChatEntry ||
              widget.label.startsWith(l10n.planChatEntryUnread('').trim())),
    ),
  ),
  ShownWhen(
    'the unread count on the chat entry',
    brq: 'BRQ-08 S1 step 3, AC12; BRQ-09 R3, R8 (read-only: no count)',
    when: {
      for (final item in _Item.values)
        if ((item.chat ?? 0) > 0 && !item.chatReadOnly) item,
    },
    finder: () => find.byWidgetPredicate(
      (widget) =>
          widget is KezinButton &&
          widget.label.startsWith(l10n.planChatEntryUnread('').trim()),
    ),
  ),
];

void main() {
  const locales = [Locale('en'), Locale('ru')];

  Future<void> pumpItem(
    WidgetTester tester,
    _Item item,
    Locale locale,
  ) async {
    final env = await ClientFakeEnvironment.create(viewer: _member);
    addTearDown(env.dispose);
    fakePlans.seed(item.upcoming ? 'upcoming' : 'past', [item.seed]);
    await pumpMyEvents(tester, locale: locale);
    if (!item.upcoming) {
      final l10n = await plansL10n(locale);
      await tester.tap(find.text(l10n.planTabPast));
      await settleClient(tester);
    }
  }

  group('who sees what', () {
    for (final locale in locales) {
      for (final item in _Item.values) {
        testWidgets('${item.name} in ${locale.languageCode}', (tester) async {
          await pumpItem(tester, item, locale);
          final l10n = await plansL10n(locale);
          expect(
            find.text(item.name),
            findsOneWidget,
            reason: 'the card of the item',
          );
          // Exactly its own status text, none of the others (BRQ-08 R1, R2).
          for (final status in _S.values) {
            expect(
              find.text(_statusText(l10n, status)),
              status == item.status ? findsOneWidget : findsNothing,
              reason: '${status.name} for ${item.name}',
            );
          }
          expectShownWhen(_matrix(l10n), item);
          final unread = item.chat;
          if (unread != null && unread > 0 && !item.chatReadOnly) {
            expect(
              _button(l10n.planChatEntryUnread('$unread')),
              findsOneWidget,
            );
          }
          if (item.chat != null && (item.chat == 0 || item.chatReadOnly)) {
            expect(_button(l10n.planChatEntry), findsOneWidget);
          }
        });
      }
    }
  });

  group('texts', () {
    testWidgets('no «проверено», «безопасно» or "checked" in any status', (
      tester,
    ) async {
      for (final locale in const [Locale('en'), Locale('ru'), Locale('kk')]) {
        final l10n = await plansL10n(locale);
        for (final status in _S.values) {
          final text = _statusText(l10n, status).toLowerCase();
          expect(text, isNot(contains('проверен')));
          expect(text, isNot(contains('безопасн')));
          expect(text, isNot(contains('checked')));
        }
      }
    });
  });

  group('the list', () {
    testWidgets('upcoming shows an organizer item and a waitlisted one by '
        'start time with the waitlist place (AC1)', (tester) async {
      final env = await ClientFakeEnvironment.create(viewer: _member);
      addTearDown(env.dispose);
      fakePlans.seed('upcoming', [
        FakePlanItem.of(
          eventId: 'a',
          title: 'First',
          startAt: _start,
          relation: FakePlanRelation.going,
        ),
        FakePlanItem.of(
          eventId: 'b',
          title: 'Second',
          startAt: _start.add(const Duration(days: 1)),
          relation: FakePlanRelation.waitlisted,
          waitlistPosition: 4,
        ),
      ]);
      await pumpMyEvents(tester);
      final l10n = await plansL10n(const Locale('en'));
      expect(find.text('First'), findsOneWidget);
      expect(find.text('Second'), findsOneWidget);
      expect(find.text(l10n.planStatusWaitlistedPosition(4)), findsOneWidget);
      expect(
        tester.getTopLeft(find.text('First')).dy,
        lessThan(tester.getTopLeft(find.text('Second')).dy),
      );
    });

    testWidgets('a count above 99 shows as 99+ on the chat entry (R7)', (
      tester,
    ) async {
      final env = await ClientFakeEnvironment.create(viewer: _member);
      addTearDown(env.dispose);
      fakePlans.seed('upcoming', [
        FakePlanItem.of(
          eventId: 'a',
          title: 'Busy chat',
          startAt: _start,
          relation: FakePlanRelation.going,
          unread: 120,
        ),
      ]);
      await pumpMyEvents(tester);
      final l10n = await plansL10n(const Locale('en'));
      expect(_button(l10n.planChatEntryUnread('99+')), findsOneWidget);
    });

    testWidgets('the unread count follows the shared tracker (AC12)', (
      tester,
    ) async {
      final env = await ClientFakeEnvironment.create(viewer: _member);
      addTearDown(env.dispose);
      fakePlans.seed('upcoming', [
        FakePlanItem.of(
          eventId: 'e-1',
          title: 'Tracked',
          startAt: _start,
          relation: FakePlanRelation.going,
          unread: 3,
        ),
      ]);
      await pumpMyEvents(tester);
      final l10n = await plansL10n(const Locale('en'));
      expect(_button(l10n.planChatEntryUnread('3')), findsOneWidget);
      sl<ChatUnreadTracker>().setCount('e-1', 0);
      await tester.pump();
      expect(_button(l10n.planChatEntry), findsOneWidget);
      expect(_button(l10n.planChatEntryUnread('3')), findsNothing);
    });
  });

  group('navigation', () {
    testWidgets('an item opens its event page, the chat entry its chat', (
      tester,
    ) async {
      final env = await ClientFakeEnvironment.create(viewer: _member);
      addTearDown(env.dispose);
      fakePlans.seed('upcoming', [_Item.goingUnconfirmed.seed]);
      final shell = await pumpMyEvents(tester);
      final l10n = await plansL10n(const Locale('en'));
      await tester.tap(_button(l10n.planChatEntryUnread('3')));
      await tester.pump();
      expect(shell.pushedPaths, contains(ClientChatsPaths.chatOf('e')));
      await tester.tap(_button(l10n.planActionConfirm));
      await tester.pump();
      expect(shell.pushedPaths, contains(ClientEventsPaths.eventPageOf('e')));
    });
  });
}
