// The contracts of the data sources live in the modules' src/.
// ignore_for_file: implementation_imports

import 'package:client_auth/src/features/app_update/data/datasources/app_config_remote_data_source.dart';
import 'package:client_auth/src/features/risk_acknowledgment/data/datasources/risk_acknowledgment_remote_data_source.dart';
import 'package:client_profile/src/features/profile/data/datasources/user_profile_remote_data_source.dart';
import 'package:client_test_support/src/client_auth/fake_app_config_remote_data_source.dart';
import 'package:client_test_support/src/client_auth/fake_risk_acknowledgment_remote_data_source.dart';
import 'package:client_test_support/src/client_auth/fake_user_profile_remote_data_source.dart';
import 'package:client_test_support/src/testing/client_viewer.dart';
import 'package:client_test_support/src/testing/fake_aware_get_it_helper.dart';
import 'package:get_it/get_it.dart';

export 'package:client_test_support/src/client_auth/fake_app_config_remote_data_source.dart';
export 'package:client_test_support/src/client_auth/fake_risk_acknowledgment_remote_data_source.dart';
export 'package:client_test_support/src/client_auth/fake_user_profile_remote_data_source.dart';

/// Registers the fakes of `client_auth` that the environment needs to set
/// the viewer, and the app configuration:
///
/// - `UserProfileRemoteDataSource` (the current user, sign-out): the viewer;
/// - `RiskAcknowledgmentRemoteDataSource`: the risk-acknowledgment state;
/// - `AppConfigRemoteDataSource`: no update, no maintenance.
///
/// The sign-in, registration, phone-verification and legal-document data
/// sources are not faked yet: the `client_auth` worker adds them here (until
/// then they answer offline).
///
/// Called by `ClientFakeEnvironment.create` BEFORE the modules start. Owned
/// by the `client_auth` worker: edit only `lib/src/client_auth/**`.
Future<void> registerClientAuthFakes(GetIt sl) async {
  final session = sl<ClientViewerSession>();
  await registerFake<UserProfileRemoteDataSource>(
    sl,
    FakeUserProfileRemoteDataSource(session),
  );
  await registerFake<RiskAcknowledgmentRemoteDataSource>(
    sl,
    FakeRiskAcknowledgmentRemoteDataSource(session),
  );
  await registerFake<AppConfigRemoteDataSource>(
    sl,
    FakeAppConfigRemoteDataSource(),
  );
  // The client_auth worker registers its other fakes here.
}
