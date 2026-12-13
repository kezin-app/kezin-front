import 'dart:convert';

import 'package:admin_api/admin_api.dart';
import 'package:admin_moderation/src/features/staff_alerts/data/datasources/staff_alert_remote_data_source.dart';
import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';

/// Records the requests of the generated client and answers an empty page.
class _Adapter implements HttpClientAdapter {
  final List<RequestOptions> requests = [];

  @override
  Future<ResponseBody> fetch(
    RequestOptions options,
    Stream<List<int>>? requestStream,
    Future<void>? cancelFuture,
  ) async {
    requests.add(options);
    return ResponseBody.fromString(
      jsonEncode({
        'items': <Object?>[],
        'unread_count': 0,
        'pagination': {
          'page': 1,
          'limit': 1,
          'total_items': 0,
          'total_pages': 0,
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
  late _Adapter adapter;
  late StaffAlertRemoteDataSource source;

  setUp(() {
    adapter = _Adapter();
    source = StaffAlertRemoteDataSourceImpl(
      AdminApi(Dio()..httpClientAdapter = adapter),
    );
  });

  test(
    'a background request is marked so it does not keep the session alive',
    () async {
      await source.list(
        pageNumber: 1,
        limit: 1,
        unreadOnly: true,
        background: true,
      );

      expect(
        adapter.requests.single.headers['X-Background-Request'],
        isTrue,
      );
    },
  );

  test('a request of the staff member is not marked', () async {
    await source.list(pageNumber: 1, limit: 20, unreadOnly: false);

    expect(
      adapter.requests.single.headers,
      isNot(contains('X-Background-Request')),
    );
  });
}
