import 'package:admin_api/admin_api.dart' as api;
import 'package:admin_moderation/src/features/stop_words/domain/entities/stop_word.dart';

extension StopWordLanguageWireX on StopWordLanguage {
  api.AdminReportStopWordLanguage toApi() => switch (this) {
    StopWordLanguage.kk => api.AdminReportStopWordLanguage.kk,
    StopWordLanguage.ru => api.AdminReportStopWordLanguage.ru,
    StopWordLanguage.en => api.AdminReportStopWordLanguage.en,
  };
}

extension StopWordSeverityWireX on StopWordSeverity {
  api.AdminReportStopWordSeverity toApi() => switch (this) {
    StopWordSeverity.clear => api.AdminReportStopWordSeverity.clear,
    StopWordSeverity.ambiguous => api.AdminReportStopWordSeverity.ambiguous,
  };
}

extension StopWordSortKeyWireX on StopWordSortKey {
  /// The server's sort key.
  String get wire => switch (this) {
    StopWordSortKey.term => 'term',
    StopWordSortKey.addedAt => 'added_at',
    StopWordSortKey.updatedAt => 'updated_at',
  };
}

extension StopWordMapper on api.AdminReportStopWord {
  StopWord toEntity() => StopWord(
    stopWordId: stopWordId,
    term: term,
    language: switch (language) {
      api.AdminReportStopWordLanguage.kk => StopWordLanguage.kk,
      api.AdminReportStopWordLanguage.ru => StopWordLanguage.ru,
      api.AdminReportStopWordLanguage.en => StopWordLanguage.en,
    },
    severity: switch (severity) {
      api.AdminReportStopWordSeverity.clear => StopWordSeverity.clear,
      api.AdminReportStopWordSeverity.ambiguous => StopWordSeverity.ambiguous,
    },
    addedByName: addedBy.displayName,
    addedAt: addedAt,
    updatedByName: updatedBy?.displayName,
    updatedAt: updatedAt,
  );
}

extension StopWordPageMapper on api.AdminReportStopWordPageResponse {
  StopWordPage toEntity() => StopWordPage(
    items: [for (final item in items) item.toEntity()],
    page: pagination.page,
    totalPages: pagination.totalPages < 1 ? 1 : pagination.totalPages,
    totalItems: pagination.totalItems,
  );
}
