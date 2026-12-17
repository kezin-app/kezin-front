// Test fakes implement data sources that live in another package's src/.
// ignore_for_file: implementation_imports

import 'package:admin_api/admin_api.dart';
import 'package:admin_places/src/features/place_form/data/datasources/place_media_remote_data_source.dart';
import 'package:admin_test_support/src/admin_api/testing/fake_admin_api_error.dart';
import 'package:admin_test_support/src/admin_places/common/data/fakes/fake_place_catalog.dart';
import 'package:admin_test_support/src/testing/fake_call_control.dart';
import 'package:dio/dio.dart';

/// A seeded test double for the media operations.
/// It plays the server: it refuses a content type other than JPEG, PNG or
/// HEIC (`MEDIA_UNSUPPORTED_FORMAT`) and a size over 10 MB
/// (`MEDIA_TOO_LARGE`) when the upload is reserved, takes the file, and when
/// the upload is completed refuses a file that never arrived
/// (`MEDIA_UPLOAD_MISSING`) and bytes that do not start like an image
/// (`MEDIA_UNREADABLE`: the first byte is 0). A reserved photo is registered
/// in the shared [FakePlaceCatalog] so a place may use it (D-24).
class FakePlaceMediaRemoteDataSource implements PlaceMediaRemoteDataSource {
  FakePlaceMediaRemoteDataSource(FakePlaceCatalog catalog)
    : this.withDelay(catalog, delay: const Duration(milliseconds: 300));

  FakePlaceMediaRemoteDataSource.withDelay(
    this._catalog, {
    this.delay = Duration.zero,
  });

  final FakePlaceCatalog _catalog;
  final Duration delay;

  /// The operations a test holds, counts or fails with `FakeCallControl`.
  static const createUploadOp = 'place_media.create_upload';
  static const putFileOp = 'place_media.put_file';
  static const completeUploadOp = 'place_media.complete_upload';

  static const _path = '/v1/admin/media/uploads';
  static const _allowed = {'image/jpeg', 'image/png', 'image/heic'};
  final Map<String, List<int>?> _uploads = {};
  int _counter = 0;

  @override
  Future<AdminMediaUploadResponse> createUpload(
    AdminMediaUploadRequest body,
  ) async {
    await _wait(createUploadOp);
    if (!_allowed.contains(body.contentType.value)) {
      throw _error('POST', 422, 'MEDIA_UNSUPPORTED_FORMAT');
    }
    if (body.sizeBytes > 10 * 1024 * 1024) {
      throw _error('POST', 422, 'MEDIA_TOO_LARGE');
    }
    final id = 'media-${++_counter}';
    _uploads[id] = null;
    return AdminMediaUploadResponse(
      mediaId: id,
      uploadUrl: 'https://storage.example.test/uploads/$id',
      uploadMethod: AdminMediaUploadResponseUploadMethod.put,
      uploadHeaders: {'Content-Type': body.contentType.value},
      uploadExpiresAt: _catalog.now.add(const Duration(minutes: 15)),
    );
  }

  @override
  Future<void> putFile(AdminMediaUploadResponse upload, List<int> bytes) async {
    await _wait(putFileOp);
    _uploads[upload.mediaId] = bytes;
  }

  @override
  Future<AdminMediaObjectResponse> completeUpload(String mediaId) async {
    await _wait(completeUploadOp);
    if (!_uploads.containsKey(mediaId)) {
      throw _error('POST', 404, 'MEDIA_NOT_FOUND');
    }
    final bytes = _uploads[mediaId];
    if (bytes == null) throw _error('POST', 409, 'MEDIA_UPLOAD_MISSING');
    if (bytes.isNotEmpty && bytes.first == 0) {
      throw _error('POST', 422, 'MEDIA_UNREADABLE');
    }
    _catalog.registerMedia(mediaId);
    return AdminMediaObjectResponse(
      mediaId: mediaId,
      status: AdminMediaObjectResponseStatus.ready,
      rejectionReason: null,
      image: MediaImage(
        mediaId: mediaId,
        url: 'https://media.example.test/$mediaId.jpg',
        altText: null,
        width: 1280,
        height: 960,
      ),
    );
  }

  Future<void> _wait(String operation) async {
    await FakeCallControl.instance.enter(operation);
    if (delay > Duration.zero) await Future<void>.delayed(delay);
  }

  DioException _error(String method, int status, String code) =>
      fakeAdminApiError(
        path: _path,
        method: method,
        statusCode: status,
        errorCode: code,
      );
}
