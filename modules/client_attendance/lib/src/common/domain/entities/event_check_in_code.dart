import 'package:equatable/equatable.dart';

/// The QR validity now (contract `AttendanceQrState`, BRQ-06 R2).
enum EventQrState {
  notYetValid,
  active,
  expired;

  static EventQrState fromKey(String key) => switch (key) {
    'not_yet_valid' => notYetValid,
    'active' => active,
    _ => expired,
  };
}

/// The Organizer's check-in code: an opaque [token] bound to one event, valid
/// from [validFrom] (start - 1 h) to [validTo] (end + 2 h) (BRQ-06 S1 step 1,
/// R2). It carries no location.
class EventCheckInCode extends Equatable {
  const EventCheckInCode({
    required this.token,
    required this.validFrom,
    required this.validTo,
    required this.state,
  });

  final String token;
  final DateTime validFrom;
  final DateTime validTo;
  final EventQrState state;

  @override
  List<Object?> get props => [token, validFrom, validTo, state];
}
