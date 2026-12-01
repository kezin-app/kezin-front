import 'package:admin_api/admin_api.dart';
import 'package:dio/dio.dart';

/// `admin_media_create_upload` and `admin_media_complete_upload`, and the PUT
/// of the file to the presigned URL between them: answers with the generated
/// client's types or throws what it throws (a `DioException`).
abstract class PlaceMediaRemoteDataSource {
  Future<AdminMediaUploadResponse> createUpload(AdminMediaUploadRequest body);

  Future<void> putFile(AdminMediaUploadResponse upload, List<int> bytes);

  Future<AdminMediaObjectResponse> completeUpload(String mediaId);
}

/// The data source on the generated `/v1/admin` client. Not registered yet:
/// the media backend does not exist, so `FakePlaceMediaRemoteDataSource`
/// serves [PlaceMediaRemoteDataSource]. When the backend exists, register
/// this one (`@Singleton(as: PlaceMediaRemoteDataSource)`) and drop the fake.
///
/// The file goes to the storage with its own plain `Dio`: the presigned URL
/// is not an admin API address and must not receive the staff access token.
class PlaceMediaRemoteDataSourceImpl implements PlaceMediaRemoteDataSource {
  PlaceMediaRemoteDataSourceImpl(this._api, this._storage);

  final AdminApi _api;

  /// A `Dio` with no interceptors of the admin client.
  final Dio _storage;

  @override
  Future<AdminMediaUploadResponse> createUpload(AdminMediaUploadRequest body) =>
      _api.adminMedia.adminMediaCreateUpload(body: body);

  @override
  Future<void> putFile(AdminMediaUploadResponse upload, List<int> bytes) =>
      _storage.put<void>(
        upload.uploadUrl,
        data: Stream.fromIterable([bytes]),
        options: Options(
          headers: {...upload.uploadHeaders, 'Content-Length': bytes.length},
        ),
      );

  @override
  Future<AdminMediaObjectResponse> completeUpload(String mediaId) =>
      _api.adminMedia.adminMediaCompleteUpload(mediaId: mediaId);
}
