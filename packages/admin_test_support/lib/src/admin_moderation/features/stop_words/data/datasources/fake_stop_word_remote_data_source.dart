// Test fakes implement data sources that live in another package's src/.
// ignore_for_file: implementation_imports

import 'package:admin_api/admin_api.dart';
import 'package:admin_moderation/src/features/stop_words/data/datasources/stop_word_remote_data_source.dart';
import 'package:admin_test_support/src/admin_api/testing/fake_admin_api_error.dart';
import 'package:admin_test_support/src/testing/fake_call_control.dart';
import 'package:dio/dio.dart';
import 'package:flutter/foundation.dart';
import 'package:shared/admin_navigation.dart';

/// A seeded test double for the stop-word operations until the reports backend
/// serves them. It plays the server: it lists active terms (narrowed by
/// language and severity, sorted by `term`, `added_at` or `updated_at`),
/// refuses a duplicate term of the same language
/// (`ADMIN_REPORT_STOP_WORD_DUPLICATE`), a missing or removed term
/// (`ADMIN_REPORT_STOP_WORD_NOT_FOUND`, `ADMIN_REPORT_STOP_WORD_ARCHIVED`)
/// and out-of-range texts (`VALIDATION_ERROR`), and keeps every change for
/// the session (BRQ-04 S5, R11, A15).
class FakeStopWordRemoteDataSource implements StopWordRemoteDataSource {
  FakeStopWordRemoteDataSource(AdminStaffSessionContract session)
    : this.withClock(
        DateTime.now,
        session,
        delay: const Duration(milliseconds: 300),
      );

  @visibleForTesting
  FakeStopWordRemoteDataSource.withClock(
    this._now,
    this._session, {
    this.delay = Duration.zero,
  }) : _words = _seed(_now().toUtc());

  final DateTime Function() _now;
  final AdminStaffSessionContract? _session;
  final Duration delay;
  List<AdminReportStopWord> _words;
  int _nextId = 100;

  /// The operations a test holds, counts or fails with `FakeCallControl`.
  static const listOp = 'stop_words.list';
  static const createOp = 'stop_words.create';
  static const updateOp = 'stop_words.update';
  static const archiveOp = 'stop_words.archive';

  static const _path = '/v1/admin/reports/stop-words';
  static const _staffFallback = AdminReportStaffRef(
    userId: 'fake-staff-moderator',
    displayName: 'Moderator',
    role: StaffRole.moderator,
  );

  /// The terms a test or the demo can add a second time.
  static const seededTerm = 'escort';
  static const seededId = 'stop-word-1';

  @override
  Future<AdminReportStopWordPageResponse> list({
    required int pageNumber,
    required int limit,
    required AdminUsersListAccountDeletionsSortingMethod sortingMethod,
    required String sortKey,
    AdminReportStopWordLanguage? language,
    AdminReportStopWordSeverity? severity,
  }) async {
    await _wait(listOp);
    if (!const ['term', 'added_at', 'updated_at'].contains(sortKey)) {
      throw _error(422, 'INVALID_SORT_KEY', 'GET');
    }
    final filtered = [
      for (final word in _words)
        if (word.state == AdminReportStopWordState.active &&
            (language == null || word.language == language) &&
            (severity == null || word.severity == severity))
          word,
    ];
    int byDate(DateTime? a, DateTime? b) => switch ((a, b)) {
      (null, null) => 0,
      (null, _) => -1,
      (_, null) => 1,
      (final a?, final b?) => a.compareTo(b),
    };
    filtered.sort((a, b) {
      final order = switch (sortKey) {
        'added_at' => byDate(a.addedAt, b.addedAt),
        'updated_at' => byDate(a.updatedAt, b.updatedAt),
        _ => a.term.toLowerCase().compareTo(b.term.toLowerCase()),
      };
      return sortingMethod == AdminUsersListAccountDeletionsSortingMethod.desc
          ? -order
          : order;
    });
    final pages = filtered.isEmpty ? 1 : (filtered.length / limit).ceil();
    final page = pageNumber.clamp(1, pages);
    final items = filtered.skip((page - 1) * limit).take(limit).toList();
    return AdminReportStopWordPageResponse(
      items: items,
      pagination: PaginationMeta(
        page: page,
        limit: limit,
        totalItems: filtered.length,
        totalPages: pages,
        hasNext: page < pages,
        hasPrevious: page > 1,
      ),
    );
  }

  @override
  Future<AdminReportStopWord> create(
    AdminReportStopWordCreateRequest body,
  ) async {
    await _wait(createOp);
    final term = body.term.trim();
    if (term.isEmpty || term.length > 100) {
      throw _error(422, 'VALIDATION_ERROR', 'POST');
    }
    if (_isDuplicate(term, body.language, exceptId: null)) {
      throw _error(409, 'ADMIN_REPORT_STOP_WORD_DUPLICATE', 'POST');
    }
    final word = AdminReportStopWord(
      stopWordId: 'stop-word-${_nextId++}',
      term: term,
      language: body.language,
      severity: body.severity,
      state: AdminReportStopWordState.active,
      addedBy: _staff(),
      addedAt: _now().toUtc(),
      updatedBy: null,
      updatedAt: null,
      archivedAt: null,
    );
    _words = [..._words, word];
    return word;
  }

  @override
  Future<AdminReportStopWord> update({
    required String stopWordId,
    required AdminReportStopWordUpdateRequest body,
  }) async {
    await _wait(updateOp);
    final index = _indexOf(stopWordId, 'PATCH');
    final word = _words[index];
    if (word.state == AdminReportStopWordState.archived) {
      throw _error(409, 'ADMIN_REPORT_STOP_WORD_ARCHIVED', 'PATCH');
    }
    final term = body.term?.trim();
    final reason = body.reason?.trim();
    if ((term == null && body.severity == null) ||
        (term != null && (term.isEmpty || term.length > 100)) ||
        (reason != null && (reason.length < 5 || reason.length > 1000))) {
      throw _error(422, 'VALIDATION_ERROR', 'PATCH');
    }
    if (term != null &&
        _isDuplicate(term, word.language, exceptId: word.stopWordId)) {
      throw _error(409, 'ADMIN_REPORT_STOP_WORD_DUPLICATE', 'PATCH');
    }
    final saved = AdminReportStopWord(
      stopWordId: word.stopWordId,
      term: term ?? word.term,
      language: word.language,
      severity: body.severity ?? word.severity,
      state: word.state,
      addedBy: word.addedBy,
      addedAt: word.addedAt,
      updatedBy: _staff(),
      updatedAt: _now().toUtc(),
      archivedAt: null,
    );
    _words = [..._words]..[index] = saved;
    return saved;
  }

  @override
  Future<AdminReportStopWord> archive({
    required String stopWordId,
    required AdminReportReasonRequest body,
  }) async {
    await _wait(archiveOp);
    final index = _indexOf(stopWordId, 'POST');
    final word = _words[index];
    if (word.state == AdminReportStopWordState.archived) {
      throw _error(409, 'ADMIN_REPORT_STOP_WORD_ARCHIVED', 'POST');
    }
    final reason = body.reason.trim();
    if (reason.length < 5 || reason.length > 1000) {
      throw _error(422, 'VALIDATION_ERROR', 'POST');
    }
    final now = _now().toUtc();
    final archived = AdminReportStopWord(
      stopWordId: word.stopWordId,
      term: word.term,
      language: word.language,
      severity: word.severity,
      state: AdminReportStopWordState.archived,
      addedBy: word.addedBy,
      addedAt: word.addedAt,
      updatedBy: _staff(),
      updatedAt: now,
      archivedAt: now,
    );
    _words = [..._words]..[index] = archived;
    return archived;
  }

  Future<void> _wait(String operation) async {
    await FakeCallControl.instance.enter(operation);
    if (delay > Duration.zero) await Future<void>.delayed(delay);
  }

  int _indexOf(String id, String method) {
    final index = _words.indexWhere((word) => word.stopWordId == id);
    if (index < 0) {
      throw _error(404, 'ADMIN_REPORT_STOP_WORD_NOT_FOUND', method);
    }
    return index;
  }

  bool _isDuplicate(
    String term,
    AdminReportStopWordLanguage language, {
    required String? exceptId,
  }) => _words.any(
    (word) =>
        word.state == AdminReportStopWordState.active &&
        word.stopWordId != exceptId &&
        word.language == language &&
        word.term.toLowerCase() == term.toLowerCase(),
  );

  AdminReportStaffRef _staff() {
    final staff = _session?.currentStaff;
    if (staff == null) return _staffFallback;
    return AdminReportStaffRef(
      userId: staff.userId,
      displayName: staff.displayName,
      role: switch (staff.role) {
        AdminStaffRole.superAdmin => StaffRole.superAdmin,
        AdminStaffRole.admin => StaffRole.admin,
        AdminStaffRole.moderator => StaffRole.moderator,
        AdminStaffRole.support => StaffRole.support,
      },
    );
  }

  DioException _error(int status, String code, String method) =>
      fakeAdminApiError(
        path: _path,
        method: method,
        statusCode: status,
        errorCode: code,
      );

  /// Eight active terms in the three languages: clear and ambiguous.
  static List<AdminReportStopWord> _seed(DateTime now) {
    const admin = AdminReportStaffRef(
      userId: 'fake-staff-admin',
      displayName: 'Admin',
      role: StaffRole.admin,
    );
    AdminReportStopWord word(
      String id,
      String term,
      AdminReportStopWordLanguage language,
      AdminReportStopWordSeverity severity, {
      required int addedDaysAgo,
      int? updatedDaysAgo,
    }) => AdminReportStopWord(
      stopWordId: id,
      term: term,
      language: language,
      severity: severity,
      state: AdminReportStopWordState.active,
      addedBy: admin,
      addedAt: now.subtract(Duration(days: addedDaysAgo)),
      updatedBy: updatedDaysAgo == null ? null : admin,
      updatedAt: updatedDaysAgo == null
          ? null
          : now.subtract(Duration(days: updatedDaysAgo)),
      archivedAt: null,
    );
    const en = AdminReportStopWordLanguage.en;
    const ru = AdminReportStopWordLanguage.ru;
    const kk = AdminReportStopWordLanguage.kk;
    const clear = AdminReportStopWordSeverity.clear;
    const ambiguous = AdminReportStopWordSeverity.ambiguous;
    return [
      word(seededId, seededTerm, en, clear, addedDaysAgo: 60),
      word('stop-word-2', 'hookup', en, clear, addedDaysAgo: 58),
      word(
        'stop-word-3',
        'singles night',
        en,
        ambiguous,
        addedDaysAgo: 40,
        updatedDaysAgo: 5,
      ),
      word('stop-word-4', 'эскорт', ru, clear, addedDaysAgo: 60),
      word('stop-word-5', 'интим', ru, clear, addedDaysAgo: 45),
      word(
        'stop-word-6',
        'знакомства',
        ru,
        ambiguous,
        addedDaysAgo: 30,
        updatedDaysAgo: 2,
      ),
      word('stop-word-7', 'танысу кеші', kk, ambiguous, addedDaysAgo: 20),
      word('stop-word-8', 'жеке кездесу', kk, ambiguous, addedDaysAgo: 12),
    ];
  }
}
