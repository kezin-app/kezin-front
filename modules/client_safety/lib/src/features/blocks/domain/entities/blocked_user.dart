import 'package:equatable/equatable.dart';

/// A person the user blocked (`BlockEntry`, BRQ-11 S3).
class BlockedUser extends Equatable {
  const BlockedUser({
    required this.userId,
    required this.name,
    required this.blockedAt,
    this.avatarUrl,
  });

  final String userId;
  final String name;
  final String? avatarUrl;
  final DateTime blockedAt;

  @override
  List<Object?> get props => [userId, name, avatarUrl, blockedAt];
}
