import 'package:admin_events/admin_events.dart';
import 'package:admin_events/src/features/events/domain/entities/event_summary.dart';
import 'package:admin_events/src/features/events/presentation/extensions/event_labels_x.dart';
import 'package:admin_test_support/admin_test_support.dart';
import 'package:admin_test_support/src/admin_events/common/data/fakes/fake_event_seed.dart';
import 'package:admin_test_support/src/admin_events/features/events/data/datasources/fake_event_remote_data_source.dart';
import 'package:design_system/design_system.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared/admin_navigation.dart';
import 'package:shared/ui_desktop.dart';

import '../../../helpers/events_ui_harness.dart';

const _get = FakeEventRemoteDataSource.getOp;

AdminEventsLocalizations _l10n(Locale locale) =>
    lookupAdminEventsLocalizations(locale);

/// One seeded event and what its card must show (BRQ-13 S3, A1, A20, R3).
class _Card {
  const _Card({
    required this.name,
    required this.id,
    required this.state,
    this.hasTab = true,
    this.statusSection = false,
    this.reviewCaseLink = false,
    this.postReviewFlag = false,
    this.alwaysReview = false,
    this.privateAddress = false,
    this.restriction = false,
  });

  final String name;
  final String id;
  final EventLifecycle state;

  /// A20: every event but a cancelled one has the Attendance tab.
  final bool hasTab;

  /// The return, hiding and cancellation section (BRQ-13 S1 step 3).
  final bool statusSection;
  final bool reviewCaseLink;
  final bool postReviewFlag;
  final bool alwaysReview;
  final bool privateAddress;
  final bool restriction;
}

final _cards = <_Card>[
  _Card(
    name: 'published',
    id: FakeEventSeed.upcoming,
    state: EventLifecycle.published,
  ),
  _Card(
    name: 'published and flagged after publication',
    id: FakeEventSeed.flagged,
    state: EventLifecycle.published,
    postReviewFlag: true,
  ),
  _Card(
    name: 'published private',
    id: FakeEventSeed.privateEvent,
    state: EventLifecycle.published,
    privateAddress: true,
  ),
  _Card(
    name: 'in review (always review, case linked)',
    id: FakeEventSeed.inReview,
    state: EventLifecycle.underReview,
    reviewCaseLink: true,
    alwaysReview: true,
  ),
  _Card(
    name: 'in review with a gender restriction',
    id: FakeEventSeed.genderRestricted,
    state: EventLifecycle.underReview,
    restriction: true,
  ),
  _Card(
    name: 'hidden',
    id: FakeEventSeed.hidden,
    state: EventLifecycle.hidden,
    statusSection: true,
  ),
  _Card(
    name: 'cancelled',
    id: FakeEventSeed.cancelled,
    state: EventLifecycle.cancelled,
    hasTab: false,
    statusSection: true,
  ),
  _Card(name: 'draft', id: FakeEventSeed.draft, state: EventLifecycle.draft),
  _Card(
    name: 'ended, not recorded',
    id: FakeEventSeed.notRecorded,
    state: EventLifecycle.completed,
  ),
  _Card(
    name: 'ended, inside the window',
    id: FakeEventSeed.insideWindow,
    state: EventLifecycle.completed,
  ),
  _Card(
    name: 'ended, recorded',
    id: FakeEventSeed.recorded,
    state: EventLifecycle.completed,
  ),
];

/// The staff card of an event (BRQ-13 S3, A1, A20, R3, 4.2): every role
/// reads every state of an event; none has an action that changes it (the
/// card has no moderation action: those are the case's, BRQ-13 S2); a
/// cancelled event has no Attendance tab.
void main() {
  for (final locale in [const Locale('ru'), const Locale('en')]) {
    group('card in ${locale.languageCode}', () {
      for (final card in _cards) {
        // Roles do not change what the card shows: run all four in ru and
        // one reader and one writer in en.
        final roles = locale.languageCode == 'ru'
            ? allRoles
            : const [AdminStaffRole.support, AdminStaffRole.admin];
        for (final role in roles) {
          testWidgets('${role.name} reads the ${card.name} event', (
            tester,
          ) async {
            await pumpEvents(
              tester,
              role: role,
              path: cardPath(card.id),
              locale: locale,
            );
            final l10n = _l10n(locale);
            final everyRole = allRoles.toSet();
            final rules = <ShownWhen<AdminStaffRole>>[
              ShownWhen(
                'the event state label',
                brq: 'BRQ-13 S3, A1',
                when: everyRole,
                finder: () => find.text(card.state.label(l10n)),
              ),
              ShownWhen(
                'the facts section',
                brq: 'BRQ-13 S3, A1, 4.2',
                when: everyRole,
                finder: () => find.text(l10n.eventSectionOverview),
              ),
              ShownWhen(
                'the review routing section',
                brq: 'BRQ-13 R3, A1',
                when: everyRole,
                finder: () => find.text(l10n.eventSectionReview),
              ),
              ShownWhen(
                'the state history',
                brq: 'BRQ-13 S3, A1',
                when: everyRole,
                finder: () => find.text(l10n.eventSectionHistory),
              ),
              ShownWhen(
                'the return, hiding and cancellation section',
                brq: 'BRQ-13 S1 step 3, A1',
                when: card.statusSection ? everyRole : const {},
                finder: () => find.text(l10n.eventSectionStatus),
              ),
              ShownWhen(
                'the Attendance tab',
                brq: 'BRQ-13 A20 (cancelled: no tab), 4.2',
                when: card.hasTab ? everyRole : const {},
                finder: () => find.text(l10n.eventTabAttendance),
              ),
              ShownWhen(
                'the tab bar',
                brq: 'BRQ-13 A20',
                when: card.hasTab ? everyRole : const {},
                finder: () => find.byType(KezinTabs),
              ),
              ShownWhen(
                'the open-the-review-case button',
                brq: 'BRQ-13 S1 step 3',
                when: card.reviewCaseLink ? everyRole : const {},
                finder: () => find.widgetWithText(
                  KezinButton,
                  l10n.eventOpenReviewCase,
                ),
              ),
              ShownWhen(
                'the address of a Private Event (staff only)',
                brq: 'BRQ-04, BRQ-13 S3',
                when: card.privateAddress ? everyRole : const {},
                finder: () => find.text(l10n.eventFactPrivateAddress),
              ),
              ShownWhen(
                'the age and gender restriction',
                brq: 'BRQ-04 R3 (gender restriction goes to review)',
                when: card.restriction ? everyRole : const {},
                finder: () => find.text(l10n.eventFactRestriction),
              ),
              ShownWhen(
                'the Flagged after publication label in the head',
                brq: 'BRQ-13 R3, A1',
                when: card.postReviewFlag ? everyRole : const {},
                finder: () => find.descendant(
                  of: find.byType(KezinStatusLabel),
                  matching: find.text(l10n.eventsFlagPostReview),
                ),
              ),
              ShownWhen(
                'the Always reviewed label in the head',
                brq: 'BRQ-13 R3, A1',
                when: card.alwaysReview ? everyRole : const {},
                finder: () => find.descendant(
                  of: find.byType(KezinStatusLabel),
                  matching: find.text(l10n.eventsFlagAlwaysReview),
                ),
              ),
              ShownWhen(
                'the not-available state',
                brq: 'BRQ-13 4.2 (every role reads the card)',
                when: const {},
                finder: () => find.byType(AdminNotAvailableState),
              ),
            ];
            expectShownWhen(rules, role);
            // R6 and S2: the card changes nothing; its only buttons are
            // navigation and refresh.
            final allowed = {
              l10n.eventRefresh,
              l10n.eventBack,
              l10n.eventOpenOrganizer,
              l10n.eventOpenReviewCase,
              l10n.eventOpenCase,
            };
            for (final element in find.byType(KezinButton).evaluate()) {
              final label = (element.widget as KezinButton).label;
              expect(
                allowed,
                contains(label),
                reason: '"$label" is an action the card must not have',
              );
            }
            expect(FakeCallControl.instance.calls(_get), 1);
            expect(tester.takeException(), isNull);
          });
        }
      }
    });
  }

  group('recording status on the card (BRQ-06 4.6)', () {
    final cases = <String, String Function(AdminEventsLocalizations)>{
      FakeEventSeed.notRecorded: (l10n) => l10n.eventRecordingNotRecorded,
      FakeEventSeed.oneRecord: (l10n) => l10n.eventRecordingRecorded,
      FakeEventSeed.insideWindow: (l10n) => l10n.eventRecordingPending,
    };
    for (final MapEntry(key: id, value: label) in cases.entries) {
      testWidgets('event $id shows its recording status', (tester) async {
        await pumpEvents(
          tester,
          role: AdminStaffRole.moderator,
          path: cardPath(id),
        );
        final l10n = _l10n(const Locale('en'));
        expect(find.text(label(l10n)), findsWidgets);
      });
    }
  });

  group('screen states', () {
    for (final role in allRoles) {
      testWidgets('${role.name}: a 403 shows only the not-available state', (
        tester,
      ) async {
        await pumpEvents(
          tester,
          role: role,
          path: cardPath(FakeEventSeed.upcoming),
          prepare: () => FakeCallControl.instance.failNext(
            _get,
            statusCode: 403,
            errorCode: 'FORBIDDEN',
          ),
        );
        expect(find.byType(AdminNotAvailableState), findsOneWidget);
        expect(find.byType(KezinTabs), findsNothing);
      });
    }

    testWidgets('first load shows the loading indicator only', (tester) async {
      await pumpEvents(
        tester,
        role: AdminStaffRole.admin,
        path: cardPath(FakeEventSeed.upcoming),
        prepare: () => FakeCallControl.instance.hold(_get),
      );
      final l10n = _l10n(const Locale('en'));
      expect(find.byType(KezinProgress), findsOneWidget);
      expect(find.text(l10n.eventSectionOverview), findsNothing);
      FakeCallControl.instance.release(_get);
      await settleAdmin(tester);
      expect(find.text(l10n.eventSectionOverview), findsOneWidget);
    });

    testWidgets('a missing event says so and offers Back', (tester) async {
      await pumpEvents(
        tester,
        role: AdminStaffRole.admin,
        path: cardPath('00000000-0000-4000-8000-0000000000ff'),
      );
      final l10n = _l10n(const Locale('en'));
      expect(find.text(l10n.eventNotFoundTitle), findsOneWidget);
      expect(find.text(l10n.eventBack), findsOneWidget);
    });

    testWidgets('an error shows a retry that loads the card', (tester) async {
      await pumpEvents(
        tester,
        role: AdminStaffRole.admin,
        path: cardPath(FakeEventSeed.upcoming),
        prepare: () => FakeCallControl.instance.failNext(_get),
      );
      final l10n = _l10n(const Locale('en'));
      expect(find.text(l10n.eventsErrorTitle), findsOneWidget);
      await tester.tap(find.text(l10n.eventsRetry));
      await settleAdmin(tester);
      expect(find.text(l10n.eventSectionOverview), findsOneWidget);
    });

    testWidgets('a failed reload keeps the card and tells in a snackbar', (
      tester,
    ) async {
      await pumpEvents(
        tester,
        role: AdminStaffRole.admin,
        path: cardPath(FakeEventSeed.upcoming),
      );
      final l10n = _l10n(const Locale('en'));
      FakeCallControl.instance.failNext(_get);
      await tester.tap(find.widgetWithText(KezinButton, l10n.eventRefresh));
      await settleAdmin(tester);
      expect(snackbarSaying(l10n.eventsError), findsOneWidget);
      expect(find.text(l10n.eventSectionOverview), findsOneWidget);
    });
  });

  group('loading on the button', () {
    for (final failure in <({int statusCode, String errorCode})?>[
      null,
      (statusCode: 500, errorCode: 'INTERNAL_ERROR'),
    ]) {
      testWidgets(
        'Refresh loads on its own button '
        '(${failure == null ? 'success' : 'failure'})',
        (tester) async {
          await pumpEvents(
            tester,
            role: AdminStaffRole.moderator,
            path: cardPath(FakeEventSeed.upcoming),
          );
          final l10n = _l10n(const Locale('en'));
          await expectActionLoadsOnItsButton(
            tester,
            button: find.widgetWithText(KezinButton, l10n.eventRefresh),
            operation: _get,
            failWith: failure,
          );
        },
      );
    }
  });

  group('layout', () {
    for (final locale in uiLocales) {
      for (final card in _cards) {
        testWidgets(
          'the ${card.name} card lays out in ${locale.languageCode}',
          (tester) async {
            await pumpEvents(
              tester,
              role: AdminStaffRole.admin,
              path: cardPath(card.id),
              locale: locale,
            );
            expect(find.byType(KezinTabs).evaluate().isNotEmpty, card.hasTab);
            expect(tester.takeException(), isNull);
          },
        );
      }
    }
  });
}
