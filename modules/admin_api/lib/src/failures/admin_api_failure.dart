import 'package:core/core.dart';

/// A `/v1/admin` error response (`ErrorResponse`): the stable
/// `details.error_code` and the raw values needed to render it. It carries
/// no message; features map [errorCode] to their own failures and texts.
final class AdminApiFailure extends Failure {
  const AdminApiFailure({
    required super.source,
    required this.statusCode,
    required this.errorCode,
    this.blockedUntil,
    this.retryAt,
    super.details,
  });

  final int statusCode;
  final String errorCode;
  final DateTime? blockedUntil;
  final DateTime? retryAt;

  @override
  List<Object?> get props => [
    ...super.props,
    statusCode,
    errorCode,
    blockedUntil,
    retryAt,
  ];
}
