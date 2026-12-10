import 'package:get_it/get_it.dart';

/// Registers the fakes of the `client_attendance` data sources (scanner,
/// check-off, QR).
///
/// Called by `ClientFakeEnvironment.create` BEFORE the modules start, so
/// register each fake as the implementation of its data-source contract
/// (`await registerFake<Contract>(sl, FakeContract())`):
/// the module then skips its real registration and the real repositories
/// are built on the fake. Do not resolve module classes here; a fake that
/// needs the viewer takes `sl<ClientViewerSession>()`.
///
/// Owned by the client_attendance worker: edit only `lib/src/client_attendance/**`.
Future<void> registerClientAttendanceFakes(GetIt sl) async {
  // The client_attendance worker registers its fakes here
}
