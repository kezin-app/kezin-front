import 'package:flutter_test/flutter_test.dart';
// The barrel does not compile until later stories; this file is pure Dart.
import 'package:shared/src/common/media/media_url.dart';

void main() {
  const base = 'https://api.kezin.app/v1/';

  test('an absolute URL passes through', () {
    expect(
      resolveMediaUrl(' https://cdn.kezin.app/a.png ', baseUrl: base),
      'https://cdn.kezin.app/a.png',
    );
  });

  test('a relative URL resolves against the origin of the base URL', () {
    expect(
      resolveMediaUrl('/media/a.png', baseUrl: base),
      'https://api.kezin.app/media/a.png',
    );
    expect(
      resolveMediaUrl('media/a.png', baseUrl: base),
      'https://api.kezin.app/media/a.png',
    );
  });

  test('a blank or missing URL gives null', () {
    expect(resolveMediaUrl(null, baseUrl: base), isNull);
    expect(resolveMediaUrl('', baseUrl: base), isNull);
    expect(resolveMediaUrl('   ', baseUrl: base), isNull);
  });

  test('without a usable base URL a relative URL stays as it is', () {
    expect(resolveMediaUrl('media/a.png'), 'media/a.png');
    expect(resolveMediaUrl('media/a.png', baseUrl: 'not a url'), 'media/a.png');
  });
}
