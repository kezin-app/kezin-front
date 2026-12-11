import 'dart:io';

import 'package:admin_events/admin_events.dart';
import 'package:admin_events/src/features/events/domain/entities/event_summary.dart';
import 'package:admin_events/src/features/events/presentation/extensions/event_labels_x.dart';
import 'package:admin_test_support/admin_test_support.dart';
import 'package:admin_test_support/src/admin_events/common/data/fakes/fake_event_seed.dart';
import 'package:admin_test_support/src/admin_events/features/events/data/datasources/fake_event_remote_data_source.dart';
import 'package:design_system/design_system.dart';
import 'package:design_system/ui_desktop.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared/admin_navigation.dart';
import 'package:shared/ui_desktop.dart';

import '../../../helpers/accessibility.dart';
import '../../../helpers/events_ui_harness.dart';
import 'attendance_ui_matrix_test.dart' show pumpAttendance;

const _list = FakeEventRemoteDataSource.listOp;

AdminEventsLocalizations _l10n(Locale locale) =>
    lookupAdminEventsLocalizations(locale);

Finder _button(String label) => find.widgetWithText(KezinButton, label);

/// Text and control rules of the events screens (CLAUDE.md rules 4 and
/// Design; BRQ-13 R12, NFR-06): no forbidden words, consents and flags are
/// checkboxes never switches, filters are drafts until Apply, and the
/// screens meet WCAG 2.2 AA.
void main() {
  group('texts', () {
    for (final language in ['en', 'ru', 'kk']) {
      test('the $language texts have none of the forbidden words', () {
        final candidates = [
          File('lib/l10n/admin_events_$language.arb'),
          File('modules/admin_events/lib/l10n/admin_events_$language.arb'),
        ];
        final file = candidates.firstWhere((file) => file.existsSync());
        final text = file.readAsStringSync().toLowerCase();
        for (final word in ['проверено', 'безопасно', 'checked']) {
          expect(text.contains(word), isFalse, reason: word);
        }
      });
    }
  });

  group('filters', () {
    testWidgets(
      'a chosen filter is a draft: nothing is requested before Apply',
      (
        tester,
      ) async {
        await pumpEvents(tester, role: AdminStaffRole.admin, path: listPath);
        final l10n = _l10n(const Locale('en'));
        final before = find.byType(KezinStatusLabel).evaluate().length;
        await tester.tap(_button(l10n.eventsFilters));
        await settleAdmin(tester);
        await tester.tap(
          find.widgetWithText(
            KezinChoiceChip,
            EventLifecycle.draft.label(l10n),
          ),
        );
        await tester.pump();
        expect(FakeCallControl.instance.calls(_list), 1);
        expect(find.byType(KezinStatusLabel).evaluate().length, before);
      },
    );

    testWidgets('the flag filter is a checkbox, never a switch', (
      tester,
    ) async {
      await pumpEvents(tester, role: AdminStaffRole.admin, path: listPath);
      final l10n = _l10n(const Locale('en'));
      await tester.tap(_button(l10n.eventsFilters));
      await settleAdmin(tester);
      expect(find.byType(KezinCheckbox), findsOneWidget);
      expect(find.byType(Switch), findsNothing);
    });

    testWidgets('Apply with the flag filter lists flagged events only', (
      tester,
    ) async {
      await pumpEvents(tester, role: AdminStaffRole.moderator, path: listPath);
      final l10n = _l10n(const Locale('en'));
      await tester.tap(_button(l10n.eventsFilters));
      await settleAdmin(tester);
      await tester.tap(
        find.widgetWithText(KezinCheckbox, l10n.eventsFilterPostReviewFlagged),
      );
      await tester.pump();
      await tester.tap(_button(l10n.eventsFiltersApply));
      await settleAdmin(tester);
      expect(FakeCallControl.instance.calls(_list), 2);
      expect(find.text('Running club 5 km'), findsOneWidget);
      expect(find.text('Board games at the cafe'), findsNothing);
      expect(_button(l10n.eventsFiltersWithCount(1)), findsOneWidget);
    });

    testWidgets('a search over 80 characters is refused with a message', (
      tester,
    ) async {
      await pumpEvents(tester, role: AdminStaffRole.admin, path: listPath);
      final l10n = _l10n(const Locale('en'));
      await tester.enterText(
        find.descendant(
          of: find.byType(KezinSearchBar),
          matching: find.byType(EditableText),
        ),
        'x' * 81,
      );
      await tester.testTextInput.receiveAction(TextInputAction.search);
      await settleAdmin(tester);
      expect(snackbarSaying(l10n.eventsErrorInvalid), findsOneWidget);
      expect(FakeCallControl.instance.calls(_list), 1);
    });
  });

  group('layout', () {
    /// The page width at 1440 with the sidebar open (264) and the margins
    /// of the shell (2 x 32).
    const pageAt1440 = Size(1112, 836);

    void expectNoSidewaysScroll(WidgetTester tester, Finder table) {
      final states = tester.stateList<ScrollableState>(
        find.descendant(of: table, matching: find.byType(Scrollable)),
      );
      final horizontal = [
        for (final state in states)
          if (state.position.axis == Axis.horizontal) state.position,
      ];
      expect(horizontal, isNotEmpty);
      for (final position in horizontal) {
        expect(position.maxScrollExtent, 0);
      }
    }

    for (final locale in uiLocales) {
      testWidgets('the events table fits 1440 in ${locale.languageCode}', (
        tester,
      ) async {
        await pumpEvents(
          tester,
          role: AdminStaffRole.admin,
          path: listPath,
          locale: locale,
        );
        tester.view.physicalSize = pageAt1440;
        await settleAdmin(tester);
        expectNoSidewaysScroll(tester, find.byType(KezinTable<EventSummary>));
        expect(tester.takeException(), isNull);
      });

      testWidgets('the attendance table fits 1440 in ${locale.languageCode}', (
        tester,
      ) async {
        await pumpAttendance(
          tester,
          role: AdminStaffRole.moderator,
          id: FakeEventSeed.oneRecord,
          locale: locale,
        );
        tester.view.physicalSize = pageAt1440;
        await settleAdmin(tester);
        expectNoSidewaysScroll(
          tester,
          find.byType(KezinTable<KezinAttendanceRow>),
        );
        expect(tester.takeException(), isNull);
      });
    }

    testWidgets('the back action of the card opens the list again', (
      tester,
    ) async {
      await pumpEvents(
        tester,
        role: AdminStaffRole.admin,
        path: listPath,
      );
      await tester.tap(find.text('Weekend meetup 26'));
      await settleAdmin(tester);
      final l10n = _l10n(const Locale('en'));
      expect(find.byType(KezinTabs), findsOneWidget);
      await tester.tap(find.text(l10n.eventBack));
      await settleAdmin(tester);
      expect(find.byType(KezinTabs), findsNothing);
      expect(find.byType(KezinTable<EventSummary>), findsOneWidget);
    });
  });

  testWidgets('closing the filters returns the focus to their button', (
    tester,
  ) async {
    await pumpEvents(tester, role: AdminStaffRole.admin, path: listPath);
    final l10n = _l10n(const Locale('en'));
    await tester.tap(_button(l10n.eventsFilters));
    await settleAdmin(tester);
    expect(find.byType(KezinDesktopFilterPanel), findsOneWidget);
    await tester.sendKeyEvent(LogicalKeyboardKey.escape);
    await settleAdmin(tester);
    expect(find.byType(KezinDesktopFilterPanel), findsNothing);
    final button = tester.widget<KezinButton>(_button(l10n.eventsFilters));
    expect(button.focusNode?.hasFocus, isTrue);
  });

  group('WCAG 2.2 AA', () {
    testWidgets('the lookup', (tester) async {
      await pumpEvents(tester, role: AdminStaffRole.moderator, path: listPath);
      await expectMeetsWcagAa(tester);
    });

    testWidgets('the card', (tester) async {
      await pumpEvents(
        tester,
        role: AdminStaffRole.moderator,
        path: cardPath(FakeEventSeed.inReview),
      );
      await expectMeetsWcagAa(tester);
    });

    testWidgets('the Attendance tab with its row actions', (tester) async {
      await pumpAttendance(
        tester,
        role: AdminStaffRole.moderator,
        id: FakeEventSeed.oneRecord,
      );
      await expectMeetsWcagAa(tester);
    });

    testWidgets('the correction dialog', (tester) async {
      await pumpAttendance(
        tester,
        role: AdminStaffRole.moderator,
        id: FakeEventSeed.oneRecord,
      );
      final l10n = _l10n(const Locale('en'));
      await tester.tap(_button(l10n.attendanceAdd).first);
      await tester.pump(const Duration(milliseconds: 300));
      expect(find.byType(KezinDialog<bool>), findsOneWidget);
      expect(find.byType(Switch), findsNothing);
      await expectMeetsWcagAa(tester);
    });
  });
}
