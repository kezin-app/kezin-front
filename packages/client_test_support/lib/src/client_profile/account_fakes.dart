import 'package:get_it/get_it.dart';

/// Registers the fakes of `client_profile` for account_status, data_export,
/// delete_account, my_requests and sessions.
///
/// Called by `ClientFakeEnvironment.create` BEFORE the modules start, so
/// register each fake as the implementation of its data-source contract
/// (`await registerFake<Contract>(sl, FakeContract())`):
/// the module then skips its real registration and the real repositories
/// are built on the fake. Do not resolve module classes here; a fake that
/// needs the viewer takes `sl<ClientViewerSession>()`.
///
/// Owned by the client_profile (account) worker: edit only `lib/src/client_profile/**`.
Future<void> registerAccountFakes(GetIt sl) async {
  // The client_profile (account) worker registers its fakes here
}
