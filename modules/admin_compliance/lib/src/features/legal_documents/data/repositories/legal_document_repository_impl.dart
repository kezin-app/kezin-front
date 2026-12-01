import 'package:admin_api/admin_api.dart' as api;
import 'package:admin_compliance/src/features/legal_documents/data/datasources/legal_document_remote_data_source.dart';
import 'package:admin_compliance/src/features/legal_documents/data/mappers/legal_document_mapper.dart';
import 'package:admin_compliance/src/features/legal_documents/domain/entities/legal_document.dart';
import 'package:admin_compliance/src/features/legal_documents/domain/repositories/legal_document_repository.dart';
import 'package:core/core.dart';
import 'package:dartz/dartz.dart';
import 'package:injectable/injectable.dart';

@LazySingleton(as: LegalDocumentRepository)
class LegalDocumentRepositoryImpl implements LegalDocumentRepository {
  LegalDocumentRepositoryImpl(this._remoteDataSource);

  final LegalDocumentRemoteDataSource _remoteDataSource;

  /// Runs [call] and maps what it answers, or the failure it throws.
  FutureEither<T> _run<T>(
    String operation,
    Future<T> Function() call,
  ) async {
    try {
      return Right(await call());
    } on Object catch (error) {
      return Left(
        error.toAdminApiFailure(source: '$runtimeType.$operation'),
      );
    }
  }

  @override
  FutureEither<LegalVersionPage> list({
    required LegalVersionFilter filter,
    required int page,
    int limit = LegalDocumentRules.pageSize,
  }) => _run('list', () async {
    final response = await _remoteDataSource.list(
      pageNumber: page,
      limit: limit,
      documentType: filter.type?.toApi(),
      status: filter.status?.toApi(),
    );
    return response.toEntity();
  });

  @override
  FutureEither<LegalDocument> get(String versionId) => _run(
    'get',
    () async => (await _remoteDataSource.get(versionId)).toEntity(),
  );

  @override
  FutureEither<LegalDocument> create(LegalVersionDraft draft) =>
      _run('create', () async {
        final response = await _remoteDataSource.create(
          api.AdminLegalDocumentVersionCreateRequest(
            documentType: draft.type.toApi(),
            version: draft.version,
            requiresReconsent: draft.requiresReconsent,
          ),
        );
        return response.toEntity();
      });

  @override
  FutureEither<LegalDocument> updateText(LegalTextEdit edit) =>
      _run('updateText', () async {
        final response = await _remoteDataSource.updateText(
          edit.versionId,
          edit.language.toApi(),
          api.AdminLegalDocumentTextUpdateRequest(
            title: edit.title,
            summary: edit.summary,
            body: edit.body,
          ),
        );
        return response.toEntity();
      });

  @override
  FutureEither<LegalDocument> announce(
    LegalAnnouncement announcement,
  ) => _run('announce', () async {
    final response = await _remoteDataSource.announce(
      announcement.versionId,
      api.AdminLegalDocumentAnnounceRequest(
        effectiveAt: announcement.effectiveAt.toUtc(),
        requiresReconsent: announcement.requiresReconsent,
      ),
    );
    return response.toEntity();
  });

  @override
  FutureEither<LegalDocument> publish(String versionId) => _run(
    'publish',
    () async => (await _remoteDataSource.publish(versionId)).toEntity(),
  );
}
