import 'package:client_events/src/features/event_editor/data/api/event_media/kezin_event_media_api.dart';
import 'package:dio/dio.dart';
import 'package:injectable/injectable.dart';

/// The operations of the event photo upload: the generated `/v1` client and
/// the presigned PUT of the file bytes.
abstract interface class EventPhotoRemoteDataSource {
  Future<MediaUploadResponse> createUpload({
    required String contentType,
    required int sizeBytes,
  });

  /// Sends [bytes] to the presigned [url] with exactly the [headers] the
  /// server named; no token goes to the storage host.
  Future<void> putBytes({
    required String url,
    required Map<String, String> headers,
    required List<int> bytes,
  });

  Future<MediaObjectResponse> completeUpload(String mediaId);
}

@Singleton(as: EventPhotoRemoteDataSource)
class EventPhotoRemoteDataSourceImpl implements EventPhotoRemoteDataSource {
  EventPhotoRemoteDataSourceImpl(this._api);

  final KezinEventMediaApi _api;

  @override
  Future<MediaUploadResponse> createUpload({
    required String contentType,
    required int sizeBytes,
  }) => _api.media.mediaCreateUpload(
    body: MediaUploadRequest(
      purpose: MediaPurpose.eventPhoto,
      contentType: MediaContentType.fromJson(contentType),
      sizeBytes: sizeBytes,
    ),
  );

  @override
  Future<void> putBytes({
    required String url,
    required Map<String, String> headers,
    required List<int> bytes,
  }) async {
    // A plain client: the presigned URL is bound to the headers it names.
    final dio = Dio();
    try {
      await dio.put<void>(
        url,
        data: Stream<List<int>>.value(bytes),
        options: Options(
          headers: {...headers, Headers.contentLengthHeader: bytes.length},
        ),
      );
    } finally {
      dio.close();
    }
  }

  @override
  Future<MediaObjectResponse> completeUpload(String mediaId) =>
      _api.media.mediaCompleteUpload(mediaId: mediaId);
}
