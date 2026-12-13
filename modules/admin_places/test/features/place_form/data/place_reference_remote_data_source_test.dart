import 'dart:convert';
import 'dart:typed_data';

import 'package:admin_api/admin_api.dart';
import 'package:admin_places/src/features/place_form/data/datasources/place_reference_remote_data_source.dart';
import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';

class _Adapter implements HttpClientAdapter {
  final List<RequestOptions> requests = [];

  @override
  Future<ResponseBody> fetch(
    RequestOptions options,
    Stream<Uint8List>? requestStream,
    Future<void>? cancelFuture,
  ) async {
    requests.add(options);
    return ResponseBody.fromString(
      jsonEncode({
        'items': [
          {
            'label': 'Достык 104',
            'kind': 'address',
            'address': {
              'text': 'проспект Достык, 104, Алматы',
              'point': {'lat': 43.23, 'lng': 76.96},
            },
          },
        ],
        'pagination': {
          'page': 1,
          'limit': 10,
          'total_items': 1,
          'total_pages': 1,
          'has_next': false,
          'has_previous': false,
        },
      }),
      200,
      headers: {
        Headers.contentTypeHeader: [Headers.jsonContentType],
      },
    );
  }

  @override
  void close({bool force = false}) {}
}

void main() {
  test(
    'the address search is the admin operation with the staff bearer',
    () async {
      final adapter = _Adapter();
      final dio = Dio(BaseOptions(baseUrl: 'https://api.test'))
        ..httpClientAdapter = adapter;
      final source = PlaceReferenceRemoteDataSourceImpl(dio, AdminApi(dio));

      final matches = await source.searchLocations('Достык 104');

      final request = adapter.requests.single;
      expect(request.path, '/v1/admin/geo/search');
      expect(request.queryParameters, {'q': 'Достык 104', 'limit': 10});
      // What makes the admin Dio add the staff token.
      expect(request.extra['openapi.security'], [
        {'StaffBearer': <Object?>[]},
      ]);
      expect(matches.single.name, 'Достык 104');
      expect(matches.single.address, 'проспект Достык, 104, Алматы');
      expect(matches.single.latitude, 43.23);
      expect(matches.single.longitude, 76.96);
    },
  );
}
