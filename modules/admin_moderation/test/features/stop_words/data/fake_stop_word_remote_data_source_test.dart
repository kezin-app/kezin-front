import 'package:admin_api/admin_api.dart';
import 'package:admin_test_support/src/admin_moderation/features/stop_words/data/datasources/fake_stop_word_remote_data_source.dart';
import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared/admin_navigation.dart';

String? _errorCode(Object? body) {
  if (body is! Map<String, Object?>) return null;
  final details = body['details'];
  return details is Map<String, Object?>
      ? details['error_code'] as String?
      : null;
}

class _Session implements AdminStaffSessionContract {
  @override
  AdminCurrentStaff? get currentStaff => const AdminCurrentStaff(
    userId: 'staff-7',
    email: 'a@example.test',
    displayName: 'Aigerim',
    role: AdminStaffRole.moderator,
  );

  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

void main() {
  final now = DateTime.utc(2026, 11, 27, 10);
  late FakeStopWordRemoteDataSource source;

  setUp(() {
    source = FakeStopWordRemoteDataSource.withClock(() => now, _Session());
  });

  Future<AdminReportStopWordPageResponse> list({
    String sortKey = 'term',
    AdminUsersListAccountDeletionsSortingMethod method =
        AdminUsersListAccountDeletionsSortingMethod.asc,
    AdminReportStopWordLanguage? language,
    AdminReportStopWordSeverity? severity,
    int page = 1,
    int limit = 20,
  }) => source.list(
    pageNumber: page,
    limit: limit,
    sortingMethod: method,
    sortKey: sortKey,
    language: language,
    severity: severity,
  );

  Future<void> expectStatus(Future<Object?> call, int status, String code) =>
      expectLater(
        call,
        throwsA(
          isA<DioException>()
              .having((e) => e.response?.statusCode, 'status', status)
              .having((e) => _errorCode(e.response?.data), 'code', code),
        ),
      );

  AdminReportStopWordCreateRequest create(
    String term, {
    AdminReportStopWordLanguage language = AdminReportStopWordLanguage.en,
  }) => AdminReportStopWordCreateRequest(
    term: term,
    language: language,
    severity: AdminReportStopWordSeverity.clear,
  );

  test('lists the seeded terms in the three languages by term', () async {
    final page = await list();

    expect(page.items, hasLength(8));
    expect(page.items.map((w) => w.language).toSet(), hasLength(3));
    final terms = page.items.map((w) => w.term.toLowerCase()).toList();
    expect(terms, [...terms]..sort());
  });

  test('sorts by term descending and by added date', () async {
    final desc = await list(
      method: AdminUsersListAccountDeletionsSortingMethod.desc,
    );
    final terms = desc.items.map((w) => w.term.toLowerCase()).toList();
    expect(terms, ([...terms]..sort()).reversed.toList());

    final byDate = await list(
      sortKey: 'added_at',
      method: AdminUsersListAccountDeletionsSortingMethod.desc,
    );
    final dates = byDate.items.map((w) => w.addedAt).toList();
    expect(dates, ([...dates]..sort()).reversed.toList());
  });

  test('narrows by language and severity', () async {
    final ru = await list(language: AdminReportStopWordLanguage.ru);
    expect(ru.items.map((w) => w.language).toSet(), {
      AdminReportStopWordLanguage.ru,
    });
    final ambiguous = await list(
      severity: AdminReportStopWordSeverity.ambiguous,
    );
    expect(
      ambiguous.items.every(
        (w) => w.severity == AdminReportStopWordSeverity.ambiguous,
      ),
      isTrue,
    );
  });

  test('an unknown sort key is INVALID_SORT_KEY', () async {
    await expectStatus(list(sortKey: 'nope'), 422, 'INVALID_SORT_KEY');
  });

  test('a new term is listed with who added it', () async {
    final added = await source.create(create('  Sugar  '));

    expect(added.term, 'Sugar');
    expect(added.addedBy.displayName, 'Aigerim');
    expect((await list()).items.map((w) => w.term), contains('Sugar'));
  });

  test('the same term in the same language is a duplicate', () async {
    await expectStatus(
      source.create(create('ESCORT')),
      409,
      'ADMIN_REPORT_STOP_WORD_DUPLICATE',
    );
    // The same text in another language is another term.
    final other = await source.create(
      create('escort', language: AdminReportStopWordLanguage.kk),
    );
    expect(other.language, AdminReportStopWordLanguage.kk);
  });

  test('an empty or too long term is VALIDATION_ERROR', () async {
    await expectStatus(source.create(create('  ')), 422, 'VALIDATION_ERROR');
    await expectStatus(
      source.create(create('x' * 101)),
      422,
      'VALIDATION_ERROR',
    );
  });

  test('an edit changes the term and severity and stamps the editor', () async {
    final saved = await source.update(
      stopWordId: FakeStopWordRemoteDataSource.seededId,
      body: const AdminReportStopWordUpdateRequest(
        term: 'escorts',
        severity: AdminReportStopWordSeverity.ambiguous,
        reason: 'Matched a legitimate text.',
      ),
    );

    expect(saved.term, 'escorts');
    expect(saved.severity, AdminReportStopWordSeverity.ambiguous);
    expect(saved.updatedBy?.displayName, 'Aigerim');
    expect(saved.updatedAt, now);
  });

  test(
    'an edit that collides, is empty or has a short reason is refused',
    () async {
      await expectStatus(
        source.update(
          stopWordId: FakeStopWordRemoteDataSource.seededId,
          body: const AdminReportStopWordUpdateRequest(term: 'hookup'),
        ),
        409,
        'ADMIN_REPORT_STOP_WORD_DUPLICATE',
      );
      await expectStatus(
        source.update(
          stopWordId: FakeStopWordRemoteDataSource.seededId,
          body: const AdminReportStopWordUpdateRequest(),
        ),
        422,
        'VALIDATION_ERROR',
      );
      await expectStatus(
        source.update(
          stopWordId: FakeStopWordRemoteDataSource.seededId,
          body: const AdminReportStopWordUpdateRequest(
            term: 'x',
            reason: 'no',
          ),
        ),
        422,
        'VALIDATION_ERROR',
      );
      await expectStatus(
        source.update(
          stopWordId: 'missing',
          body: const AdminReportStopWordUpdateRequest(term: 'x'),
        ),
        404,
        'ADMIN_REPORT_STOP_WORD_NOT_FOUND',
      );
    },
  );

  test(
    'a removed term leaves the list and cannot be removed or edited',
    () async {
      final archived = await source.archive(
        stopWordId: FakeStopWordRemoteDataSource.seededId,
        body: const AdminReportReasonRequest(reason: 'Matched a bakery.'),
      );

      expect(archived.state, AdminReportStopWordState.archived);
      expect(archived.archivedAt, now);
      final page = await list();
      expect(
        page.items.map((w) => w.stopWordId),
        isNot(contains('stop-word-1')),
      );
      await expectStatus(
        source.archive(
          stopWordId: FakeStopWordRemoteDataSource.seededId,
          body: const AdminReportReasonRequest(reason: 'Matched a bakery.'),
        ),
        409,
        'ADMIN_REPORT_STOP_WORD_ARCHIVED',
      );
      await expectStatus(
        source.update(
          stopWordId: FakeStopWordRemoteDataSource.seededId,
          body: const AdminReportStopWordUpdateRequest(term: 'x'),
        ),
        409,
        'ADMIN_REPORT_STOP_WORD_ARCHIVED',
      );
      // The term can be added again once it is removed.
      final again = await source.create(create('escort'));
      expect(again.state, AdminReportStopWordState.active);
    },
  );

  test('a removal needs a reason of 5 to 1000 characters', () async {
    await expectStatus(
      source.archive(
        stopWordId: FakeStopWordRemoteDataSource.seededId,
        body: const AdminReportReasonRequest(reason: 'no'),
      ),
      422,
      'VALIDATION_ERROR',
    );
  });
}
