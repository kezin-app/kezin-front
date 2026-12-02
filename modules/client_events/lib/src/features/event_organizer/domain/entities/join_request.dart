import 'package:equatable/equatable.dart';

/// A pending request to join an Approval event (BRQ-05 S2): display name and
/// avatar only (R11); the list never says whether the person is under a
/// reliability restriction (BRQ-02 R4).
class JoinRequest extends Equatable {
  const JoinRequest({
    required this.participationId,
    required this.name,
    this.avatarUrl,
    this.requestedAt,
  });

  final String participationId;
  final String name;
  final String? avatarUrl;
  final DateTime? requestedAt;

  @override
  List<Object?> get props => [participationId, name, avatarUrl, requestedAt];
}
