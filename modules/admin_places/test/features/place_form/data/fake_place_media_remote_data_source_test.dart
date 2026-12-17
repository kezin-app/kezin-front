import 'package:admin_api/admin_api.dart';
import 'package:admin_places/src/features/place_form/data/repositories/place_photo_repository_impl.dart';
import 'package:admin_places/src/features/place_form/domain/entities/place_draft.dart';
import 'package:admin_places/src/features/place_form/domain/entities/place_photo_file.dart';
import 'package:admin_test_support/src/admin_places/common/data/fakes/fake_place_catalog.dart';
import 'package:admin_test_support/src/admin_places/features/place_form/data/datasources/fake_place_media_remote_data_source.dart';
import 'package:core/core.dart';
import 'package:dartz/dartz.dart';
import 'package:flutter_test/flutter_test.dart';

String? _code(Either<Failure, Object?> result) => result.fold(
  (failure) => failure is AdminApiFailure ? failure.errorCode : null,
  (_) => null,
);

void main() {
  late FakePlaceCatalog catalog;
  late PlacePhotoRepositoryImpl repository;

  setUp(() {
    catalog = FakePlaceCatalog.withClock(() => DateTime.utc(2026, 12, 1, 10));
    repository = PlacePhotoRepositoryImpl(
      FakePlaceMediaRemoteDataSource.withDelay(catalog),
    );
  });

  Future<Either<Failure, PlacePhoto>> upload(
    List<int> bytes, {
    String type = 'image/jpeg',
    int? size,
  }) async {
    final reserved = await repository.reserve(
      contentType: type,
      sizeBytes: size ?? bytes.length,
    );
    final ticket = reserved.fold<PlaceUploadTicket?>((_) => null, (t) => t);
    if (ticket == null) return reserved.map((_) => throw StateError('no'));
    await repository.put(ticket, bytes);
    return repository.complete(ticket.mediaId);
  }

  test(
    'a photo goes through reserve, put and complete and is registered',
    () async {
      final result = await upload([1, 2, 3]);

      final photo = result.getOrElse(() => throw StateError('failed'));
      expect(photo.mediaId, 'media-1');
      expect(photo.imageUrl, 'https://media.example.test/media-1.jpg');
      expect(catalog.knowsMedia('media-1'), isTrue);
    },
  );

  test('a content type other than JPEG, PNG or HEIC is refused', () async {
    expect(
      _code(await repository.reserve(contentType: 'image/gif', sizeBytes: 3)),
      'MEDIA_UNSUPPORTED_FORMAT',
    );
    for (final type in ['image/jpeg', 'image/png', 'image/heic']) {
      expect(
        (await repository.reserve(contentType: type, sizeBytes: 3)).isRight(),
        isTrue,
      );
    }
  });

  test('a size over 10 MB is refused by the server too', () async {
    expect(
      _code(
        await repository.reserve(
          contentType: 'image/jpeg',
          sizeBytes: PlacePhotoRules.maxBytes + 1,
        ),
      ),
      'MEDIA_TOO_LARGE',
    );
  });

  test(
    'bytes that do not read as an image are refused when completed',
    () async {
      expect(_code(await upload([0, 1, 2])), 'MEDIA_UNREADABLE');
      expect(catalog.knowsMedia('media-1'), isFalse);
    },
  );

  test('completing an upload that never arrived is refused', () async {
    final ticket = (await repository.reserve(
      contentType: 'image/png',
      sizeBytes: 3,
    )).fold<PlaceUploadTicket?>((_) => null, (t) => t);
    expect(
      _code(await repository.complete(ticket?.mediaId ?? '')),
      'MEDIA_UPLOAD_MISSING',
    );
    expect(_code(await repository.complete('unknown')), 'MEDIA_NOT_FOUND');
  });

  test('putting to a ticket that was never reserved is refused', () async {
    final result = await repository.put(
      const PlaceUploadTicket(mediaId: 'x', uploadUrl: 'u', headers: {}),
      [1],
    );
    expect(_code(result), 'MEDIA_NOT_FOUND');
  });
}
