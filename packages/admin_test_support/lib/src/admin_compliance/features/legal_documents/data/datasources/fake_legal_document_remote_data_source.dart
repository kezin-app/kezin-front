// Test fakes implement data sources that live in another package's src/.
// ignore_for_file: implementation_imports

import 'package:admin_api/admin_api.dart';
import 'package:admin_compliance/src/features/legal_documents/data/datasources/legal_document_remote_data_source.dart';
import 'package:admin_test_support/src/admin_api/testing/fake_admin_api_error.dart';
import 'package:admin_test_support/src/testing/fake_call_control.dart';
import 'package:flutter/foundation.dart';
import 'package:shared/admin_navigation.dart';

/// A seeded test double for the legal document operations until the
/// legal_documents backend serves them. It plays the server: every role
/// reads, only super admin and admin write (`FORBIDDEN` otherwise); versions
/// must increase, only a draft is edited, announcing needs KK and RU texts
/// and a date at least 10 calendar days ahead, one version per type is
/// announced at a time, and only the first version of a type is published
/// at once (BRQ-14 S2, A3, 4.6; D-25).
class FakeLegalDocumentRemoteDataSource
    implements LegalDocumentRemoteDataSource {
  FakeLegalDocumentRemoteDataSource(AdminStaffSessionContract session)
    : this.withClock(
        DateTime.now,
        session,
        delay: const Duration(milliseconds: 200),
      );

  @visibleForTesting
  FakeLegalDocumentRemoteDataSource.withClock(
    this._now,
    this._session, {
    this.delay = Duration.zero,
  }) {
    _seed();
  }

  final DateTime Function() _now;
  final AdminStaffSessionContract _session;
  final Duration delay;

  static const _path = '/v1/admin/legal-documents/versions';

  /// The operations a test holds, counts or fails with `FakeCallControl`.
  static const listOp = 'compliance.legal.list';
  static const getOp = 'compliance.legal.get';
  static const createOp = 'compliance.legal.create';
  static const updateTextOp = 'compliance.legal.updateText';
  static const announceOp = 'compliance.legal.announce';
  static const publishOp = 'compliance.legal.publish';

  /// A draft with KK and RU texts that can be announced, for tests and the
  /// demo (terms of service 1.1).
  static const announceableId = '70000000-0000-4000-8000-000000000003';

  /// A draft of a type with no effective version, that can be published at
  /// once (personal data consent 1.0).
  static const firstVersionId = '70000000-0000-4000-8000-000000000005';

  /// A draft with no text yet (community rules 1.1).
  static const emptyDraftId = '70000000-0000-4000-8000-000000000006';

  final List<_Version> _versions = [];

  void _seed() {
    final now = _now().toUtc();
    DateTime ago(int days) => now.subtract(Duration(days: days));
    _versions.addAll([
      _Version(
        id: '70000000-0000-4000-8000-000000000001',
        type: LegalDocumentType.termsOfService,
        version: '1.0',
        status: AdminLegalDocumentStatus.effective,
        reconsent: true,
        createdAt: ago(120),
        effectiveAt: ago(100),
        languages: Language.values,
      ),
      _Version(
        id: '70000000-0000-4000-8000-000000000002',
        type: LegalDocumentType.privacyPolicy,
        version: '1.0',
        status: AdminLegalDocumentStatus.effective,
        reconsent: true,
        createdAt: ago(120),
        effectiveAt: ago(100),
        languages: Language.values,
      ),
      _Version(
        id: announceableId,
        type: LegalDocumentType.termsOfService,
        version: '1.1',
        status: AdminLegalDocumentStatus.draft,
        reconsent: false,
        createdAt: ago(3),
        languages: [Language.kk, Language.ru],
      ),
      _Version(
        id: '70000000-0000-4000-8000-000000000004',
        type: LegalDocumentType.privacyPolicy,
        version: '1.1',
        status: AdminLegalDocumentStatus.draft,
        reconsent: true,
        createdAt: ago(2),
        languages: [Language.kk],
      ),
      _Version(
        id: firstVersionId,
        type: LegalDocumentType.personalDataConsent,
        version: '1.0',
        status: AdminLegalDocumentStatus.draft,
        reconsent: true,
        createdAt: ago(1),
        languages: Language.values,
      ),
      _Version(
        id: emptyDraftId,
        type: LegalDocumentType.communityRules,
        version: '1.1',
        status: AdminLegalDocumentStatus.draft,
        reconsent: false,
        createdAt: ago(1),
        languages: const [],
      ),
      _Version(
        id: '70000000-0000-4000-8000-000000000007',
        type: LegalDocumentType.communityRules,
        version: '1.0',
        status: AdminLegalDocumentStatus.superseded,
        reconsent: true,
        createdAt: ago(200),
        effectiveAt: ago(180),
        supersededAt: ago(30),
        languages: Language.values,
      ),
      _Version(
        id: '70000000-0000-4000-8000-000000000008',
        type: LegalDocumentType.organizerTerms,
        version: '2.0',
        status: AdminLegalDocumentStatus.announced,
        reconsent: false,
        createdAt: ago(20),
        announcedAt: ago(15),
        effectiveAt: now.add(const Duration(days: 12)),
        languages: Language.values,
      ),
    ]);
  }

  void _guard(String method, String path, {required bool write}) {
    final staff = _session.currentStaff;
    if (staff == null) {
      throw fakeAdminApiError(
        path: path,
        method: method,
        statusCode: 401,
        errorCode: 'UNAUTHORIZED',
      );
    }
    if (write &&
        staff.role != AdminStaffRole.superAdmin &&
        staff.role != AdminStaffRole.admin) {
      throw fakeAdminApiError(
        path: path,
        method: method,
        statusCode: 403,
        errorCode: 'FORBIDDEN',
      );
    }
  }

  Never _fail(String method, String path, int status, String code) =>
      throw fakeAdminApiError(
        path: path,
        method: method,
        statusCode: status,
        errorCode: code,
      );

  _Version _find(String versionId, String method, String path) {
    for (final version in _versions) {
      if (version.id == versionId) return version;
    }
    return _fail(method, path, 404, 'LEGAL_DOCUMENT_NOT_FOUND');
  }

  String _newId() =>
      '70000000-0000-4000-8000-'
      '${(0x100 + _versions.length).toRadixString(16).padLeft(12, '0')}';

  static List<int> _parts(String version) =>
      version.split('.').map(int.parse).toList();

  static int _compare(String a, String b) {
    final left = _parts(a);
    final right = _parts(b);
    return left[0] != right[0] ? left[0] - right[0] : left[1] - right[1];
  }

  Future<void> _wait() async {
    if (delay > Duration.zero) await Future<void>.delayed(delay);
  }

  @override
  Future<AdminLegalDocumentVersionPageResponse> list({
    required int pageNumber,
    required int limit,
    LegalDocumentType? documentType,
    AdminLegalDocumentStatus? status,
  }) async {
    await FakeCallControl.instance.enter(listOp);
    await _wait();
    _guard('GET', _path, write: false);
    final matching = [
      for (final version in _versions)
        if ((documentType == null || version.type == documentType) &&
            (status == null || version.status == status))
          version,
    ]..sort((a, b) => b.createdAt.compareTo(a.createdAt));
    final pages = matching.isEmpty ? 1 : (matching.length / limit).ceil();
    final page = pageNumber.clamp(1, pages);
    return AdminLegalDocumentVersionPageResponse(
      items: [
        for (final version in matching.skip((page - 1) * limit).take(limit))
          version.summary(),
      ],
      pagination: PaginationMeta(
        page: page,
        limit: limit,
        totalItems: matching.length,
        totalPages: pages,
        hasNext: page < pages,
        hasPrevious: page > 1,
      ),
    );
  }

  @override
  Future<AdminLegalDocumentVersionResponse> get(String versionId) async {
    await FakeCallControl.instance.enter(getOp);
    await _wait();
    final path = '$_path/$versionId';
    _guard('GET', path, write: false);
    return _find(versionId, 'GET', path).response(_now().toUtc());
  }

  @override
  Future<AdminLegalDocumentVersionResponse> create(
    AdminLegalDocumentVersionCreateRequest body,
  ) async {
    await FakeCallControl.instance.enter(createOp);
    await _wait();
    _guard('POST', _path, write: true);
    final same = _versions.where((item) => item.type == body.documentType);
    if (same.any((item) => item.version == body.version)) {
      _fail('POST', _path, 409, 'LEGAL_DOCUMENT_VERSION_EXISTS');
    }
    if (same.any((item) => _compare(item.version, body.version) > 0)) {
      _fail('POST', _path, 422, 'LEGAL_DOCUMENT_VERSION_NOT_INCREASING');
    }
    final now = _now().toUtc();
    final created = _Version(
      id: _newId(),
      type: body.documentType,
      version: body.version,
      status: AdminLegalDocumentStatus.draft,
      reconsent: body.requiresReconsent,
      createdAt: now,
      languages: const [],
    );
    _versions.add(created);
    return created.response(now);
  }

  @override
  Future<AdminLegalDocumentVersionResponse> updateText(
    String versionId,
    Language language,
    AdminLegalDocumentTextUpdateRequest body,
  ) async {
    await FakeCallControl.instance.enter(updateTextOp);
    await _wait();
    final path = '$_path/$versionId/texts/${language.value}';
    _guard('PUT', path, write: true);
    final version = _find(versionId, 'PUT', path);
    if (version.status != AdminLegalDocumentStatus.draft) {
      _fail('PUT', path, 409, 'LEGAL_DOCUMENT_NOT_DRAFT');
    }
    final now = _now().toUtc();
    version.texts[language] = _Text(body.title, body.summary, body.body, now);
    return version.response(now);
  }

  @override
  Future<AdminLegalDocumentVersionResponse> announce(
    String versionId,
    AdminLegalDocumentAnnounceRequest body,
  ) async {
    await FakeCallControl.instance.enter(announceOp);
    await _wait();
    final path = '$_path/$versionId/announce';
    _guard('POST', path, write: true);
    final version = _find(versionId, 'POST', path);
    if (version.status != AdminLegalDocumentStatus.draft) {
      _fail('POST', path, 409, 'LEGAL_DOCUMENT_NOT_DRAFT');
    }
    final now = _now().toUtc();
    if (!version.hasAuthoritativeTexts) {
      _fail('POST', path, 422, 'LEGAL_DOCUMENT_TEXTS_MISSING');
    }
    if (body.effectiveAt.isBefore(now.add(const Duration(days: 10)))) {
      _fail('POST', path, 422, 'LEGAL_DOCUMENT_NOTICE_TOO_SHORT');
    }
    if (_versions.any(
      (item) =>
          item.type == version.type &&
          item.status == AdminLegalDocumentStatus.announced,
    )) {
      _fail('POST', path, 409, 'LEGAL_DOCUMENT_ALREADY_ANNOUNCED');
    }
    version
      ..status = AdminLegalDocumentStatus.announced
      ..announcedAt = now
      ..effectiveAt = body.effectiveAt
      ..reconsent = body.requiresReconsent;
    return version.response(now);
  }

  @override
  Future<AdminLegalDocumentVersionResponse> publish(String versionId) async {
    await FakeCallControl.instance.enter(publishOp);
    await _wait();
    final path = '$_path/$versionId/publish';
    _guard('POST', path, write: true);
    final version = _find(versionId, 'POST', path);
    if (version.status != AdminLegalDocumentStatus.draft) {
      _fail('POST', path, 409, 'LEGAL_DOCUMENT_NOT_DRAFT');
    }
    if (_versions.any(
      (item) =>
          item.type == version.type &&
          item.status == AdminLegalDocumentStatus.effective,
    )) {
      _fail('POST', path, 409, 'LEGAL_DOCUMENT_NOT_FIRST_VERSION');
    }
    if (!version.hasAuthoritativeTexts) {
      _fail('POST', path, 422, 'LEGAL_DOCUMENT_TEXTS_MISSING');
    }
    final now = _now().toUtc();
    version
      ..status = AdminLegalDocumentStatus.effective
      ..effectiveAt = now;
    return version.response(now);
  }
}

class _Text {
  _Text(this.title, this.summary, this.body, this.updatedAt);

  final String title;
  final String summary;
  final String body;
  final DateTime updatedAt;
}

class _Version {
  _Version({
    required this.id,
    required this.type,
    required this.version,
    required this.status,
    required this.reconsent,
    required this.createdAt,
    required List<Language> languages,
    this.announcedAt,
    this.effectiveAt,
    this.supersededAt,
  }) {
    for (final language in languages) {
      texts[language] = _Text(
        'Seeded ${language.value} title',
        'Seeded ${language.value} summary',
        '# Seeded ${language.value}\n\nThe full text.',
        createdAt,
      );
    }
  }

  final String id;
  final LegalDocumentType type;
  final String version;
  AdminLegalDocumentStatus status;
  bool reconsent;
  final DateTime createdAt;
  DateTime? announcedAt;
  DateTime? effectiveAt;
  DateTime? supersededAt;
  final Map<Language, _Text> texts = {};

  bool get hasAuthoritativeTexts =>
      texts.containsKey(Language.kk) && texts.containsKey(Language.ru);

  AdminLegalDocumentVersionSummary summary() =>
      AdminLegalDocumentVersionSummary(
        versionId: id,
        documentType: type,
        version: version,
        status: status,
        requiresReconsent: reconsent,
        languages: texts.keys.toList(),
        announcedAt: announcedAt,
        effectiveAt: effectiveAt,
        supersededAt: supersededAt,
        createdAt: createdAt,
      );

  AdminLegalDocumentVersionResponse response(DateTime now) =>
      AdminLegalDocumentVersionResponse(
        version: summary(),
        texts: [
          for (final entry in texts.entries)
            AdminLegalDocumentText(
              documentId: '$id-${entry.key.value}',
              language: entry.key,
              title: entry.value.title,
              summary: entry.value.summary,
              body: entry.value.body,
              isAuthoritative: entry.key != Language.en,
              updatedAt: entry.value.updatedAt,
            ),
        ],
      );
}
