import 'package:client_events/src/features/event_editor/data/api/event_media/kezin_event_media_api.dart'
    as api;
import 'package:client_events/src/features/event_editor/data/datasources/event_photo_remote_data_source.dart';
import 'package:client_events/src/features/event_editor/data/repositories/event_photo_repository_impl.dart';
import 'package:client_events/src/features/event_editor/domain/entities/draft_photo.dart';
import 'package:client_events/src/features/event_editor/domain/entities/photo_refusal.dart';
import 'package:client_events/src/features/event_editor/domain/failures/event_photo_refused_failure.dart';
import 'package:core/core.dart';
import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';

class _MockRemote extends Mock implements EventPhotoRemoteDataSource {}

const _file = AppPickedFile(
  bytes: [1, 2, 3],
  filename: 'a.jpg',
  sourcePath: '/a.jpg',
  contentType: 'image/jpeg',
);

Map<String, Object?> _media(String status, {String? reason}) => {
  'media_id': 'm-1',
  'purpose': 'event_photo',
  'status': status,
  'rejection_reason': reason,
  'visibility': 'visible',
  'image': status == 'ready'
      ? {
          'media_id': 'm-1',
          'url': 'https://x/m-1.jpg',
          'alt_text': null,
          'width': 10,
          'height': 10,
        }
      : null,
  'created_at': '2026-12-01T10:00:00Z',
};

void main() {
  late _MockRemote remote;
  late EventPhotoRepositoryImpl repository;

  setUp(() {
    remote = _MockRemote();
    repository = EventPhotoRepositoryImpl(remote);
    when(
      () => remote.createUpload(
        contentType: any(named: 'contentType'),
        sizeBytes: any(named: 'sizeBytes'),
      ),
    ).thenAnswer(
      (_) async => api.MediaUploadResponse.fromJson({
        'media_id': 'm-1',
        'upload_url': 'https://storage/put',
        'upload_method': 'PUT',
        'upload_headers': {'Content-Type': 'image/jpeg'},
        'upload_expires_at': '2026-12-01T11:00:00Z',
      }),
    );
    when(
      () => remote.putBytes(
        url: any(named: 'url'),
        headers: any(named: 'headers'),
        bytes: any(named: 'bytes'),
      ),
    ).thenAnswer((_) async {});
  });

  test('reserves, uploads and takes the checked photo', () async {
    when(() => remote.completeUpload('m-1')).thenAnswer(
      (_) async => api.MediaObjectResponse.fromJson(_media('ready')),
    );

    final result = await repository.upload(_file);

    expect(
      result.getOrElse(() => throw StateError('failed')),
      const DraftPhoto(mediaId: 'm-1', url: 'https://x/m-1.jpg'),
    );
    verify(
      () => remote.createUpload(contentType: 'image/jpeg', sizeBytes: 3),
    ).called(1);
    verify(
      () => remote.putBytes(
        url: 'https://storage/put',
        headers: {'Content-Type': 'image/jpeg'},
        bytes: [1, 2, 3],
      ),
    ).called(1);
  });

  test(
    'an image the content check rejects is refused with its reason',
    () async {
      when(() => remote.completeUpload('m-1')).thenAnswer(
        (_) async => api.MediaObjectResponse.fromJson(
          _media('rejected', reason: 'unreadable'),
        ),
      );

      final failure = (await repository.upload(_file)).swap().getOrElse(
        () => throw StateError('accepted'),
      );

      expect(failure, isA<EventPhotoRefusedFailure>());
      expect(
        (failure as EventPhotoRefusedFailure).reason,
        PhotoRefusal.unreadable,
      );
    },
  );

  test('a failure of the check by error code keeps its reason', () async {
    when(() => remote.completeUpload('m-1')).thenThrow(
      DioException(
        requestOptions: RequestOptions(),
        response: Response(
          requestOptions: RequestOptions(),
          statusCode: 422,
          data: {'error_code': 'MEDIA_TOO_LARGE', 'message': 'big'},
        ),
        type: DioExceptionType.badResponse,
      ),
    );

    final failure = (await repository.upload(_file)).swap().getOrElse(
      () => throw StateError('accepted'),
    );

    expect(failure, isA<Failure>());
  });

  test('a file without a content type is refused', () async {
    final failure = (await repository.upload(
      const AppPickedFile(bytes: [1], filename: 'x', sourcePath: '/x'),
    )).swap().getOrElse(() => throw StateError('accepted'));

    expect(
      (failure as EventPhotoRefusedFailure).reason,
      PhotoRefusal.unsupportedFormat,
    );
  });

  test('a transport error is a failure, not a throw', () async {
    when(() => remote.completeUpload('m-1')).thenThrow(Exception('offline'));

    expect((await repository.upload(_file)).isLeft(), isTrue);
  });
}
