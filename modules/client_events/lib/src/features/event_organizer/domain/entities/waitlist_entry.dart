import 'package:equatable/equatable.dart';

/// A waiting person in promotion order (BRQ-05 S3, A5, R4).
class WaitlistEntry extends Equatable {
  const WaitlistEntry({
    required this.entryId,
    required this.position,
    required this.name,
    this.avatarUrl,
  });

  final String entryId;
  final int position;
  final String name;
  final String? avatarUrl;

  @override
  List<Object?> get props => [entryId, position, name, avatarUrl];
}
