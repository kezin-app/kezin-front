import 'dart:convert';

import 'package:dio/dio.dart';

typedef AdapterReply = ({int status, Object? body});

/// A Dio adapter that records every request and answers from [reply].
class RecordingAdapter implements HttpClientAdapter {
  RecordingAdapter(this.reply);

  AdapterReply Function(RequestOptions options) reply;
  final List<RequestOptions> requests = [];

  @override
  Future<ResponseBody> fetch(
    RequestOptions options,
    Stream<List<int>>? requestStream,
    Future<void>? cancelFuture,
  ) async {
    requests.add(options);
    final answer = reply(options);
    return ResponseBody.fromString(
      jsonEncode(answer.body),
      answer.status,
      headers: {
        Headers.contentTypeHeader: [Headers.jsonContentType],
      },
    );
  }

  @override
  void close({bool force = false}) {}
}

Map<String, Object?> errorBody(int status, String errorCode) => {
  'message': errorCode,
  'code': status,
  'details': {
    'type': 'banner',
    'status_code': status,
    'error_code': errorCode,
  },
};

Map<String, Object?> sessionBody(String accessToken) => {
  'access_token': accessToken,
  'token_type': 'bearer',
  'access_expires_at': '2026-11-28T10:05:00Z',
  'idle_expires_at': '2026-11-28T10:30:00Z',
  'staff': staffBody,
};

const Map<String, Object?> staffBody = {
  'user_id': 'staff-1',
  'email': 'admin@example.test',
  'display_name': 'Admin',
  'role': 'admin',
  'is_emergency': false,
};

Map<String, Object?> meBody() => {
  'staff': staffBody,
  'idle_expires_at': '2026-11-28T10:30:00Z',
};
