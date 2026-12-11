import 'package:client_app/src/common/presentation/navigation/incoming_links.dart';
import 'package:client_app/src/common/presentation/navigation/link_router.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared/shared.dart';

LinkRouter _router() => LinkRouter(
  patterns: [
    LinkPattern.withId(
      name: 'event',
      prefix: 'e',
      path: ClientEventsPaths.eventPageOf,
    ),
    LinkPattern.withId(
      name: 'profile',
      prefix: 'u',
      path: ClientProfilePaths.publicProfileOf,
    ),
  ],
);

void main() {
  group('LinkRouter', () {
    test('opens a public event link', () {
      expect(
        _router().resolve(Uri.parse('https://kezin.kz/e/abc-1')),
        ClientEventsPaths.eventPageOf('abc-1'),
      );
    });

    test('accepts www, a language prefix, a slash, query and fragment', () {
      final router = _router();
      for (final url in [
        'https://www.kezin.kz/e/x1',
        'https://kezin.kz/ru/e/x1',
        'https://kezin.kz/kk/e/x1/',
        'https://kezin.kz/en/e/x1?utm=a#b',
      ]) {
        expect(
          router.resolve(Uri.parse(url)),
          ClientEventsPaths.eventPageOf('x1'),
          reason: url,
        );
      }
    });

    test('opens a profile link', () {
      expect(
        _router().resolve(Uri.parse('https://kezin.kz/u/u1')),
        ClientProfilePaths.publicProfileOf('u1'),
      );
    });

    test('ignores links it does not know', () {
      final router = _router();
      for (final url in [
        'https://kezin.kz/e/',
        'https://kezin.kz/e/a/b',
        'https://kezin.kz/e/a%20b',
        'https://kezin.kz/ru/almaty',
        'https://kezin.kz/',
        'http://kezin.kz/e/a',
        'https://other.kz/e/a',
        'kezin://e/a',
        '/home/profile',
      ]) {
        expect(router.resolve(Uri.parse(url)), isNull, reason: url);
      }
    });

    test('the first matching pattern wins', () {
      final router = LinkRouter(
        patterns: [
          LinkPattern.withId(
            name: 'a',
            prefix: 'e',
            path: ClientEventsPaths.eventPageOf,
          ),
          LinkPattern.withId(
            name: 'b',
            prefix: 'e',
            path: ClientProfilePaths.publicProfileOf,
          ),
        ],
      );
      expect(
        router.resolve(Uri.parse('https://kezin.kz/e/tok')),
        ClientEventsPaths.eventPageOf('tok'),
      );
    });
  });

  group('LinkRouter.kezin', () {
    test('an event link opens the event page, in any language (103.2)', () {
      final router = LinkRouter.kezin();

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
        LinkRouter.kezin().resolve(Uri.parse('https://kezin.kz/u/user-1')),
        ClientProfilePaths.publicProfileOf('user-1'),
      );
    });

    test('a private link opens the private invite (106.3)', () {
      expect(
        LinkRouter.kezin().resolve(Uri.parse('https://kezin.kz/i/tok-1')),
        ClientEventsPaths.privateInviteOf('tok-1'),
      );
    });

    test('an unknown link resolves to nothing', () {
      expect(
        LinkRouter.kezin().resolve(Uri.parse('https://kezin.kz/x/abc')),
        isNull,
      );
    });
  });

  group('IncomingLinks', () {
    test('holds a link until ready and opens it once', () {
      final opened = <String>[];
      final links = IncomingLinks(router: _router(), open: opened.add);

      final uri = Uri.parse('https://kezin.kz/e/a');
      expect(links.observe(uri), uri);
      expect(opened, isEmpty);
      links
        ..markReady()
        ..markReady();
      expect(opened, [ClientEventsPaths.eventPageOf('a')]);
    });

    test('a later link replaces a held one', () {
      final opened = <String>[];
      IncomingLinks(router: _router(), open: opened.add)
        ..observe(Uri.parse('https://kezin.kz/e/a'))
        ..observe(Uri.parse('https://kezin.kz/e/b'))
        ..markReady();
      expect(opened, [ClientEventsPaths.eventPageOf('b')]);
    });

    test('opens at once when ready; ignores unknown and internal paths', () {
      final opened = <String>[];
      IncomingLinks(router: _router(), open: opened.add)
        ..markReady()
        ..observe(Uri.parse('/home/profile'))
        ..observe(Uri.parse('https://kezin.kz/ru/almaty'))
        ..observe(Uri.parse('https://kezin.kz/e/c'));
      expect(opened, [ClientEventsPaths.eventPageOf('c')]);
    });

    test('an opener failure is reported, not thrown', () {
      final errors = <Object>[];
      final links = IncomingLinks(
        router: _router(),
        open: (_) => throw StateError('x'),
        onError: (error, _) => errors.add(error),
      )..markReady();
      expect(
        () => links.observe(Uri.parse('https://kezin.kz/e/a')),
        returnsNormally,
      );
      expect(errors, hasLength(1));
    });

    test('a tapped push is held until ready, then opened once', () {
      final opened = <String>[];
      final path = ClientEventsPaths.eventPageOf('p1');
      final links = IncomingLinks(router: _router(), open: opened.add)
        ..open(path);
      expect(opened, isEmpty);

      links
        ..markReady()
        ..markReady();
      expect(opened, [path]);

      links.open(path);
      expect(opened, [path, path]);
    });

    test('a failing push opener is reported, not thrown', () {
      final errors = <Object>[];
      IncomingLinks(
          router: _router(),
          open: (_) => throw StateError('x'),
          onError: (error, _) => errors.add(error),
        )
        ..markReady()
        ..open(ClientEventsPaths.eventPageOf('p1'));
      expect(errors, hasLength(1));
    });
  });
}
