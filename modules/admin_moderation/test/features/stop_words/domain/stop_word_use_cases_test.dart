import 'package:admin_api/admin_api.dart' show AdminApiFailure;
import 'package:admin_moderation/src/features/stop_words/domain/entities/stop_word.dart';
import 'package:admin_moderation/src/features/stop_words/domain/repositories/stop_word_repository.dart';
import 'package:admin_moderation/src/features/stop_words/domain/usecases/archive_stop_word_use_case.dart';
import 'package:admin_moderation/src/features/stop_words/domain/usecases/create_stop_word_use_case.dart';
import 'package:admin_moderation/src/features/stop_words/domain/usecases/list_stop_words_use_case.dart';
import 'package:admin_moderation/src/features/stop_words/domain/usecases/update_stop_word_use_case.dart';
import 'package:core/core.dart';
import 'package:dartz/dartz.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:shared/admin_navigation.dart';

import '../../../helpers/stop_word_fixtures.dart';

class _MockWords extends Mock implements StopWordRepository {}

class _MockSession extends Mock implements AdminStaffSessionContract {}

AdminCurrentStaff _staff(AdminStaffRole role) => AdminCurrentStaff(
  userId: 'staff-1',
  email: 'm@example.test',
  displayName: 'M',
  role: role,
);

String? _code(Either<Failure, Object?> result) => result.fold(
  (failure) => failure is AdminApiFailure ? failure.errorCode : null,
  (_) => null,
);

void main() {
  late _MockWords words;
  late _MockSession session;

  setUpAll(() {
    registerFallbackValue(StopWordSortKey.term);
    registerFallbackValue(StopWordLanguage.en);
    registerFallbackValue(StopWordSeverity.clear);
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
    words = _MockWords();
    session = _MockSession();
    when(
      () => session.currentStaff,
    ).thenReturn(_staff(AdminStaffRole.moderator));
    when(() => words.create(any())).thenAnswer((_) async => Right(stopWord()));
    when(() => words.update(any())).thenAnswer((_) async => Right(stopWord()));
    when(() => words.archive(any())).thenAnswer((_) async => Right(stopWord()));
  });

  group('ListStopWordsUseCase', () {
    setUp(() {
      when(
        () => words.list(
          page: any(named: 'page'),
          sortKey: any(named: 'sortKey'),
          ascending: any(named: 'ascending'),
          language: any(named: 'language'),
          severity: any(named: 'severity'),
        ),
      ).thenAnswer((_) async => Right(stopWordPage([stopWord()])));
    });

    test('Support may read but not edit', () async {
      when(
        () => session.currentStaff,
      ).thenReturn(_staff(AdminStaffRole.support));

      final result = await ListStopWordsUseCase(words, session)(
        const ListStopWordsParams(),
      );

      expect(result.fold((_) => null, (p) => p.canEdit), isFalse);
    });

    test(
      'a moderator may edit, and the sort and filters are passed on',
      () async {
        final result = await ListStopWordsUseCase(words, session)(
          const ListStopWordsParams(
            page: 0,
            sortKey: StopWordSortKey.addedAt,
            ascending: false,
            language: StopWordLanguage.kk,
            severity: StopWordSeverity.ambiguous,
          ),
        );

        expect(result.fold((_) => null, (p) => p.canEdit), isTrue);
        verify(
          () => words.list(
            page: 1,
            sortKey: StopWordSortKey.addedAt,
            ascending: false,
            language: StopWordLanguage.kk,
            severity: StopWordSeverity.ambiguous,
          ),
        ).called(1);
      },
    );
  });

  group('CreateStopWordUseCase', () {
    CreateStopWordUseCase make() => CreateStopWordUseCase(words, session);

    test('trims the term and sends it', () async {
      await make()(
        const StopWordCreateRequest(
          term: '  escort  ',
          language: StopWordLanguage.en,
          severity: StopWordSeverity.ambiguous,
        ),
      );

      final sent =
          verify(() => words.create(captureAny())).captured.single
              as StopWordCreateRequest;
      expect(sent.term, 'escort');
      expect(sent.severity, StopWordSeverity.ambiguous);
    });

    test('an empty or too long term is refused before any request', () async {
      for (final term in ['   ', 'x' * 101]) {
        final result = await make()(
          StopWordCreateRequest(
            term: term,
            language: StopWordLanguage.en,
            severity: StopWordSeverity.clear,
          ),
        );
        expect(_code(result), 'VALIDATION_ERROR');
      }
      verifyNever(() => words.create(any()));
    });

    test('Support and nobody signed in make no request', () async {
      when(
        () => session.currentStaff,
      ).thenReturn(_staff(AdminStaffRole.support));
      const request = StopWordCreateRequest(
        term: 'escort',
        language: StopWordLanguage.en,
        severity: StopWordSeverity.clear,
      );
      expect(_code(await make()(request)), 'FORBIDDEN');

      when(() => session.currentStaff).thenReturn(null);
      expect((await make()(request)).isLeft(), isTrue);
      verifyNever(() => words.create(any()));
    });

    test('passes the duplicate error of the server on', () async {
      when(() => words.create(any())).thenAnswer(
        (_) async => const Left(
          AdminApiFailure(
            source: 'test',
            statusCode: 409,
            errorCode: 'ADMIN_REPORT_STOP_WORD_DUPLICATE',
          ),
        ),
      );
      final result = await make()(
        const StopWordCreateRequest(
          term: 'escort',
          language: StopWordLanguage.en,
          severity: StopWordSeverity.clear,
        ),
      );
      expect(_code(result), 'ADMIN_REPORT_STOP_WORD_DUPLICATE');
    });
  });

  group('UpdateStopWordUseCase', () {
    UpdateStopWordUseCase make() => UpdateStopWordUseCase(words, session);

    test('sends only what changed and drops a blank reason', () async {
      await make()(
        const StopWordUpdateRequest(
          stopWordId: 'stop-word-1',
          severity: StopWordSeverity.ambiguous,
          reason: '   ',
        ),
      );

      final sent =
          verify(() => words.update(captureAny())).captured.single
              as StopWordUpdateRequest;
      expect(sent.term, isNull);
      expect(sent.severity, StopWordSeverity.ambiguous);
      expect(sent.reason, isNull);
    });

    test('keeps a reason of 5 to 1000 characters, trimmed', () async {
      await make()(
        const StopWordUpdateRequest(
          stopWordId: 'stop-word-1',
          term: ' escorts ',
          reason: '  Matched a bakery.  ',
        ),
      );

      final sent =
          verify(() => words.update(captureAny())).captured.single
              as StopWordUpdateRequest;
      expect(sent.term, 'escorts');
      expect(sent.reason, 'Matched a bakery.');
    });

    test(
      'nothing to change, a bad term or a short reason is refused',
      () async {
        for (final request in [
          const StopWordUpdateRequest(stopWordId: 'x'),
          const StopWordUpdateRequest(stopWordId: 'x', term: ' '),
          const StopWordUpdateRequest(stopWordId: 'x', term: 'a', reason: 'no'),
          StopWordUpdateRequest(stopWordId: 'x', term: 'a', reason: 'y' * 1001),
        ]) {
          expect(_code(await make()(request)), 'VALIDATION_ERROR');
        }
        verifyNever(() => words.update(any()));
      },
    );

    test('Support makes no request', () async {
      when(
        () => session.currentStaff,
      ).thenReturn(_staff(AdminStaffRole.support));
      final result = await make()(
        const StopWordUpdateRequest(stopWordId: 'x', term: 'a'),
      );
      expect(_code(result), 'FORBIDDEN');
      verifyNever(() => words.update(any()));
    });
  });

  group('ArchiveStopWordUseCase', () {
    ArchiveStopWordUseCase make() => ArchiveStopWordUseCase(words, session);

    test('sends the trimmed reason', () async {
      await make()(
        const StopWordArchiveRequest(
          stopWordId: 'stop-word-1',
          reason: '  Matched a bakery.  ',
        ),
      );

      final sent =
          verify(() => words.archive(captureAny())).captured.single
              as StopWordArchiveRequest;
      expect(sent.reason, 'Matched a bakery.');
    });

    test('a missing reason is refused before any request', () async {
      for (final reason in ['', '  no ', 'y' * 1001]) {
        final result = await make()(
          StopWordArchiveRequest(stopWordId: 'x', reason: reason),
        );
        expect(_code(result), 'VALIDATION_ERROR');
      }
      verifyNever(() => words.archive(any()));
    });

    test('Support makes no request', () async {
      when(
        () => session.currentStaff,
      ).thenReturn(_staff(AdminStaffRole.support));
      final result = await make()(
        const StopWordArchiveRequest(
          stopWordId: 'x',
          reason: 'Matched a bakery.',
        ),
      );
      expect(_code(result), 'FORBIDDEN');
      verifyNever(() => words.archive(any()));
    });
  });
}
