part of 'private_link_bloc.dart';

@freezed
sealed class PrivateLinkEvent with _$PrivateLinkEvent {
  /// Reads the active link (also the retry of a failed read).
  const factory PrivateLinkEvent.started() = PrivateLinkStarted;

  const factory PrivateLinkEvent.createPressed() = PrivateLinkCreatePressed;

  const factory PrivateLinkEvent.limitsSaved(PrivateLinkLimits limits) =
      PrivateLinkLimitsSaved;

  const factory PrivateLinkEvent.regenerated() = PrivateLinkRegenerated;

  const factory PrivateLinkEvent.revoked() = PrivateLinkRevoked;
}
