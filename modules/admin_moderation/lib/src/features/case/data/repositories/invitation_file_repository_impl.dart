import 'package:admin_api/admin_api.dart';
import 'package:admin_moderation/src/features/case/data/datasources/invitation_file_remote_data_source.dart';
import 'package:admin_moderation/src/features/case/data/mappers/invitation_file_mapper.dart';
import 'package:admin_moderation/src/features/case/data/mappers/missing_when_malformed.dart';
import 'package:admin_moderation/src/features/case/domain/entities/invitation_file.dart';
import 'package:admin_moderation/src/features/case/domain/repositories/invitation_file_repository.dart';
import 'package:core/core.dart';
import 'package:dartz/dartz.dart';
import 'package:injectable/injectable.dart';

@LazySingleton(as: InvitationFileRepository)
class InvitationFileRepositoryImpl implements InvitationFileRepository {
  InvitationFileRepositoryImpl(this._remoteDataSource);

  final InvitationFileRemoteDataSource _remoteDataSource;

  @override
  FutureEither<InvitationFile> getFile(String groupId) async {
    final source = '$runtimeType.getFile';
    try {
      final response = await _remoteDataSource.getFile(groupId);
      return Right(response.toEntity());
    } on Object catch (error) {
      return Left(
        missingWhenMalformed(
          error.toAdminApiFailure(source: source),
          errorCode: 'ADMIN_REPORT_FILE_NOT_FOUND',
        ),
      );
    }
  }

  @override
  FutureEither<InvitationFile> resolve(
    InvitationFileResolution resolution,
  ) async {
    final source = '$runtimeType.resolve';
    try {
      final response = await _remoteDataSource.resolve(
        groupId: resolution.groupId,
        body: resolution.toApi(),
      );
      return Right(response.toEntity());
    } on Object catch (error) {
      return Left(error.toAdminApiFailure(source: source));
    }
  }
}
