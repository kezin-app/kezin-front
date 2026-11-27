import 'package:shared/shared.dart';

/// The fields of contract `UserAccountResponse` (`GET /v1/users/me`,
/// `users_get_current_user`) that the session needs, mapped onto the
/// existing [User] entity (Story 101.2).
class CurrentUserResponseModel {
  const CurrentUserResponseModel({
    required this.userId,
    required this.status,
    required this.phoneVerified,
    required this.createdAt,
  });

  /// Throws a [FormatException] when a required field is missing or wrong.
  factory CurrentUserResponseModel.fromJson(Map<String, dynamic> json) {
    final userId = json['user_id'];
    final status = json['status'];
    final phoneVerified = json['phone_verified'];
    final createdAt = json['created_at'];
    if (userId is! String ||
        status is! String ||
        phoneVerified is! bool ||
        createdAt is! String) {
      throw const FormatException('Invalid UserAccountResponse');
    }
    return CurrentUserResponseModel(
      userId: userId,
      status: status,
      phoneVerified: phoneVerified,
      createdAt: DateTime.parse(createdAt),
    );
  }

  final String userId;

  /// Contract `AccountStatus`.
  final String status;
  final bool phoneVerified;
  final DateTime createdAt;

  /// Suspended and banned accounts stay [UserStatus.active] until their
  /// full-screen states (Story 101.6).
  User toEntity() => User(
    id: userId,
    email: '',
    role: UserRole.user,
    status: switch (status) {
      'deletion_requested' ||
      'deletion_pending' => UserStatus.deletionRequested,
      'deleted' => UserStatus.deleted,
      _ => UserStatus.active,
    },
    isVerified: phoneVerified,
    createdAt: createdAt,
    isUserDataUploaded: true,
  );
}
