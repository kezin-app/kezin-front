part of 'app_versions_bloc.dart';

final class AppVersionsState extends Equatable {
  const AppVersionsState({
    this.status = const StateStatus.initial(),
    this.versions = const AppVersionList(items: []),
  });

  final StateStatus status;

  /// The loaded versions; they stay while a reload runs or fails.
  final AppVersionList versions;

  Failure? get failure => switch (status) {
    ErrorStateStatus(:final failure) => failure,
    _ => null,
  };

  @override
  List<Object?> get props => [status, versions];
}
