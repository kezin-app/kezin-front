import 'package:admin_api/admin_api.dart';
import 'package:dio/dio.dart';
import 'package:injectable/injectable.dart';

/// `admin_media_create_upload` and `admin_media_complete_upload`, and the PUT
/// of the file to the presigned URL between them: answers with the generated
/// client's types or throws what it throws (a `DioException`).
abstract class PlaceMediaRemoteDataSource {
  Future<AdminMediaUploadResponse> createUpload(AdminMediaUploadRequest body);

  Future<void> putFile(AdminMediaUploadResponse upload, List<int> bytes);

  Future<AdminMediaObjectResponse> completeUpload(String mediaId);
}

/// The data source on the generated `/v1/admin` client.
@LazySingleton(as: PlaceMediaRemoteDataSource)
class PlaceMediaRemoteDataSourceImpl implements PlaceMediaRemoteDataSource {
  PlaceMediaRemoteDataSourceImpl(this._api);

  final AdminApi _api;

  @override
  Future<AdminMediaUploadResponse> createUpload(AdminMediaUploadRequest body) =>
      _api.adminMedia.adminMediaCreateUpload(body: body);

  @override
  Future<void> putFile(AdminMediaUploadResponse upload, List<int> bytes) async {
    // A plain client: the presigned URL is bound to the headers it names.
    final dio = Dio();
    try {
      await dio.put<void>(
        upload.uploadUrl,
        data: Stream<List<int>>.value(bytes),
        options: Options(
          headers: {
            ...upload.uploadHeaders,
            Headers.contentLengthHeader: bytes.length,
          },
        ),
      );
    } finally {
      dio.close();
    }
  }

  @override
  Future<AdminMediaObjectResponse> completeUpload(String mediaId) =>
      _api.adminMedia.adminMediaCompleteUpload(mediaId: mediaId);
}
