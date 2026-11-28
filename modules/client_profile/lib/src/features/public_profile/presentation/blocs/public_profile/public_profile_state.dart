part of 'public_profile_bloc.dart';

@freezed
sealed class PublicProfileState with _$PublicProfileState {
  const factory PublicProfileState({
    @Default(StateStatus.initial()) StateStatus status,

    /// Set only with a successful load.
    PublicProfile? profile,
  }) = _PublicProfileState;
}
