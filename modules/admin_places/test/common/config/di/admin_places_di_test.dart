import 'package:admin_api/admin_api.dart';
import 'package:admin_places/admin_places.dart';
import 'package:admin_places/src/features/place_form/presentation/blocs/place_photo_upload/place_photo_upload_bloc.dart';
import 'package:core/core.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:get_it/get_it.dart';
import 'package:injectable/injectable.dart' show GetItHelper;
import 'package:mocktail/mocktail.dart';
import 'package:shared/admin_navigation.dart';

class _MockHeadersProvider extends Mock implements ApiRequestHeadersProvider {}

class _MockSession extends Mock implements AdminStaffSessionContract {}

void main() {
  late GetIt getIt;

  // The real modules, without the fakes the screen tests put over the data
  // sources, so a dependency nobody registers is found here.
  setUp(() async {
    getIt = GetIt.asNewInstance()
      ..registerSingleton<Talker>(Talker())
      ..registerSingleton<ApiRequestHeadersProvider>(_MockHeadersProvider())
      ..registerSingleton<AdminStaffSessionContract>(_MockSession());
    final helper = GetItHelper(getIt);
    await AdminApiPackageModule().init(helper);
    await AdminPlacesPackageModule().init(helper);
  });

  tearDown(() => getIt.reset());

  test('the photo upload bloc resolves on the real data sources', () {
    final bloc = getIt<PlacePhotoUploadBloc>();
    addTearDown(bloc.close);

    expect(bloc.state, const PlacePhotoUploadState());
  });
}
