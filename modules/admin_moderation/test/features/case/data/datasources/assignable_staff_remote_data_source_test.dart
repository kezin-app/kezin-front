import 'dart:convert';
import 'dart:typed_data';

import 'package:admin_api/admin_api.dart';
import 'package:admin_moderation/src/common/domain/entities/report_staff_ref.dart';
import 'package:admin_moderation/src/features/case/data/datasources/assignable_staff_remote_data_source.dart';
import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';

class _StubAdapter implements HttpClientAdapter {
  _StubAdapter(this.body);

  final Object body;
  RequestOptions? request;

  @override
  Future<ResponseBody> fetch(
    RequestOptions options,
    Stream<Uint8List>? requestStream,
    Future<void>? cancelFuture,
  ) async {
    request = options;
    return ResponseBody.fromString(
      jsonEncode(body),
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
  test('maps the assignable staff list to staff refs', () async {
    final adapter = _StubAdapter({
      'items': [
        {'staff_id': 's-1', 'display_name': 'Anna', 'role': 'super_admin'},
        {'staff_id': 's-2', 'display_name': 'Boris', 'role': 'moderator'},
      ],
    });
    final dio = Dio(BaseOptions(baseUrl: 'https://api.test'))
      ..httpClientAdapter = adapter;

    final staff = await AssignableStaffRemoteDataSourceImpl(
      AdminApi(dio),
    ).listAssignableStaff();

    expect(adapter.request?.path, '/v1/admin/reports/assignable-staff');
    expect(staff, const [
      ReportStaffRef(userId: 's-1', displayName: 'Anna'),
      ReportStaffRef(userId: 's-2', displayName: 'Boris'),
    ]);
  });
}
