import 'package:admin_moderation/src/features/stop_words/domain/entities/stop_word.dart';
import 'package:core/core.dart';

abstract interface class StopWordRepository {
  /// `admin_reports_list_stop_words`: active terms, narrowed by [language]
  /// and [severity], sorted by [sortKey].
  FutureEither<StopWordPage> list({
    required int page,
    required StopWordSortKey sortKey,
    required bool ascending,
    StopWordLanguage? language,
    StopWordSeverity? severity,
  });

  /// `admin_reports_create_stop_word`.
  FutureEither<StopWord> create(StopWordCreateRequest request);

  /// `admin_reports_update_stop_word`.
  FutureEither<StopWord> update(StopWordUpdateRequest request);

  /// `admin_reports_archive_stop_word`.
  FutureEither<StopWord> archive(StopWordArchiveRequest request);
}
