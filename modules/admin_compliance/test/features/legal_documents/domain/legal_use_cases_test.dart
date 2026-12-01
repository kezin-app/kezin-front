import 'package:admin_api/admin_api.dart' show AdminApiFailure;
import 'package:admin_compliance/src/features/legal_documents/domain/entities/legal_document.dart';
import 'package:admin_compliance/src/features/legal_documents/domain/repositories/legal_document_repository.dart';
import 'package:admin_compliance/src/features/legal_documents/domain/usecases/announce_legal_version_use_case.dart';
import 'package:admin_compliance/src/features/legal_documents/domain/usecases/create_legal_version_use_case.dart';
import 'package:admin_compliance/src/features/legal_documents/domain/usecases/get_legal_version_use_case.dart';
import 'package:admin_compliance/src/features/legal_documents/domain/usecases/list_legal_versions_use_case.dart';
import 'package:admin_compliance/src/features/legal_documents/domain/usecases/publish_legal_version_use_case.dart';
import 'package:admin_compliance/src/features/legal_documents/domain/usecases/update_legal_text_use_case.dart';
import 'package:core/core.dart';
import 'package:dartz/dartz.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:shared/admin_navigation.dart';

import '../../../helpers/legal_fixtures.dart';
import '../../../helpers/log_fixtures.dart';

class _MockRepository extends Mock implements LegalDocumentRepository {}

const _draft = LegalVersionDraft(
  type: LegalDocumentType.termsOfService,
  version: '1.2',
  requiresReconsent: true,
);

const _edit = LegalTextEdit(
  versionId: 'version-1',
  language: LegalLanguage.kk,
  title: ' Title ',
  summary: 'Summary',
  body: 'Body',
);

void main() {
  late _MockRepository repository;
  late MockSession session;

  setUpAll(() {
    registerFallbackValue(LegalVersionFilter.none);
    registerFallbackValue(_draft);
    registerFallbackValue(_edit);
    registerFallbackValue(
      LegalAnnouncement(
        versionId: 'v',
        effectiveAt: fixtureNow,
        requiresReconsent: false,
      ),
    );
  });

  setUp(() {
    repository = _MockRepository();
    session = MockSession();
    when(() => session.currentStaff).thenReturn(staffOf(AdminStaffRole.admin));
    when(
      () => repository.list(
        filter: any(named: 'filter'),
        page: any(named: 'page'),
        limit: any(named: 'limit'),
      ),
    ).thenAnswer((_) async => Right(legalPage([legalVersion()])));
    when(() => repository.get(any())).thenAnswer(
      (_) async => Right(legalDocument(canWrite: false)),
    );
    when(() => repository.create(any()))
        .thenAnswer((_) async => Right(legalDocument()));
    when(() => repository.updateText(any()))
        .thenAnswer((_) async => Right(legalDocument()));
    when(() => repository.announce(any()))
        .thenAnswer((_) async => Right(legalDocument()));
    when(() => repository.publish(any()))
        .thenAnswer((_) async => Right(legalDocument()));
  });

  AdminApiFailure? forbidden(Either<Failure, Object?> result) =>
      result.swap().toOption().toNullable() as AdminApiFailure?;

  group('ListLegalVersionsUseCase', () {
    test('every role reads; only admin and super admin may write', () async {
      for (final role in AdminStaffRole.values) {
        when(() => session.currentStaff).thenReturn(staffOf(role));
        final result = await ListLegalVersionsUseCase(repository, session)(
          const ListLegalVersionsParams(),
        );
        expect(
          result.toOption().toNullable()?.canWrite,
          role == AdminStaffRole.admin || role == AdminStaffRole.superAdmin,
          reason: role.name,
        );
      }
    });

    test('nobody signed in is unauthorized', () async {
      when(() => session.currentStaff).thenReturn(null);
      final result = await ListLegalVersionsUseCase(repository, session)(
        const ListLegalVersionsParams(),
      );
      expect(result.swap().toOption().toNullable(), isA<UnauthorizedFailure>());
    });
  });

  group('GetLegalVersionUseCase', () {
    GetLegalVersionUseCase useCase() =>
        GetLegalVersionUseCase(repository, session);

    test('offers Publish now for a draft with no effective sibling', () async {
      final result = await useCase()('version-1');
      final detail = result.toOption().toNullable();
      expect(detail?.canWrite, isTrue);
      expect(detail?.canPublishNow, isTrue);
    });

    test('not when a version of the type is effective', () async {
      when(
        () => repository.list(
          filter: any(named: 'filter'),
          page: any(named: 'page'),
          limit: any(named: 'limit'),
        ),
      ).thenAnswer(
        (_) async => Right(
          legalPage([
            legalVersion(status: LegalDocumentStatus.effective, id: 'old'),
            legalVersion(),
          ]),
        ),
      );
      final detail = (await useCase()('version-1')).toOption().toNullable();
      expect(detail?.canPublishNow, isFalse);
    });

    test('not for a version that is not a draft or for another role', () async {
      when(() => repository.get(any())).thenAnswer(
        (_) async => Right(
          legalDocument(
            version: legalVersion(status: LegalDocumentStatus.announced),
          ),
        ),
      );
      expect(
        (await useCase()('v')).toOption().toNullable()?.canPublishNow,
        isFalse,
      );
      when(() => repository.get(any()))
          .thenAnswer((_) async => Right(legalDocument()));
      when(() => session.currentStaff)
          .thenReturn(staffOf(AdminStaffRole.moderator));
      final detail = (await useCase()('v')).toOption().toNullable();
      expect(detail?.canPublishNow, isFalse);
      expect(detail?.canWrite, isFalse);
    });

    test('a failed read of the siblings only hides Publish now', () async {
      when(
        () => repository.list(
          filter: any(named: 'filter'),
          page: any(named: 'page'),
          limit: any(named: 'limit'),
        ),
      ).thenAnswer((_) async => const Left(NoConnectionFailure(source: 't')));
      when(() => repository.get(any()))
          .thenAnswer((_) async => Right(legalDocument()));
      final detail = (await useCase()('v')).toOption().toNullable();
      expect(detail, isNotNull);
      expect(detail?.canPublishNow, isFalse);
    });
  });

  group('writes', () {
    for (final role in [AdminStaffRole.moderator, AdminStaffRole.support]) {
      test('${role.name} makes no write request', () async {
        when(() => session.currentStaff).thenReturn(staffOf(role));
        final results = [
          await CreateLegalVersionUseCase(repository, session)(_draft),
          await UpdateLegalTextUseCase(repository, session)(_edit),
          await AnnounceLegalVersionUseCase(repository, session)(
            LegalAnnouncement(
              versionId: 'v',
              effectiveAt: fixtureNow,
              requiresReconsent: false,
            ),
          ),
          await PublishLegalVersionUseCase(repository, session)('v'),
        ];
        for (final result in results) {
          expect(forbidden(result)?.statusCode, 403);
        }
        verifyNever(() => repository.create(any()));
        verifyNever(() => repository.updateText(any()));
        verifyNever(() => repository.announce(any()));
        verifyNever(() => repository.publish(any()));
      });
    }

    test('a version that is not major.minor is refused first', () async {
      final useCase = CreateLegalVersionUseCase(repository, session);
      for (final version in ['1', '1.2.3', 'a.b', '', '1.']) {
        final result = await useCase(
          LegalVersionDraft(
            type: LegalDocumentType.privacyPolicy,
            version: version,
            requiresReconsent: false,
          ),
        );
        expect(
          forbidden(result)?.errorCode,
          'VALIDATION_ERROR',
          reason: version,
        );
      }
      verifyNever(() => repository.create(any()));
    });

    test('a valid draft goes to the server trimmed', () async {
      await CreateLegalVersionUseCase(repository, session)(
        const LegalVersionDraft(
          type: LegalDocumentType.termsOfService,
          version: ' 1.2 ',
          requiresReconsent: true,
        ),
      );
      verify(
        () => repository.create(
          const LegalVersionDraft(
            type: LegalDocumentType.termsOfService,
            version: '1.2',
            requiresReconsent: true,
          ),
        ),
      ).called(1);
    });

    test('a text with an empty or too long field is refused first', () async {
      final useCase = UpdateLegalTextUseCase(repository, session);
      for (final edit in [
        const LegalTextEdit(
          versionId: 'v',
          language: LegalLanguage.ru,
          title: '  ',
          summary: 's',
          body: 'b',
        ),
        LegalTextEdit(
          versionId: 'v',
          language: LegalLanguage.ru,
          title: 't' * 201,
          summary: 's',
          body: 'b',
        ),
        const LegalTextEdit(
          versionId: 'v',
          language: LegalLanguage.ru,
          title: 't',
          summary: '',
          body: 'b',
        ),
        const LegalTextEdit(
          versionId: 'v',
          language: LegalLanguage.ru,
          title: 't',
          summary: 's',
          body: ' ',
        ),
      ]) {
        expect(
          forbidden(await useCase(edit))?.errorCode,
          'VALIDATION_ERROR',
        );
      }
      verifyNever(() => repository.updateText(any()));
    });

    test('a text is saved trimmed', () async {
      await UpdateLegalTextUseCase(repository, session)(_edit);
      final saved =
          verify(() => repository.updateText(captureAny())).captured.single
              as LegalTextEdit;
      expect(saved.title, 'Title');
    });

    test('announcing and publishing go to the server', () async {
      final announcement = LegalAnnouncement(
        versionId: 'v',
        effectiveAt: fixtureNow,
        requiresReconsent: true,
      );
      expect(
        (await AnnounceLegalVersionUseCase(repository, session)(
          announcement,
        )).isRight(),
        isTrue,
      );
      expect(
        (await PublishLegalVersionUseCase(repository, session)('v')).isRight(),
        isTrue,
      );
      verify(() => repository.announce(announcement)).called(1);
      verify(() => repository.publish('v')).called(1);
    });
  });
}
