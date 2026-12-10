// The contract of the data source lives in the module's src/.
// ignore_for_file: implementation_imports

import 'package:client_notifications/src/features/notification_settings/data/datasources/notification_settings_remote_data_source.dart';
import 'package:client_test_support/src/client_notifications/fake_notification_settings_remote_data_source.dart';
import 'package:client_test_support/src/testing/client_viewer.dart';
import 'package:client_test_support/src/testing/fake_aware_get_it_helper.dart';
import 'package:get_it/get_it.dart';

export 'package:client_test_support/src/client_notifications/fake_notification_settings_remote_data_source.dart';

/// Registers the fakes of the `client_notifications` data sources. Written
/// so far: the notification settings (the proof screen of the package); the
/// notification center and the push data sources are not faked yet.
///
/// Called by `ClientFakeEnvironment.create` BEFORE the modules start, so
/// register each fake as the implementation of its data-source contract
/// (`await registerFake<Contract>(sl, FakeContract())`):
/// the module then skips its real registration and the real repositories
/// are built on the fake. Do not resolve module classes here; a fake that
/// needs the viewer takes `sl<ClientViewerSession>()`.
///
/// Owned by the client_notifications worker: edit only
/// `lib/src/client_notifications/**`.
Future<void> registerClientNotificationsFakes(GetIt sl) async {
  await registerFake<NotificationSettingsRemoteDataSource>(
    sl,
    FakeNotificationSettingsRemoteDataSource(sl<ClientViewerSession>()),
  );
  // The client_notifications worker registers its other fakes here.
}
