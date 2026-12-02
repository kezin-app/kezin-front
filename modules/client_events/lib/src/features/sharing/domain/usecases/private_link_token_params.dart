import 'package:equatable/equatable.dart';

/// The token of a private link. A secret: it is never logged or tracked, and
/// `props` carry it only so the use cases can be compared in tests.
class PrivateLinkTokenParams extends Equatable {
  const PrivateLinkTokenParams(this.token);

  final String token;

  @override
  List<Object?> get props => [token];
}
