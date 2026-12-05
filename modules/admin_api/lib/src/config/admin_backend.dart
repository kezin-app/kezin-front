/// Which implementation of the admin data sources the app registers.
///
/// A data source that has a real backend endpoint has two registrations in
/// its module: the generated-client one for [realEnvironment] and the seeded
/// fake for [fakeEnvironment]. The app starts the dependency container with
/// [environment], so the real client is used by default and
/// `--dart-define=USE_FAKE_BACKEND=true` (or `"USE_FAKE_BACKEND": true` in the
/// config file) keeps the fakes for offline work. Tests start the modules
/// with [fakeEnvironment]. A data source with no backend endpoint yet has
/// only a fake and no environment, so it is always registered.
abstract final class AdminBackend {
  /// Environment of the registrations that call the real `/v1/admin` backend.
  static const realEnvironment = 'real';

  /// Environment of the seeded in-memory registrations.
  static const fakeEnvironment = 'fake';

  /// `true` when the build was made with `USE_FAKE_BACKEND=true`.
  static const useFakeBackend = bool.fromEnvironment('USE_FAKE_BACKEND');

  /// The environment the app passes to the dependency container.
  static const environment = useFakeBackend ? fakeEnvironment : realEnvironment;
}
