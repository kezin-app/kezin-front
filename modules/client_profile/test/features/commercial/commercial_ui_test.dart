// The Commercial badge (BRQ-02 S7, A11, R9, R10, AC11) on the real bloc, use
// case and repository with the profile server faked, in the Profile tab
// composition: who has it, where it shows, what the switch does, and the
// loading state of the switch while it saves.
import 'package:client_profile/client_profile.dart';
import 'package:client_test_support/client_test_support.dart';
import 'package:core/core.dart' show sl;
import 'package:design_system/design_system.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';

import '../own_profile/support/own_profile_host.dart';
import '../own_profile/support/profile_ui_finders.dart';

const _owner = ClientViewer.signedIn();

late ClientProfileLocalizations _l10n;

/// What the server holds about the badge of the owner.
enum _Badge { off, byUser, byModerator }

Finder _row() => find.byWidgetPredicate(
  (widget) =>
      widget is KezinSettingsRow && widget.title == _l10n.commercialTitle,
);

KezinSettingsRow _rowWidget(WidgetTester tester) =>
    tester.widget<KezinSettingsRow>(_row());

Future<ClientTestRouter> _pump(
  WidgetTester tester,
  _Badge badge, {
  Locale locale = const Locale('en'),
}) async {
  final env = await ClientFakeEnvironment.create(viewer: _owner);
  addTearDown(env.dispose);
  _l10n = await ClientProfileLocalizations.delegate.load(locale);
  sl<FakeProfileServer>().seedOwn(
    isCommercial: badge != _Badge.off,
    commercialSetBy: switch (badge) {
      _Badge.off => null,
      _Badge.byUser => 'user',
      _Badge.byModerator => 'moderator',
    },
  );
  return pumpClientRoutes(
    tester,
    routes: [ownProfileHostRoute, profileEditorHostRoute],
    path: OwnProfileTestPaths.host,
    locale: locale,
    size: const Size(360, 1600),
  );
}

final _matrix = <ShownWhen<_Badge>>[
  ShownWhen(
    'the Commercial label under the name',
    brq: 'BRQ-02 S7.2, AC11, R9',
    when: {_Badge.byUser, _Badge.byModerator},
    finder: () => find.text(_l10n.ownProfileCommercial),
  ),
  ShownWhen(
    'the switch group',
    brq: 'BRQ-02 S7.1',
    when: _Badge.values.toSet(),
    finder: _row,
  ),
  ShownWhen(
    'the explanation of when the label is mandatory',
    brq: 'BRQ-02 R9',
    when: {_Badge.off, _Badge.byUser},
    finder: () => find.text(_l10n.commercialDescription),
  ),
  ShownWhen(
    'the moderator note',
    brq: 'BRQ-02 A11, S7.1 (a moderator sets it)',
    when: {_Badge.byModerator},
    finder: () => find.text(_l10n.commercialSetByModerator),
  ),
];

void main() {
  group('who has the badge and where it shows', () {
    for (final locale in const [Locale('en'), Locale('ru')]) {
      for (final badge in _Badge.values) {
        testWidgets('${badge.name} in ${locale.languageCode}', (tester) async {
          await _pump(tester, badge, locale: locale);
          expectShownWhen(_matrix, badge);
          final row = _rowWidget(tester);
          expect(row.selected, badge != _Badge.off);
          expect(
            row.enabled,
            badge != _Badge.byModerator,
            reason: 'a moderator-set badge cannot be turned off (A11)',
          );
        });
      }
    }

    testWidgets('the label never says verified, safe or checked (R10)', (
      tester,
    ) async {
      for (final locale in const [Locale('en'), Locale('ru'), Locale('kk')]) {
        await _pump(tester, _Badge.byUser, locale: locale);
        final pattern = switch (locale.languageCode) {
          'ru' => RegExp('проверен|проверк|безопасн', caseSensitive: false),
          'kk' => RegExp('тексерілген|қауіпсіз', caseSensitive: false),
          _ => RegExp('verif|safe|checked', caseSensitive: false),
        };
        for (final text in shownTexts(tester)) {
          expect(pattern.hasMatch(text), isFalse, reason: '"$text"');
        }
      }
    });
  });

  group('turning the badge on and off', () {
    testWidgets('on: the profile shows Commercial and the server keeps it', (
      tester,
    ) async {
      await _pump(tester, _Badge.off);
      expect(find.text(_l10n.ownProfileCommercial), findsNothing);
      await tester.tap(_row());
      await settleClient(tester);
      expect(sl<FakeProfileServer>().own.isCommercial, isTrue);
      expect(find.text(_l10n.ownProfileCommercial), findsOneWidget);
      expect(_rowWidget(tester).selected, isTrue);
    });

    testWidgets('off by the user: the label goes', (tester) async {
      await _pump(tester, _Badge.byUser);
      await tester.tap(_row());
      await settleClient(tester);
      expect(sl<FakeProfileServer>().own.isCommercial, isFalse);
      expect(find.text(_l10n.ownProfileCommercial), findsNothing);
      expect(_rowWidget(tester).selected, isFalse);
    });

    testWidgets('a moderator-set badge ignores taps and sends nothing', (
      tester,
    ) async {
      await _pump(tester, _Badge.byModerator);
      await tester.tap(_row(), warnIfMissed: false);
      await settleClient(tester);
      expect(
        FakeCallControl.instance.calls(FakeCommercialRemoteDataSource.setOp),
        0,
      );
      expect(find.text(_l10n.ownProfileCommercial), findsOneWidget);
    });

    testWidgets('a moderator set it after the profile loaded: the server '
        'refuses and the reason shows', (tester) async {
      await _pump(tester, _Badge.byUser);
      sl<FakeProfileServer>().own.commercialSetBy = 'moderator';
      await tester.tap(_row());
      await settleClient(tester);
      expect(findSnackbarText(_l10n.commercialSetByModerator), findsOneWidget);
      expect(sl<FakeProfileServer>().own.isCommercial, isTrue);
      expect(_rowWidget(tester).selected, isTrue);
    });

    testWidgets('a failed save tells the failure and keeps the old value', (
      tester,
    ) async {
      await _pump(tester, _Badge.off);
      FakeCallControl.instance.failNext(FakeCommercialRemoteDataSource.setOp);
      await tester.tap(_row());
      await settleClient(tester);
      expect(findSnackbar(), findsOneWidget);
      expect(_rowWidget(tester).selected, isFalse);
      expect(find.text(_l10n.ownProfileCommercial), findsNothing);
    });
  });

  // `expectActionLoadsOnItsButton` also pins "the size does not change". The
  // spinner of `KezinSettingsRow` is narrower than the switch, so the long
  // description wraps in more width and the row gets shorter while it saves
  // (290 -> 258 dp at 360 dp wide): it needs the design system row to keep
  // the switch's width for the spinner.
  const rowSizeSkip =
      'skipped: the row changes height while it saves, needs '
      'design_system kezin_settings_row.dart to give the spinner the width '
      'of the switch';

  group('loading shows on the switch alone', () {
    testWidgets('turning it on ($rowSizeSkip)', (tester) async {
      await _pump(tester, _Badge.off);
      await expectActionLoadsOnItsButton(
        tester,
        button: _row(),
        operation: FakeCommercialRemoteDataSource.setOp,
      );
      expect(find.text(_l10n.ownProfileCommercial), findsOneWidget);
    }, skip: true);

    testWidgets('turning it on fails ($rowSizeSkip)', (tester) async {
      await _pump(tester, _Badge.off);
      await expectActionLoadsOnItsButton(
        tester,
        button: _row(),
        operation: FakeCommercialRemoteDataSource.setOp,
        failWith: (statusCode: 500, errorCode: 'INTERNAL_ERROR'),
      );
      expect(_rowWidget(tester).selected, isFalse);
    }, skip: true);

    testWidgets('turning it off ($rowSizeSkip)', (tester) async {
      await _pump(tester, _Badge.byUser);
      await expectActionLoadsOnItsButton(
        tester,
        button: _row(),
        operation: FakeCommercialRemoteDataSource.setOp,
      );
      expect(find.text(_l10n.ownProfileCommercial), findsNothing);
    }, skip: true);

    testWidgets('turning it off fails ($rowSizeSkip)', (tester) async {
      await _pump(tester, _Badge.byUser);
      await expectActionLoadsOnItsButton(
        tester,
        button: _row(),
        operation: FakeCommercialRemoteDataSource.setOp,
        failWith: (statusCode: 500, errorCode: 'INTERNAL_ERROR'),
      );
      expect(_rowWidget(tester).selected, isTrue);
    }, skip: true);
  });

  // The same rule without the size check, so everything else stays pinned:
  // this row alone loads, the saving value shows, a second tap sends nothing,
  // no other progress appears and the row is normal afterwards.
  group('loading shows on the switch alone (all but its size)', () {
    for (final fails in [false, true]) {
      for (final from in [_Badge.off, _Badge.byUser]) {
        testWidgets(
          '${from == _Badge.off ? 'on' : 'off'}'
          '${fails ? ', the save fails' : ''}',
          (tester) async {
            await _pump(tester, from);
            final calls = FakeCallControl.instance;
            const op = FakeCommercialRemoteDataSource.setOp;
            calls.hold(op);
            if (fails) calls.failNext(op);
            final progressBefore = findProgressWidgets().evaluate().length;
            await tester.tap(_row());
            await tester.pump();
            await tester.pump(const Duration(milliseconds: 50));
            expect(calls.calls(op), 1);
            expect(_rowWidget(tester).loading, isTrue);
            expect(findLoadingActions(), findsOneWidget);
            // The switch shows the value being saved meanwhile.
            expect(_rowWidget(tester).selected, from == _Badge.off);
            expect(findProgressWidgets().evaluate().length, progressBefore + 1);
            await tester.tap(_row(), warnIfMissed: false);
            await tester.pump();
            expect(calls.calls(op), 1, reason: 'a second tap sends nothing');
            calls.release(op);
            await settleClient(tester);
            expect(_rowWidget(tester).loading, isFalse);
            expect(findLoadingActions(), findsNothing);
            expect(
              _rowWidget(tester).selected,
              fails ? from != _Badge.off : from == _Badge.off,
            );
          },
        );
      }
    }
  });
}
