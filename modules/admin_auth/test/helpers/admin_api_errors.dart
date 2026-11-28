import 'package:dio/dio.dart';

/// What the generated client throws for an error status.
DioException adminApiError(int statusCode, String errorCode) {
  final request = RequestOptions(path: '/v1/admin/auth');
  return DioException.badResponse(
    statusCode: statusCode,
    requestOptions: request,
    response: Response<Object?>(
      requestOptions: request,
      statusCode: statusCode,
      data: {
        'message': 'Server text',
        'code': statusCode,
        'details': {
          'type': 'banner',
          'status_code': statusCode,
          'error_code': errorCode,
        },
      },
    ),
  );
}

DioException connectionError() => DioException.connectionError(
  requestOptions: RequestOptions(path: '/v1/admin/auth'),
  reason: 'offline',
);
