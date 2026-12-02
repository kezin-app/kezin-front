import 'package:equatable/equatable.dart';

/// A going participant with their Attendance Confirmation (BRQ-05 S4 step 2):
/// display name and avatar only (R11).
class RosterEntry extends Equatable {
  const RosterEntry({
    required this.participationId,
    required this.name,
    required this.confirmed,
    this.avatarUrl,
  });

  final String participationId;
  final String name;

  /// A current confirmation; `none` and `reset` count as unconfirmed.
  final bool confirmed;
  final String? avatarUrl;

  @override
  List<Object?> get props => [participationId, name, confirmed, avatarUrl];
}
