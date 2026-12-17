import 'package:admin_api/admin_api.dart' show AdminApiFailure;
import 'package:admin_places/src/features/place_form/domain/entities/place_draft.dart';
import 'package:admin_places/src/features/place_form/domain/entities/place_photo_file.dart';
import 'package:admin_places/src/features/place_form/domain/repositories/place_photo_repository.dart';
import 'package:admin_places/src/features/place_form/domain/services/place_photo_picker.dart';
import 'package:admin_places/src/features/place_form/domain/usecases/place_photo_upload_failure.dart';
import 'package:admin_places/src/features/place_form/domain/usecases/upload_place_photo_use_case.dart';
import 'package:core/core.dart';
import 'package:dartz/dartz.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:shared/admin_navigation.dart';

class _MockRepository extends Mock implements PlacePhotoRepository {}

class _MockPicker extends Mock implements PlacePhotoPicker {}

class _MockSession extends Mock implements AdminStaffSessionContract {}

const _ticket = PlaceUploadTicket(
  mediaId: 'media-9',
  uploadUrl: 'https://storage.example.test/media-9',
  headers: {'Content-Type': 'image/jpeg'},
);

PlacePhotoFile _file({
  String name = 'lake.jpg',
  String? type = 'image/jpeg',
  int size = 1024,
}) => PlacePhotoFile(
  bytes: List.filled(size, 1),
  filename: name,
  contentType: type,
);

AdminApiFailure _failure(int status, String code) => AdminApiFailure(
  source: 't',
  statusCode: status,
  errorCode: code,
  details: FailureDetails(statusCode: status),
);

String? _code(Either<Failure, Object?> result) => result.fold((failure) {
  final cause = failure is PlacePhotoUploadFailure ? failure.cause : failure;
  return cause is AdminApiFailure ? cause.errorCode : null;
}, (_) => null);

void main() {
  late _MockRepository repository;
  late _MockPicker picker;
  late _MockSession session;
  late UploadPlacePhotoUseCase useCase;

  setUp(() {
    repository = _MockRepository();
    picker = _MockPicker();
    session = _MockSession();
    when(() => session.currentStaff).thenReturn(
      const AdminCurrentStaff(
        userId: 'staff-1',
        email: 'm@example.test',
        displayName: 'M',
        role: AdminStaffRole.moderator,
      ),
    );
    when(
      () => repository.reserve(
        contentType: any(named: 'contentType'),
        sizeBytes: any(named: 'sizeBytes'),
      ),
    ).thenAnswer((_) async => const Right(_ticket));
    when(
      () => repository.put(any(), any()),
    ).thenAnswer((_) async => const Right(unit));
    when(() => repository.complete(any())).thenAnswer(
      (_) async => const Right(
        PlacePhoto(mediaId: 'media-9', imageUrl: 'https://m.test/9.jpg'),
      ),
    );
    useCase = UploadPlacePhotoUseCase(repository, picker, session);
  });

  setUpAll(() {
    registerFallbackValue(_ticket);
    registerFallbackValue(<int>[]);
  });

  test('reserves, puts the file and completes, in that order', () async {
    final result = await useCase(
      UploadPlacePhotoParams(photoCount: 0, file: _file()),
    );

    expect(result.getOrElse(() => null)?.mediaId, 'media-9');
    verifyInOrder([
      () => repository.reserve(contentType: 'image/jpeg', sizeBytes: 1024),
      () => repository.put(_ticket, any()),
      () => repository.complete('media-9'),
    ]);
    verifyNever(() => picker.pick());
  });

  test('a file dialog that fails is the failure', () async {
    when(
      () => picker.pick(),
    ).thenAnswer((_) async => const Left(UnknownFailure(source: 'picker')));

    final result = await useCase(const UploadPlacePhotoParams(photoCount: 3));

    expect(result.isLeft(), isTrue);
  });

  test('without a file it opens the file dialog first', () async {
    when(() => picker.pick())
        .thenAnswer((_) async => Right(_file(name: 'a.PNG', type: null)));

    await useCase(const UploadPlacePhotoParams(photoCount: 3));

    verify(() => picker.pick()).called(1);
    verify(
      () => repository.reserve(contentType: 'image/png', sizeBytes: 1024),
    ).called(1);
  });

  test('a closed file dialog uploads nothing', () async {
    when(() => picker.pick()).thenAnswer((_) async => const Right(null));

    final result = await useCase(const UploadPlacePhotoParams(photoCount: 0));

    expect(result, const Right<Failure, PlacePhoto?>(null));
    verifyNever(
      () => repository.reserve(
        contentType: any(named: 'contentType'),
        sizeBytes: any(named: 'sizeBytes'),
      ),
    );
  });

  test('the type comes from the extension when the browser reports none', () {
    expect(
      PlacePhotoRules.contentTypeOf(_file(name: 'x.HEIC', type: null)),
      'image/heic',
    );
    expect(
      PlacePhotoRules.contentTypeOf(
        _file(name: 'x.jpeg', type: 'application/octet-stream'),
      ),
      'image/jpeg',
    );
    expect(
      PlacePhotoRules.contentTypeOf(_file(name: 'x.gif', type: 'image/gif')),
      isNull,
    );
    expect(
      PlacePhotoRules.contentTypeOf(_file(name: 'noextension', type: null)),
      isNull,
    );
  });

  group('refuses before any request', () {
    Future<void> expectRefused(
      UploadPlacePhotoParams params,
      String code,
    ) async {
      final result = await useCase(params);
      expect(_code(result), code);
      verifyNever(
        () => repository.reserve(
          contentType: any(named: 'contentType'),
          sizeBytes: any(named: 'sizeBytes'),
        ),
      );
    }

    test('a file that is not a JPEG, PNG or HEIC image', () {
      return expectRefused(
        UploadPlacePhotoParams(
          photoCount: 0,
          file: _file(name: 'x.gif', type: 'image/gif'),
        ),
        'MEDIA_UNSUPPORTED_FORMAT',
      );
    });

    test('a file over 10 MB', () {
      return expectRefused(
        UploadPlacePhotoParams(
          photoCount: 0,
          file: _file(size: PlacePhotoRules.maxBytes + 1),
        ),
        'MEDIA_TOO_LARGE',
      );
    });

    test('an empty file', () {
      return expectRefused(
        UploadPlacePhotoParams(photoCount: 0, file: _file(size: 0)),
        'MEDIA_UNREADABLE',
      );
    });

    test('an 11th photo', () {
      return expectRefused(
        UploadPlacePhotoParams(photoCount: 10, file: _file()),
        'PLACE_PHOTO_INVALID',
      );
    });
  });

  test('exactly 10 MB is accepted', () async {
    final result = await useCase(
      UploadPlacePhotoParams(
        photoCount: 9,
        file: _file(size: PlacePhotoRules.maxBytes),
      ),
    );
    expect(result.isRight(), isTrue);
  });

  test('Support is forbidden without a request', () async {
    when(() => session.currentStaff).thenReturn(
      const AdminCurrentStaff(
        userId: 'staff-2',
        email: 's@example.test',
        displayName: 'S',
        role: AdminStaffRole.support,
      ),
    );
    final result = await useCase(
      UploadPlacePhotoParams(photoCount: 0, file: _file()),
    );
    expect(_code(result), 'FORBIDDEN');
    verifyNever(() => picker.pick());
  });

  test('nobody signed in is unauthorized', () async {
    when(() => session.currentStaff).thenReturn(null);
    final result = await useCase(
      UploadPlacePhotoParams(photoCount: 0, file: _file()),
    );
    expect(result.isLeft(), isTrue);
  });

  group('a failure stops the sequence', () {
    test('when the upload cannot be reserved', () async {
      when(
        () => repository.reserve(
          contentType: any(named: 'contentType'),
          sizeBytes: any(named: 'sizeBytes'),
        ),
      ).thenAnswer((_) async => Left(_failure(503, 'DEPENDENCY_UNAVAILABLE')));
      final result = await useCase(
        UploadPlacePhotoParams(photoCount: 0, file: _file()),
      );
      expect(_code(result), 'DEPENDENCY_UNAVAILABLE');
      verifyNever(() => repository.put(any(), any()));
    });

    test('when the file cannot be put', () async {
      when(() => repository.put(any(), any())).thenAnswer(
        (_) async => Left(_failure(503, 'DEPENDENCY_UNAVAILABLE')),
      );
      final result = await useCase(
        UploadPlacePhotoParams(photoCount: 0, file: _file()),
      );
      expect(_code(result), 'DEPENDENCY_UNAVAILABLE');
      verifyNever(() => repository.complete(any()));
    });

    test('when the server cannot read the file', () async {
      when(() => repository.complete(any())).thenAnswer(
        (_) async => Left(_failure(422, 'MEDIA_UNREADABLE')),
      );
      final result = await useCase(
        UploadPlacePhotoParams(photoCount: 0, file: _file()),
      );
      expect(_code(result), 'MEDIA_UNREADABLE');
    });
  });

  test(
    'a failure after the file is known carries the file for a retry',
    () async {
      when(() => repository.complete(any())).thenAnswer(
        (_) async => Left(_failure(503, 'DEPENDENCY_UNAVAILABLE')),
      );
      final file = _file(name: 'retry.jpg');
      final result = await useCase(
        UploadPlacePhotoParams(photoCount: 0, file: file),
      );
      final failure = result.swap().getOrElse(() => throw StateError('ok'));
      expect(failure, isA<PlacePhotoUploadFailure>());
      expect((failure as PlacePhotoUploadFailure).file, file);
    },
  );
}
