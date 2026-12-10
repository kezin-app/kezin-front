import 'dart:async';

import 'package:client_feed/gen/l10n/client_feed_localizations.dart';
import 'package:client_feed/src/common/location/data/api/kezin_catalog_districts_api.dart';
import 'package:client_feed/src/common/location/data/datasources/districts_remote_data_source.dart';
import 'package:client_feed/src/common/location/data/repositories/districts_repository_impl.dart';
import 'package:client_feed/src/common/location/domain/entities/near_you_district.dart';
import 'package:client_feed/src/common/location/domain/repositories/districts_repository.dart';
import 'package:client_feed/src/common/location/domain/usecases/list_near_you_districts_use_case.dart';
import 'package:client_feed/src/common/location/presentation/blocs/district_picker/district_picker_bloc.dart';
import 'package:client_feed/src/common/location/presentation/widgets/district_picker_sheet.dart';
import 'package:core/core.dart' hide PaginationMeta;
import 'package:dartz/dartz.dart';
import 'package:design_system/design_system.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:mocktail/mocktail.dart';
import 'package:shared/shared.dart';

import '../../../../design_system/test/support/package_assets.dart';

class _MockRemote extends Mock implements DistrictsRemoteDataSource {}

class _MockDistricts extends Mock implements DistrictsRepository {}

class _MockAnalyticsProvider extends Mock implements AnalyticsProvider {}

CatalogDistrict _district(String id, String name) => CatalogDistrict(
  id: id,
  cityId: 'city',
  slug: name.toLowerCase(),
  name: name,
  center: const GeoPoint(lat: 43.2, lng: 76.9),
);

void main() {
  usePackageAssets();

  setUpAll(() {
    registerFallbackValue(const AnalyticsEvent(name: 'fallback'));
  });

  setUp(() {
    final analytics = _MockAnalyticsProvider();
    when(() => analytics.track(any())).thenAnswer((_) async {});
    Analytics.initialize([analytics]);
    addTearDown(() => Analytics.initialize([]));
  });

  test('the repository maps the contract districts', () async {
    final remote = _MockRemote();
    when(
      () => remote.list(
        cityId: any(named: 'cityId'),
        languageCode: any(named: 'languageCode'),
      ),
    ).thenAnswer(
      (_) async => CatalogDistrictPageResponse(
        items: [_district('d1', 'Almaly'), _district('d2', 'Auezov')],
        pagination: const PaginationMeta(
          page: 1,
          limit: 100,
          totalItems: 2,
          totalPages: 1,
          hasNext: false,
          hasPrevious: false,
        ),
      ),
    );

    final result = await DistrictsRepositoryImpl(
      remote,
    ).list(cityId: 'city', languageCode: 'en');

    expect(result.getOrElse(() => const []), const [
      NearYouDistrict(id: 'd1', name: 'Almaly'),
      NearYouDistrict(id: 'd2', name: 'Auezov'),
    ]);
  });

  test('a broken response is a failure, not a crash', () async {
    final remote = _MockRemote();
    when(
      () => remote.list(
        cityId: any(named: 'cityId'),
        languageCode: any(named: 'languageCode'),
      ),
    ).thenAnswer((_) async => throw const FormatException('bad'));

    final result = await DistrictsRepositoryImpl(
      remote,
    ).list(cityId: 'city', languageCode: 'en');

    expect(result.isLeft(), isTrue);
  });

  group('DistrictPickerSheet', () {
    late _MockDistricts districts;
    var fail = true;

    setUp(() {
      districts = _MockDistricts();
      fail = true;
      when(
        () => districts.list(
          cityId: any(named: 'cityId'),
          languageCode: any(named: 'languageCode'),
        ),
      ).thenAnswer(
        (_) async => fail
            ? const Left(UnknownFailure(source: 'test'))
            : const Right([
                NearYouDistrict(id: 'd1', name: 'Almaly'),
                NearYouDistrict(id: 'd2', name: 'Auezov'),
              ]),
      );
    });

    Future<void> wait(WidgetTester tester) async {
      await tester.runAsync(
        () => Future<void>.delayed(const Duration(milliseconds: 20)),
      );
      await tester.pump(const Duration(milliseconds: 400));
    }

    testWidgets('shows the districts and returns the chosen one', (
      tester,
    ) async {
      fail = false;
      tester.view.physicalSize = const Size(600, 1600);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.reset);
      NearYouDistrict? chosen;
      var closed = false;
      await tester.pumpWidget(
        MaterialApp(
          theme: KezinTheme.light(),
          localizationsDelegates: const [
            ...GlobalMaterialLocalizations.delegates,
            ClientFeedLocalizations.delegate,
            DesignSystemLocalizations.delegate,
            SharedLocalizations.delegate,
          ],
          supportedLocales: ClientFeedLocalizations.supportedLocales,
          home: Builder(
            builder: (context) => TextButton(
              onPressed: () async {
                chosen = await DistrictPickerSheet.show(
                  context,
                  cityId: 'city',
                  create: () => DistrictPickerBloc(
                    ListNearYouDistrictsUseCase(districts),
                  ),
                );
                closed = true;
              },
              child: const Text('open'),
            ),
          ),
        ),
      );
      await tester.tap(find.text('open'));
      await tester.pump(const Duration(milliseconds: 400));
      await wait(tester);

      expect(find.text('Choose a district'), findsOneWidget);
      expect(find.text('Almaly'), findsOneWidget);
      await tester.tap(find.text('Auezov'));
      await tester.pump(const Duration(milliseconds: 400));
      await tester.pump(const Duration(milliseconds: 400));

      expect(closed, isTrue);
      expect(chosen, const NearYouDistrict(id: 'd2', name: 'Auezov'));
    });

    testWidgets('a failure shows Retry that loads again', (tester) async {
      tester.view.physicalSize = const Size(600, 1600);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.reset);
      await tester.pumpWidget(
        MaterialApp(
          theme: KezinTheme.light(),
          localizationsDelegates: const [
            ...GlobalMaterialLocalizations.delegates,
            ClientFeedLocalizations.delegate,
            DesignSystemLocalizations.delegate,
            SharedLocalizations.delegate,
          ],
          supportedLocales: ClientFeedLocalizations.supportedLocales,
          home: Builder(
            builder: (context) => TextButton(
              onPressed: () => unawaited(
                DistrictPickerSheet.show(
                  context,
                  cityId: 'city',
                  create: () => DistrictPickerBloc(
                    ListNearYouDistrictsUseCase(districts),
                  ),
                ),
              ),
              child: const Text('open'),
            ),
          ),
        ),
      );
      await tester.tap(find.text('open'));
      await tester.pump(const Duration(milliseconds: 400));
      await wait(tester);

      expect(find.text('Could not load districts'), findsOneWidget);
      fail = false;
      await tester.tap(find.text('Try again'));
      await wait(tester);

      expect(find.text('Almaly'), findsOneWidget);
    });
  });
}
