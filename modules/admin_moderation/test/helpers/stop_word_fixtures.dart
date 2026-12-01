import 'package:admin_moderation/src/features/stop_words/domain/entities/stop_word.dart';

import 'queue_fixtures.dart';

StopWord stopWord({
  String id = 'stop-word-1',
  String term = 'escort',
  StopWordLanguage language = StopWordLanguage.en,
  StopWordSeverity severity = StopWordSeverity.clear,
  String? updatedBy,
}) => StopWord(
  stopWordId: id,
  term: term,
  language: language,
  severity: severity,
  addedByName: 'Admin',
  addedAt: fixtureNow.subtract(const Duration(days: 30)),
  updatedByName: updatedBy,
  updatedAt: updatedBy == null
      ? null
      : fixtureNow.subtract(const Duration(days: 2)),
);

StopWordPage stopWordPage(
  List<StopWord> items, {
  int page = 1,
  int totalPages = 1,
  bool canEdit = true,
}) => StopWordPage(
  items: items,
  page: page,
  totalPages: totalPages,
  totalItems: items.length,
  canEdit: canEdit,
);
