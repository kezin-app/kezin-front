import 'package:flutter_test/flutter_test.dart';
import 'package:shared/shared.dart';

void main() {
  const repository = SeededCatalogRepository();

  test('Almaty is the only and default city, with the backend id', () async {
    final result = await repository.cities(languageCode: 'en');

    expect(result.getOrElse(() => throw StateError('failed')), const [
      CatalogCity(
        // uuid5(NAMESPACE_URL, 'kezin:catalogs:city:almaty').
        id: '2a28dc09-fb56-53ec-ad97-5bca5d84256a',
        slug: 'almaty',
        name: 'Almaty',
        isDefault: true,
      ),
    ]);
  });

  test('names fall back to Russian', () async {
    final result = await repository.cities(languageCode: 'de');

    expect(
      result.getOrElse(() => throw StateError('failed')).single.name,
      'Алматы',
    );
  });

  test('the seed has no categories yet', () async {
    final result = await repository.categories(languageCode: 'ru');

    expect(result.getOrElse(() => throw StateError('failed')), isEmpty);
  });
}
