import 'package:admin_api/admin_api.dart';
import 'package:core/core.dart';
import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';

const _source = 'test';

DioException _badResponse(int statusCode, Object? data) {
  final request = RequestOptions(path: '/v1/admin/auth/sign-in');
  return DioException.badResponse(
    statusCode: statusCode,
    requestOptions: request,
    response: Response<Object?>(
      requestOptions: request,
      statusCode: statusCode,
      data: data,
    ),
  );
}

Map<String, Object?> _errorBody({
  required String errorCode,
  int statusCode = 403,
  String type = 'banner',
  String? blockedUntil,
  String? retryAt,
}) => {
  'message': 'Localized message',
  'code': statusCode,
  'details': {
    'type': type,
    'status_code': statusCode,
    'error_code': errorCode,
    'blocked_until': ?blockedUntil,
    'retry_at': ?retryAt,
  },
};

DioException _ofType(DioExceptionType type) =>
    DioException(requestOptions: RequestOptions(), type: type);

void main() {
  group('error response', () {
    test('maps the error code, status and values', () {
      final failure = _badResponse(
        403,
        _errorBody(
          errorCode: 'STAFF_ACCOUNT_LOCKED',
          blockedUntil: '2026-11-27T10:15:00Z',
          retryAt: '2026-11-27T10:16:00Z',
          type: 'inline',
        ),
      ).toAdminApiFailure(source: _source);

      expect(failure, isA<AdminApiFailure>());
      failure as AdminApiFailure;
      expect(failure.errorCode, 'STAFF_ACCOUNT_LOCKED');
      expect(failure.statusCode, 403);
      expect(failure.blockedUntil, DateTime.utc(2026, 11, 27, 10, 15));
      expect(failure.retryAt, DateTime.utc(2026, 11, 27, 10, 16));
      expect(failure.details?.type, FailureType.inline);
      expect(failure.details?.statusCode, 403);
      expect(failure.source, _source);
    });

    test('keeps an unknown error code as is', () {
      final failure = _badResponse(
        418,
        _errorBody(errorCode: 'SOMETHING_NEW', statusCode: 418),
      ).toAdminApiFailure(source: _source);

      expect(
        failure,
        isA<AdminApiFailure>()
            .having((f) => f.errorCode, 'errorCode', 'SOMETHING_NEW')
            .having((f) => f.blockedUntil, 'blockedUntil', isNull),
      );
    });

    test('maps every presentation type', () {
      const types = {
        'snackbar': FailureType.snackbar,
        'banner': FailureType.banner,
        'inline': FailureType.inline,
        'alert': FailureType.alert,
        'full_screen': FailureType.fullScreen,
        'silent': FailureType.silent,
      };
      for (final MapEntry(:key, :value) in types.entries) {
        final failure = _badResponse(
          401,
          _errorBody(errorCode: 'X', statusCode: 401, type: key),
        ).toAdminApiFailure(source: _source);
        expect(failure.details?.type, value, reason: key);
      }
    });

    test('a body with an extra key or an unknown type is read leniently', () {
      final locked = _errorBody(
        errorCode: 'STAFF_ACCOUNT_LOCKED',
        blockedUntil: '2026-11-27T10:15:00Z',
        retryAt: '2026-11-27T10:16:00Z',
        type: 'inline',
      );
      final details = locked['details'] as Map<String, Object?>?;
      for (final data in <Map<String, Object?>>[
        {...locked, 'unexpected': true},
        {
          ...locked,
          'details': {...?details, 'unexpected': true},
        },
        {
          ...locked,
          'details': {...?details, 'type': 'toast'},
        },
      ]) {
        final failure = _badResponse(
          403,
          data,
        ).toAdminApiFailure(source: _source);
        expect(failure, isA<AdminApiFailure>(), reason: '$data');
        failure as AdminApiFailure;
        expect(failure.errorCode, 'STAFF_ACCOUNT_LOCKED');
        expect(failure.statusCode, 403);
        expect(failure.blockedUntil, DateTime.utc(2026, 11, 27, 10, 15));
        expect(failure.retryAt, DateTime.utc(2026, 11, 27, 10, 16));
      }
      final unknownType = _badResponse(403, {
        ...locked,
        'details': {...?details, 'type': 'toast'},
      }).toAdminApiFailure(source: _source);
      expect(unknownType.details?.type, FailureType.snackbar);
      final extraKey = _badResponse(403, {
        ...locked,
        'unexpected': true,
      }).toAdminApiFailure(source: _source);
      expect(extraKey.details?.type, FailureType.inline);
    });

    test('a body without a string error code is a request failure', () {
      for (final data in <Object?>[
        null,
        'Bad gateway',
        {'message': 'no details'},
        {
          'message': 'm',
          'details': {'error_code': 42},
        },
      ]) {
        final failure = _badResponse(
          502,
          data,
        ).toAdminApiFailure(source: _source);
        expect(failure, isA<RequestFailedFailure>(), reason: '$data');
        expect(failure.details?.statusCode, 502);
      }
    });
  });

  group('transport', () {
    test('a connection error is no connection', () {
      expect(
        _ofType(
          DioExceptionType.connectionError,
        ).toAdminApiFailure(source: _source),
        isA<NoConnectionFailure>(),
      );
    });

    test('timeouts are timeouts', () {
      for (final type in [
        DioExceptionType.connectionTimeout,
        DioExceptionType.sendTimeout,
        DioExceptionType.receiveTimeout,
        DioExceptionType.transformTimeout,
      ]) {
        expect(
          _ofType(type).toAdminApiFailure(source: _source),
          isA<TimeoutFailure>(),
          reason: type.name,
        );
      }
    });

    test('a cancelled request is a silent cancellation', () {
      final failure = _ofType(
        DioExceptionType.cancel,
      ).toAdminApiFailure(source: _source);
      expect(failure, isA<RequestCancelledFailure>());
      expect(failure.details?.type, FailureType.silent);
    });

    test('other Dio errors are unknown', () {
      for (final type in [
        DioExceptionType.unknown,
        DioExceptionType.badCertificate,
      ]) {
        expect(
          _ofType(type).toAdminApiFailure(source: _source),
          isA<UnknownFailure>(),
          reason: type.name,
        );
      }
    });
  });

  group('decoding', () {
    test('format, type and argument errors are invalid responses', () {
      for (final error in <Object>[
        const FormatException('bad'),
        TypeError(),
        ArgumentError('Unexpected JSON property.'),
      ]) {
        expect(
          error.toAdminApiFailure(source: _source),
          isA<InvalidResponseFailure>(),
          reason: error.runtimeType.toString(),
        );
      }
    });

    test('anything else is unknown', () {
      expect(
        StateError('x').toAdminApiFailure(source: _source),
        isA<UnknownFailure>(),
      );
    });
  });
}
