import 'package:equatable/equatable.dart';

/// The answer to releasing unconfirmed participants (BRQ-05 S4 step 3).
class ReleaseResult extends Equatable {
  const ReleaseResult({required this.released, required this.promoted});

  final int released;

  /// People moved from the waitlist into the freed seats, in order.
  final int promoted;

  @override
  List<Object?> get props => [released, promoted];
}
