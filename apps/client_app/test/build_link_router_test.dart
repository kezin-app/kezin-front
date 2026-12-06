import 'package:client_app/src/common/presentation/navigation/build_link_router.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared/shared.dart';

void main() {
  test('an event link opens the event page, in any language (103.2)', () {
    final router = buildLinkRouter();

    expect(
      router.resolve(Uri.parse('https://kezin.kz/e/abc-1')),
      ClientEventsPaths.eventPageOf('abc-1'),
    );
    expect(
      router.resolve(Uri.parse('https://kezin.kz/ru/e/abc-1')),
      ClientEventsPaths.eventPageOf('abc-1'),
    );
  });

  test('a profile link opens the public profile (103.8)', () {
    expect(
      buildLinkRouter().resolve(Uri.parse('https://kezin.kz/u/user-1')),
      ClientProfilePaths.publicProfileOf('user-1'),
    );
  });

  test('a private link opens the private invite (106.3)', () {
    expect(
      buildLinkRouter().resolve(Uri.parse('https://kezin.kz/i/tok-1')),
      ClientEventsPaths.privateInviteOf('tok-1'),
    );
  });

  test('an unknown link resolves to nothing', () {
    expect(
      buildLinkRouter().resolve(Uri.parse('https://kezin.kz/x/abc')),
      isNull,
    );
  });
}
