import 'package:client_safety/src/common/evidence/data/api/kezin_evidence_media_api.dart';
import 'package:dio/dio.dart';
import 'package:injectable/injectable.dart';

/// The media operations of the evidence upload: the generated `/v1` client
/// and the presigned PUT of the file bytes.
abstract interface class EvidenceRemoteDataSource {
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

  Future<void> completeUpload(String mediaId);
}

@Singleton(as: EvidenceRemoteDataSource)
class EvidenceRemoteDataSourceImpl implements EvidenceRemoteDataSource {
  EvidenceRemoteDataSourceImpl(this._api);

  final KezinEvidenceMediaApi _api;

  @override
  Future<MediaUploadResponse> createUpload({
    required String contentType,
    required int sizeBytes,
  }) => _api.media.mediaCreateUpload(
    body: MediaUploadRequest(
      purpose: MediaPurpose.reportEvidence,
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
  Future<void> completeUpload(String mediaId) async {
    await _api.media.mediaCompleteUpload(mediaId: mediaId);
  }
}
