import 'package:admin_api/admin_api.dart';
import 'package:admin_test_support/src/admin_compliance/features/legal_documents/data/datasources/fake_legal_document_remote_data_source.dart';
import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:shared/admin_navigation.dart';

import '../../../helpers/log_fixtures.dart';

void main() {
  late MockSession session;
  late FakeLegalDocumentRemoteDataSource source;

  setUp(() {
    session = MockSession();
    when(() => session.currentStaff).thenReturn(staffOf(AdminStaffRole.admin));
    source = FakeLegalDocumentRemoteDataSource.withClock(
      () => fixtureNow,
      session,
    );
  });

  Matcher failsWith(int status, String code) => throwsA(
    isA<DioException>()
        .having((e) => e.response?.statusCode, 'status', status)
        .having(
          (e) =>
              ((e.response?.data as Map<String, Object?>?)?['details']
                  as Map<String, Object?>?)?['error_code'],
          'code',
          code,
        ),
  );

  Future<AdminLegalDocumentVersionResponse> create(
    String version, {
    LegalDocumentType type = LegalDocumentType.termsOfService,
  }) => source.create(
    AdminLegalDocumentVersionCreateRequest(
      documentType: type,
      version: version,
      requiresReconsent: false,
    ),
  );

  Future<AdminLegalDocumentVersionResponse> text(
    String id,
    Language language,
  ) => source.updateText(
    id,
    language,
    const AdminLegalDocumentTextUpdateRequest(
      title: 't',
      summary: 's',
      body: 'b',
    ),
  );

  test('lists every version, newest first, and filters', () async {
    final all = await source.list(pageNumber: 1, limit: 25);
    expect(all.items, hasLength(8));
    final terms = await source.list(
      pageNumber: 1,
      limit: 25,
      documentType: LegalDocumentType.termsOfService,
    );
    expect(terms.items.length, 2);
    final drafts = await source.list(
      pageNumber: 1,
      limit: 25,
      status: AdminLegalDocumentStatus.draft,
    );
    expect(
      drafts.items.every((v) => v.status == AdminLegalDocumentStatus.draft),
      isTrue,
    );
  });

  test('a version must be greater than every existing one', () async {
    await expectLater(
      create('1.1'),
      failsWith(409, 'LEGAL_DOCUMENT_VERSION_EXISTS'),
    );
    await expectLater(
      create('1.0', type: LegalDocumentType.privacyPolicy),
      failsWith(409, 'LEGAL_DOCUMENT_VERSION_EXISTS'),
    );
    await expectLater(
      create('0.9', type: LegalDocumentType.organizerTerms),
      failsWith(422, 'LEGAL_DOCUMENT_VERSION_NOT_INCREASING'),
    );
    final created = await create('1.2');
    expect(created.version.status, AdminLegalDocumentStatus.draft);
    expect(created.texts, isEmpty);
  });

  test('a text is written to a draft only', () async {
    final saved = await text(
      FakeLegalDocumentRemoteDataSource.emptyDraftId,
      Language.kk,
    );
    expect(saved.texts.single.language, Language.kk);
    expect(saved.texts.single.isAuthoritative, isTrue);
    final english = await text(
      FakeLegalDocumentRemoteDataSource.emptyDraftId,
      Language.en,
    );
    expect(english.texts.last.isAuthoritative, isFalse);
    await expectLater(
      text('70000000-0000-4000-8000-000000000001', Language.kk),
      failsWith(409, 'LEGAL_DOCUMENT_NOT_DRAFT'),
    );
  });

  test('announcing needs KK and RU texts and 10 days of notice', () async {
    final announce = source.announce;
    final soon = fixtureNow.add(const Duration(days: 9));
    final later = fixtureNow.add(const Duration(days: 11));
    await expectLater(
      announce(
        FakeLegalDocumentRemoteDataSource.emptyDraftId,
        AdminLegalDocumentAnnounceRequest(
          effectiveAt: later,
          requiresReconsent: false,
        ),
      ),
      failsWith(422, 'LEGAL_DOCUMENT_TEXTS_MISSING'),
    );
    await expectLater(
      announce(
        FakeLegalDocumentRemoteDataSource.announceableId,
        AdminLegalDocumentAnnounceRequest(
          effectiveAt: soon,
          requiresReconsent: false,
        ),
      ),
      failsWith(422, 'LEGAL_DOCUMENT_NOTICE_TOO_SHORT'),
    );
    final done = await announce(
      FakeLegalDocumentRemoteDataSource.announceableId,
      AdminLegalDocumentAnnounceRequest(
        effectiveAt: later,
        requiresReconsent: true,
      ),
    );
    expect(done.version.status, AdminLegalDocumentStatus.announced);
    expect(done.version.requiresReconsent, isTrue);
    await expectLater(
      announce(
        FakeLegalDocumentRemoteDataSource.announceableId,
        AdminLegalDocumentAnnounceRequest(
          effectiveAt: later,
          requiresReconsent: true,
        ),
      ),
      failsWith(409, 'LEGAL_DOCUMENT_NOT_DRAFT'),
    );
  });

  test('one version of a type is announced at a time', () async {
    final created = await create('2.1', type: LegalDocumentType.organizerTerms);
    await text(created.version.versionId, Language.kk);
    await text(created.version.versionId, Language.ru);
    await expectLater(
      source.announce(
        created.version.versionId,
        AdminLegalDocumentAnnounceRequest(
          effectiveAt: fixtureNow.add(const Duration(days: 20)),
          requiresReconsent: false,
        ),
      ),
      failsWith(409, 'LEGAL_DOCUMENT_ALREADY_ANNOUNCED'),
    );
  });

  test('only the first version of a type is published at once', () async {
    final published = await source.publish(
      FakeLegalDocumentRemoteDataSource.firstVersionId,
    );
    expect(published.version.status, AdminLegalDocumentStatus.effective);
    expect(published.version.effectiveAt, isNotNull);
    await expectLater(
      source.publish(FakeLegalDocumentRemoteDataSource.announceableId),
      failsWith(409, 'LEGAL_DOCUMENT_NOT_FIRST_VERSION'),
    );
    await expectLater(
      source.get('70000000-0000-4000-8000-ffffffffffff'),
      failsWith(404, 'LEGAL_DOCUMENT_NOT_FOUND'),
    );
  });

  test('moderator and support read but are 403 on writes', () async {
    for (final role in [AdminStaffRole.moderator, AdminStaffRole.support]) {
      when(() => session.currentStaff).thenReturn(staffOf(role));
      expect((await source.list(pageNumber: 1, limit: 25)).items, isNotEmpty);
      await expectLater(create('9.0'), failsWith(403, 'FORBIDDEN'));
    }
  });
}
