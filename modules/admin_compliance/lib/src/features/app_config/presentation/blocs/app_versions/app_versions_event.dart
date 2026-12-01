part of 'app_versions_bloc.dart';

sealed class AppVersionsEvent extends Equatable {
  const AppVersionsEvent();

  @override
  List<Object?> get props => const [];
}

final class AppVersionsStartedEvent extends AppVersionsEvent {
  const AppVersionsStartedEvent();
}

/// Read the versions again (after one was saved or a failure).
final class AppVersionsRefreshedEvent extends AppVersionsEvent {
  const AppVersionsRefreshedEvent();
}
