import 'package:admin_api/admin_api.dart' show AdminApiFailure;
import 'package:admin_places/src/features/place_form/data/datasources/place_form_remote_data_source.dart';
import 'package:admin_places/src/features/place_form/data/datasources/place_reference_remote_data_source.dart';
import 'package:admin_places/src/features/place_form/data/repositories/place_form_repository_impl.dart';
import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';

class _MockRemote extends Mock implements PlaceFormRemoteDataSource {}

class _MockReference extends Mock implements PlaceReferenceRemoteDataSource {}

DioException _refused(int status, String code) {
  final options = RequestOptions(path: '/v1/admin/places/x');
  return DioException(
    requestOptions: options,
    type: DioExceptionType.badResponse,
    response: Response<Object?>(
      requestOptions: options,
      statusCode: status,
      data: {
        'message': code,
        'code': status,
        'details': {
          'type': 'banner',
          'status_code': status,
          'error_code': code,
        },
      },
    ),
  );
}

void main() {
  late _MockRemote remote;
  late PlaceFormRepositoryImpl repository;

  setUp(() {
    remote = _MockRemote();
    repository = PlaceFormRepositoryImpl(remote, _MockReference());
  });

  Future<String?> readCode() async => (await repository.get('x')).fold(
    (failure) => failure is AdminApiFailure ? failure.errorCode : null,
    (_) => null,
  );

  test('a malformed place id is a place that does not exist', () async {
    when(
      () => remote.get('x'),
    ).thenThrow(_refused(422, 'VALIDATION_FAILED'));

    expect(await readCode(), 'PLACE_NOT_FOUND');
  });

  test('another refusal stays as it is', () async {
    when(() => remote.get('x')).thenThrow(_refused(403, 'FORBIDDEN'));

    expect(await readCode(), 'FORBIDDEN');
  });
}
