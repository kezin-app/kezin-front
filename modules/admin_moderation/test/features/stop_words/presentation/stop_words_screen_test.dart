import 'package:admin_api/admin_api.dart' show AdminApiFailure;
import 'package:admin_moderation/admin_moderation.dart';
import 'package:admin_moderation/src/features/stop_words/domain/entities/stop_word.dart';
import 'package:admin_moderation/src/features/stop_words/domain/usecases/archive_stop_word_use_case.dart';
import 'package:admin_moderation/src/features/stop_words/domain/usecases/create_stop_word_use_case.dart';
import 'package:admin_moderation/src/features/stop_words/domain/usecases/list_stop_words_use_case.dart';
import 'package:admin_moderation/src/features/stop_words/domain/usecases/update_stop_word_use_case.dart';
import 'package:admin_moderation/src/features/stop_words/presentation/blocs/stop_word_archive/stop_word_archive_bloc.dart';
import 'package:admin_moderation/src/features/stop_words/presentation/blocs/stop_word_create/stop_word_create_bloc.dart';
import 'package:admin_moderation/src/features/stop_words/presentation/blocs/stop_word_update/stop_word_update_bloc.dart';
import 'package:admin_moderation/src/features/stop_words/presentation/blocs/stop_words/stop_words_bloc.dart';
import 'package:admin_moderation/src/features/stop_words/presentation/widgets/stop_words_view.dart';
import 'package:core/core.dart';
import 'package:dartz/dartz.dart';
import 'package:design_system/design_system.dart';
import 'package:design_system/ui_desktop.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:mocktail/mocktail.dart';
import 'package:shared/shared.dart';
import 'package:shared/ui_desktop.dart';

import '../../../helpers/accessibility.dart';
import '../../../helpers/queue_fixtures.dart';
import '../../../helpers/queue_ui_harness.dart';
import '../../../helpers/stop_word_fixtures.dart';

class _MockList extends Mock implements ListStopWordsUseCase {}

class _MockCreate extends Mock implements CreateStopWordUseCase {}

class _MockUpdate extends Mock implements UpdateStopWordUseCase {}

class _MockArchive extends Mock implements ArchiveStopWordUseCase {}

Future<void> _settle(WidgetTester tester) async {
  for (var i = 0; i < 8; i++) {
    await tester.pump(const Duration(milliseconds: 100));
  }
}

AdminApiFailure _failure(int status, String code) => AdminApiFailure(
  source: 'test',
  statusCode: status,
  errorCode: code,
  details: FailureDetails(statusCode: status),
);

void main() {
  late _MockList list;
  late _MockCreate create;
  late _MockUpdate update;
  late _MockArchive archive;

  setUpAll(() {
    registerFallbackValue(const ListStopWordsParams());
    registerFallbackValue(
      const StopWordCreateRequest(
        term: 'x',
        language: StopWordLanguage.en,
        severity: StopWordSeverity.clear,
      ),
    );
    registerFallbackValue(const StopWordUpdateRequest(stopWordId: 'x'));
    registerFallbackValue(
      const StopWordArchiveRequest(stopWordId: 'x', reason: 'x'),
    );
  });

  setUp(() {
    list = _MockList();
    create = _MockCreate();
    update = _MockUpdate();
    archive = _MockArchive();
    when(() => list(any())).thenAnswer(
      (_) async => Right(
        stopWordPage([
          stopWord(),
          stopWord(
            id: 'stop-word-2',
            term: 'знакомства',
            language: StopWordLanguage.ru,
            severity: StopWordSeverity.ambiguous,
            updatedBy: 'Moderator',
          ),
        ]),
      ),
    );
  });

  Future<void> pump(
    WidgetTester tester, {
    Size size = const Size(2200, 1200),
    Locale locale = const Locale('en'),
  }) async {
    tester.view.physicalSize = size;
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    final words = StopWordsBloc(list, now: () => fixtureNow)
      ..add(const StopWordsStartedEvent());
    addTearDown(words.close);
    final created = StopWordCreateBloc(create);
    addTearDown(created.close);
    final updated = StopWordUpdateBloc(update);
    addTearDown(updated.close);
    final archived = StopWordArchiveBloc(archive);
    addTearDown(archived.close);
    await tester.pumpWidget(
      MaterialApp(
        theme: KezinTheme.light(),
        locale: locale,
        localizationsDelegates: const [
          ...GlobalMaterialLocalizations.delegates,
          AdminModerationLocalizations.delegate,
          DesignSystemLocalizations.delegate,
          SharedLocalizations.delegate,
        ],
        supportedLocales: AdminModerationLocalizations.supportedLocales,
        home: Scaffold(
          body: MultiBlocProvider(
            providers: [
              BlocProvider.value(value: words),
              BlocProvider.value(value: created),
              BlocProvider.value(value: updated),
              BlocProvider.value(value: archived),
            ],
            child: const StopWordsView(),
          ),
        ),
      ),
    );
    await _settle(tester);
  }

  Finder dialogButton(String label) => find.descendant(
    of: find.byType(KezinDialog<bool>),
    matching: find.widgetWithText(KezinButton, label),
  );

  Finder dialogFields() => find.descendant(
    of: find.byType(KezinDialog<bool>),
    matching: find.byType(EditableText),
  );

  Future<void> tapButton(WidgetTester tester, String label) async {
    await tester.tap(find.widgetWithText(KezinButton, label).first);
    await _settle(tester);
  }

  for (final locale in AdminModerationLocalizations.supportedLocales) {
    testWidgets('the table fits 1280 with a row menu in $locale', (
      tester,
    ) async {
      final l10n = lookupAdminModerationLocalizations(locale);
      // The content area of the 1280 page with the sidebar open.
      await pump(tester, size: const Size(952, 900), locale: locale);

      final scrollables = find.descendant(
        of: find.byWidgetPredicate((widget) => widget is KezinTable),
        matching: find.byWidgetPredicate(
          (widget) =>
              widget is Scrollable &&
              widget.axisDirection == AxisDirection.right,
        ),
      );
      for (final state in tester.stateList<ScrollableState>(scrollables)) {
        expect(state.position.maxScrollExtent, 0);
      }
      await tester.tap(
        find.byWidgetPredicate(
          (widget) =>
              widget is KezinIconButton &&
              widget.semanticLabel ==
                  l10n.stopWordActionsSemantics('знакомства'),
        ),
      );
      await _settle(tester);
      expect(find.text(l10n.stopWordEdit), findsOneWidget);
      await tester.tap(find.text(l10n.stopWordRemove));
      await _settle(tester);

      expect(find.byType(KezinDialog<bool>), findsOneWidget);
    });
  }

  testWidgets('a wide table keeps the two row buttons', (tester) async {
    await pump(tester, size: const Size(1112, 900));

    expect(find.byType(KezinTableRowMenu), findsNothing);
  });

  testWidgets('meets the WCAG 2.2 AA guidelines', (tester) async {
    await pump(tester);

    await expectMeetsWcagAa(tester);
  });

  testWidgets('lists the terms with language, severity and dates', (
    tester,
  ) async {
    await pump(tester);

    expect(find.text('Stop words'), findsWidgets);
    expect(find.text('escort'), findsOneWidget);
    expect(find.text('знакомства'), findsOneWidget);
    expect(find.text('English'), findsWidgets);
    expect(find.text('Russian'), findsWidgets);
    expect(find.text('Clear'), findsWidgets);
    expect(find.text('Ambiguous'), findsWidgets);
    expect(find.text('Oct 28, 2026, Admin'), findsWidgets);
    expect(find.text('Nov 25, 2026, Moderator'), findsOneWidget);
  });

  testWidgets('the screen says what a clear and an ambiguous match do', (
    tester,
  ) async {
    await pump(tester);

    expect(
      find.textContaining('refuses publication citing rule P19'),
      findsOneWidget,
    );
    expect(find.textContaining('sends the event to review'), findsOneWidget);
  });

  testWidgets('sorting by term and by date asks the list in that order', (
    tester,
  ) async {
    await pump(tester);

    await tester.tap(find.text('Term'));
    await _settle(tester);
    await tester.tap(find.text('Added'));
    await _settle(tester);
    await tester.tap(find.text('Added'));
    await _settle(tester);
    await tester.tap(find.text('Updated'));
    await _settle(tester);

    final params = verify(() => list(captureAny())).captured
        .cast<ListStopWordsParams>();
    // Start, "Term" again (reversed), "Added" (newest first), "Added" again
    // (reversed), "Updated" (newest first).
    expect(
      [for (final p in params) (p.sortKey, p.ascending)],
      [
        (StopWordSortKey.term, true),
        (StopWordSortKey.term, false),
        (StopWordSortKey.addedAt, false),
        (StopWordSortKey.addedAt, true),
        (StopWordSortKey.updatedAt, false),
      ],
    );
  });

  testWidgets('the language and severity filters narrow the list', (
    tester,
  ) async {
    await pump(tester);

    await chooseFilter(tester, 'Language', 'Kazakh');
    await chooseFilter(tester, 'Severity', 'Clear');

    final params = verify(() => list(captureAny())).captured
        .cast<ListStopWordsParams>();
    expect(params.last.language, StopWordLanguage.kk);
    expect(params.last.severity, StopWordSeverity.clear);
    expect(params.last.page, 1);
  });

  testWidgets('add sends the term, language and severity and reloads', (
    tester,
  ) async {
    when(() => create(any())).thenAnswer((_) async => Right(stopWord()));
    await pump(tester);

    await tapButton(tester, 'Add a term');
    expect(find.text('Add a stop word'), findsOneWidget);
    await tester.enterText(dialogFields().first, '  hookup  ');
    await tester.tap(
      find.descendant(
        of: find.byType(KezinDialog<bool>),
        matching: find.text('Ambiguous'),
      ),
    );
    await _settle(tester);
    await tester.tap(dialogButton('Add'));
    await _settle(tester);

    final request =
        verify(() => create(captureAny())).captured.single
            as StopWordCreateRequest;
    expect(request.term, '  hookup  ');
    expect(request.language, StopWordLanguage.ru);
    expect(request.severity, StopWordSeverity.ambiguous);
    expect(find.byType(KezinDialog<bool>), findsNothing);
    expect(find.text('Stop word added.'), findsOneWidget);
    // The list is read again after the change.
    verify(() => list(any())).called(2);
  });

  testWidgets('an empty term is refused with no request', (tester) async {
    await pump(tester);

    await tapButton(tester, 'Add a term');
    await tester.tap(dialogButton('Add'));
    await _settle(tester);

    verifyNever(() => create(any()));
    expect(find.text('Write a term of 1 to 100 characters.'), findsOneWidget);
    expect(find.byType(KezinDialog<bool>), findsOneWidget);
  });

  testWidgets('a duplicate shows its message and keeps the dialog open', (
    tester,
  ) async {
    when(() => create(any())).thenAnswer(
      (_) async => Left(_failure(409, 'ADMIN_REPORT_STOP_WORD_DUPLICATE')),
    );
    await pump(tester);

    await tapButton(tester, 'Add a term');
    await tester.enterText(dialogFields().first, 'escort');
    await tester.tap(dialogButton('Add'));
    await _settle(tester);

    expect(find.byType(KezinDialog<bool>), findsOneWidget);
    expect(
      find.text('This term is already on the list for this language.'),
      findsOneWidget,
    );
  });

  testWidgets('cancel closes the add dialog with no request', (tester) async {
    await pump(tester);

    await tapButton(tester, 'Add a term');
    await tester.tap(dialogButton('Cancel'));
    await _settle(tester);

    verifyNever(() => create(any()));
    expect(find.byType(KezinDialog<bool>), findsNothing);
  });

  testWidgets('edit sends only the changed term and the reason', (
    tester,
  ) async {
    when(() => update(any())).thenAnswer((_) async => Right(stopWord()));
    await pump(tester);

    await tapButton(tester, 'Edit');
    expect(find.text('Edit a stop word'), findsOneWidget);
    await tester.enterText(dialogFields().first, 'escorts');
    await tester.enterText(dialogFields().last, 'Matched a bakery.');
    await tester.tap(dialogButton('Save'));
    await _settle(tester);

    final request =
        verify(() => update(captureAny())).captured.single
            as StopWordUpdateRequest;
    expect(request.stopWordId, 'stop-word-1');
    expect(request.term, 'escorts');
    expect(request.severity, isNull);
    expect(request.reason, 'Matched a bakery.');
    expect(find.text('Stop word saved.'), findsOneWidget);
    verify(() => list(any())).called(2);
  });

  testWidgets('edit can change the severity alone', (tester) async {
    when(() => update(any())).thenAnswer((_) async => Right(stopWord()));
    await pump(tester);

    await tapButton(tester, 'Edit');
    await tester.tap(
      find.descendant(
        of: find.byType(KezinDialog<bool>),
        matching: find.text('Ambiguous'),
      ),
    );
    await _settle(tester);
    await tester.tap(dialogButton('Save'));
    await _settle(tester);

    final request =
        verify(() => update(captureAny())).captured.single
            as StopWordUpdateRequest;
    expect(request.term, isNull);
    expect(request.severity, StopWordSeverity.ambiguous);
  });

  testWidgets('saving an edit that changes nothing sends no request', (
    tester,
  ) async {
    await pump(tester);

    await tapButton(tester, 'Edit');
    await tester.tap(dialogButton('Save'));
    await _settle(tester);

    verifyNever(() => update(any()));
    expect(
      find.text('Change the term or the severity first.'),
      findsOneWidget,
    );
  });

  testWidgets('an edit that collides shows the duplicate message', (
    tester,
  ) async {
    when(() => update(any())).thenAnswer(
      (_) async => Left(_failure(409, 'ADMIN_REPORT_STOP_WORD_DUPLICATE')),
    );
    await pump(tester);

    await tapButton(tester, 'Edit');
    await tester.enterText(dialogFields().first, 'hookup');
    await tester.tap(dialogButton('Save'));
    await _settle(tester);

    expect(find.byType(KezinDialog<bool>), findsOneWidget);
    expect(
      find.text('This term is already on the list for this language.'),
      findsOneWidget,
    );
  });

  testWidgets('a term removed meanwhile closes the edit and reloads', (
    tester,
  ) async {
    when(() => update(any())).thenAnswer(
      (_) async => Left(_failure(409, 'ADMIN_REPORT_STOP_WORD_ARCHIVED')),
    );
    await pump(tester);

    await tapButton(tester, 'Edit');
    await tester.enterText(dialogFields().first, 'escorts');
    await tester.tap(dialogButton('Save'));
    await _settle(tester);

    expect(find.byType(KezinDialog<bool>), findsNothing);
    expect(
      find.text('This term was already removed. The list is reloaded.'),
      findsOneWidget,
    );
    verify(() => list(any())).called(2);
  });

  testWidgets('remove sends the reason and reloads', (tester) async {
    when(() => archive(any())).thenAnswer((_) async => Right(stopWord()));
    await pump(tester);

    await tapButton(tester, 'Remove');
    expect(find.text('Remove from screening'), findsOneWidget);
    expect(find.textContaining('"escort"'), findsOneWidget);
    await tester.enterText(dialogFields().first, 'Matched a bakery.');
    await tester.tap(dialogButton('Remove'));
    await _settle(tester);

    final request =
        verify(() => archive(captureAny())).captured.single
            as StopWordArchiveRequest;
    expect(request.stopWordId, 'stop-word-1');
    expect(request.reason, 'Matched a bakery.');
    expect(find.text('Term removed.'), findsOneWidget);
    verify(() => list(any())).called(2);
  });

  testWidgets('a removal without a reason is refused with no request', (
    tester,
  ) async {
    await pump(tester);

    await tapButton(tester, 'Remove');
    await tester.enterText(dialogFields().first, 'no');
    await tester.tap(dialogButton('Remove'));
    await _settle(tester);

    verifyNever(() => archive(any()));
    expect(
      find.text('Write a reason of 5 to 1000 characters.'),
      findsOneWidget,
    );
  });

  testWidgets('another failure stays in the dialog', (tester) async {
    when(() => archive(any())).thenAnswer(
      (_) async => Left(_failure(500, 'INTERNAL')),
    );
    await pump(tester);

    await tapButton(tester, 'Remove');
    await tester.enterText(dialogFields().first, 'Matched a bakery.');
    await tester.tap(dialogButton('Remove'));
    await _settle(tester);

    expect(find.byType(KezinDialog<bool>), findsOneWidget);
    expect(find.text('The change was not saved'), findsOneWidget);
  });

  testWidgets('Support reads the table and gets no add, edit or remove', (
    tester,
  ) async {
    when(() => list(any())).thenAnswer(
      (_) async => Right(stopWordPage([stopWord()], canEdit: false)),
    );
    await pump(tester);

    expect(find.text('escort'), findsOneWidget);
    expect(find.text('Add a term'), findsNothing);
    expect(find.text('Edit'), findsNothing);
    expect(find.text('Remove'), findsNothing);
  });

  testWidgets('a 403 shows "Not available for your role"', (tester) async {
    when(() => list(any())).thenAnswer(
      (_) async => Left(_failure(403, 'FORBIDDEN')),
    );
    await pump(tester);

    expect(find.byType(AdminNotAvailableState), findsOneWidget);
    expect(find.text('escort'), findsNothing);
  });

  testWidgets('an empty list and a failed read have their own states', (
    tester,
  ) async {
    when(() => list(any())).thenAnswer((_) async => Right(stopWordPage([])));
    await pump(tester);
    expect(find.text('No stop words'), findsOneWidget);
    // No filter is set, so the text does not blame the filters.
    expect(find.text('The list has no terms yet.'), findsOneWidget);
    await chooseFilter(tester, 'Language', 'Kazakh');
    expect(find.text('No term matches these filters.'), findsOneWidget);

    when(() => list(any())).thenAnswer(
      (_) async => Left(_failure(500, 'INTERNAL')),
    );
    await tester.tap(find.text('Refresh'));
    await _settle(tester);
    expect(find.text('Stop words did not load'), findsOneWidget);

    when(() => list(any())).thenAnswer(
      (_) async => Right(stopWordPage([stopWord()])),
    );
    await tester.tap(find.text('Retry'));
    await _settle(tester);
    expect(find.text('escort'), findsOneWidget);
  });
}
