import 'package:client_safety/src/common/evidence/data/datasources/evidence_remote_data_source.dart';
import 'package:client_safety/src/common/evidence/domain/repositories/evidence_repository.dart';
import 'package:core/core.dart';
import 'package:dartz/dartz.dart';
import 'package:injectable/injectable.dart';

@Singleton(as: EvidenceRepository)
class EvidenceRepositoryImpl implements EvidenceRepository {
  EvidenceRepositoryImpl(this._remote);

  final EvidenceRemoteDataSource _remote;

  @override
  FutureEither<String> upload(AppPickedFile file) async {
    try {
      final contentType = file.contentType;
      if (contentType == null) throw const FormatException('No content type');
      final reserved = await _remote.createUpload(
        contentType: contentType,
        sizeBytes: file.bytes.length,
      );
      await _remote.putBytes(
        url: reserved.uploadUrl,
        headers: reserved.uploadHeaders,
        bytes: file.bytes,
      );
      await _remote.completeUpload(reserved.mediaId);
      return Right(reserved.mediaId);
    } on Object catch (error) {
      if (error is Exception && error is! FormatException) {
        return Left(await error.toFailure(source: '$runtimeType.upload'));
      }
      return Left(InvalidResponseFailure(source: '$runtimeType.upload'));
    }
  }
}
