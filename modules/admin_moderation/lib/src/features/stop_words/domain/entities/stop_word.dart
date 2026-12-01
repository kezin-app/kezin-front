import 'package:equatable/equatable.dart';

/// The language of a stop word; the list covers KZ, RU and EN (BRQ-04 S5
/// step 1).
enum StopWordLanguage { kk, ru, en }

/// What a match does (BRQ-04 S5 steps 2-3): a clear match refuses
/// publication citing P19, an ambiguous match sends the event to human
/// review.
enum StopWordSeverity { clear, ambiguous }

/// What the list is sorted by; the server's sort keys `term`, `added_at` and
/// `updated_at`.
enum StopWordSortKey { term, addedAt, updatedAt }

/// One term of the stop-word list used to screen events before publication
/// (BRQ-04 R11).
class StopWord extends Equatable {
  const StopWord({
    required this.stopWordId,
    required this.term,
    required this.language,
    required this.severity,
    required this.addedByName,
    required this.addedAt,
    this.updatedByName,
    this.updatedAt,
  });

  final String stopWordId;
  final String term;
  final StopWordLanguage language;
  final StopWordSeverity severity;
  final String addedByName;
  final DateTime addedAt;
  final String? updatedByName;
  final DateTime? updatedAt;

  @override
  List<Object?> get props => [
    stopWordId,
    term,
    language,
    severity,
    addedByName,
    addedAt,
    updatedByName,
    updatedAt,
  ];
}

/// One page of the list, with what the signed-in role may do.
class StopWordPage extends Equatable {
  const StopWordPage({
    required this.items,
    required this.page,
    required this.totalPages,
    required this.totalItems,
    this.canEdit = false,
  });

  final List<StopWord> items;

  /// 1-based.
  final int page;
  final int totalPages;
  final int totalItems;

  /// False for Support, who reads the list only (BRQ-13 4.2).
  final bool canEdit;

  StopWordPage withCanEdit({required bool canEdit}) => StopWordPage(
    items: items,
    page: page,
    totalPages: totalPages,
    totalItems: totalItems,
    canEdit: canEdit,
  );

  @override
  List<Object?> get props => [items, page, totalPages, totalItems, canEdit];
}

/// A term to add.
class StopWordCreateRequest extends Equatable {
  const StopWordCreateRequest({
    required this.term,
    required this.language,
    required this.severity,
  });

  final String term;
  final StopWordLanguage language;
  final StopWordSeverity severity;

  @override
  List<Object?> get props => [term, language, severity];
}

/// A change of the term or its severity; the language of a term is fixed.
/// The reason is optional and goes to the audit trail.
class StopWordUpdateRequest extends Equatable {
  const StopWordUpdateRequest({
    required this.stopWordId,
    this.term,
    this.severity,
    this.reason,
  });

  final String stopWordId;
  final String? term;
  final StopWordSeverity? severity;
  final String? reason;

  @override
  List<Object?> get props => [stopWordId, term, severity, reason];
}

/// The removal of a term from screening, with its reason.
class StopWordArchiveRequest extends Equatable {
  const StopWordArchiveRequest({
    required this.stopWordId,
    required this.reason,
  });

  final String stopWordId;
  final String reason;

  @override
  List<Object?> get props => [stopWordId, reason];
}

/// The limits of the stop-word operations (`AdminReportStopWord*Request`,
/// `AdminReportReasonRequest`).
abstract final class StopWordRules {
  static const termMinLength = 1;
  static const termMaxLength = 100;
  static const reasonMinLength = 5;
  static const reasonMaxLength = 1000;
  static const pageSize = 20;
}
