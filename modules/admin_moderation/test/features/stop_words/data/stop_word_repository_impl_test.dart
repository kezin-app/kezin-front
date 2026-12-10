import 'package:admin_api/admin_api.dart';
import 'package:admin_moderation/src/features/stop_words/data/repositories/stop_word_repository_impl.dart';
import 'package:admin_moderation/src/features/stop_words/domain/entities/stop_word.dart';
import 'package:admin_test_support/src/admin_moderation/features/stop_words/data/datasources/fake_stop_word_remote_data_source.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  late StopWordRepositoryImpl repository;

  setUp(() {
    repository = StopWordRepositoryImpl(
      FakeStopWordRemoteDataSource.withClock(DateTime.now, null),
    );
  });

  test(
    'maps a page of the server to terms with language and severity',
    () async {
      final result = await repository.list(
        page: 1,
        sortKey: StopWordSortKey.term,
        ascending: true,
        language: StopWordLanguage.kk,
      );

      final page = result.getOrElse(() => throw StateError('failed'));
      expect(page.items, isNotEmpty);
      expect(
        page.items.every((w) => w.language == StopWordLanguage.kk),
        isTrue,
      );
      expect(page.items.first.addedByName, 'Admin');
      expect(page.totalItems, page.items.length);
    },
  );

  test('creates, edits and removes through the server types', () async {
    final created = (await repository.create(
      const StopWordCreateRequest(
        term: 'sugar',
        language: StopWordLanguage.en,
        severity: StopWordSeverity.ambiguous,
      ),
    )).getOrElse(() => throw StateError('failed'));
    expect(created.severity, StopWordSeverity.ambiguous);

    final updated = (await repository.update(
      StopWordUpdateRequest(
        stopWordId: created.stopWordId,
        severity: StopWordSeverity.clear,
        reason: 'Tightened after review.',
      ),
    )).getOrElse(() => throw StateError('failed'));
    expect(updated.severity, StopWordSeverity.clear);
    expect(updated.updatedByName, isNotNull);

    final removed = await repository.archive(
      StopWordArchiveRequest(
        stopWordId: created.stopWordId,
        reason: 'Matched a bakery.',
      ),
    );
    expect(removed.isRight(), isTrue);
  });

  test('turns an error of the server into an admin failure', () async {
    final result = await repository.create(
      const StopWordCreateRequest(
        term: 'escort',
        language: StopWordLanguage.en,
        severity: StopWordSeverity.clear,
      ),
    );

    expect(
      result.fold((f) => f, (_) => null),
      isA<AdminApiFailure>().having(
        (f) => f.errorCode,
        'errorCode',
        'ADMIN_REPORT_STOP_WORD_DUPLICATE',
      ),
    );
  });
}
