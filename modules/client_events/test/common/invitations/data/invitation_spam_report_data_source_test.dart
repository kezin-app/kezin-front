import 'dart:convert';

import 'package:client_events/src/common/invitation_reports/data/api/kezin_invitation_spam_report_api.dart';
import 'package:client_events/src/common/invitations/data/api/kezin_invitations_api.dart';
import 'package:client_events/src/common/invitations/data/datasources/invitation_remote_data_source.dart';
import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';

class _MockAdapter extends Mock implements HttpClientAdapter {}

/// The one-tap spam report answers 201 for a new case and 200 for the
/// existing one (BRQ-11 A13, AC13): both are a success, and no other status.
void main() {
  late _MockAdapter adapter;
  late InvitationRemoteDataSource source;

  setUpAll(() {
    registerFallbackValue(RequestOptions());
  });

  setUp(() {
    adapter = _MockAdapter();
    final dio = Dio(BaseOptions(baseUrl: 'https://api.test'))
      ..httpClientAdapter = adapter;
    source = InvitationRemoteDataSourceImpl(
      KezinInvitationsApi(dio),
      KezinInvitationSpamReportApi(dio),
    );
  });

  void answerWith(int status, Map<String, Object?> body) {
    when(() => adapter.fetch(any(), any(), any())).thenAnswer(
      (_) async => ResponseBody.fromString(
        jsonEncode(body),
        status,
        headers: {
          Headers.contentTypeHeader: [Headers.jsonContentType],
        },
      ),
    );
  }

  Map<String, Object?> caseBody({required bool existing}) => {
    'case_id': 'c1',
    'case_number': 'KZ-2026-000013',
    'kind': 'report',
    'status': 'received',
    'created_at': '2026-12-13T08:00:00Z',
    'due_at': '2027-01-02T08:00:00Z',
    'review_due_at': null,
    'is_existing': existing,
  };

  test('a new case (201) is a success', () async {
    answerWith(201, caseBody(existing: false));

    final created = await source.reportInvitationSpam(
      'i1',
      idempotencyKey: 'k1',
    );

    expect(created.caseNumber, 'KZ-2026-000013');
    expect(created.isExisting, isFalse);
  });

  test('the existing case (200) is a success', () async {
    answerWith(200, caseBody(existing: true));

    final existing = await source.reportInvitationSpam(
      'i1',
      idempotencyKey: 'k1',
    );

    expect(existing.isExisting, isTrue);
  });

  test('a refusal is still an error', () {
    answerWith(404, {'error_code': 'REPORT_TARGET_NOT_FOUND'});

    expect(
      source.reportInvitationSpam('i1', idempotencyKey: 'k1'),
      throwsA(isA<DioException>()),
    );
  });
}
