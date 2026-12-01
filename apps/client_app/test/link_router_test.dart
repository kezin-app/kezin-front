import 'package:client_app/src/common/presentation/navigation/incoming_links.dart';
import 'package:client_app/src/common/presentation/navigation/link_router.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared/shared.dart';

class _Event extends ClientRouteContract {
  const _Event(this.id);
  final String id;

  @override
  List<Object?> get props => [id];
}

LinkRouter _router() => LinkRouter(
  patterns: [
    LinkPattern.withId(name: 'event', prefix: 'e', contract: _Event.new),
    LinkPattern.withId(
      name: 'profile',
      prefix: 'u',
      contract: ProfileRouteContract.new,
    ),
  ],
);

void main() {
  group('LinkRouter', () {
    test('opens a public event link', () {
      expect(
        _router().resolve(Uri.parse('https://kezin.kz/e/abc-1')),
        const _Event('abc-1'),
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
        expect(router.resolve(Uri.parse(url)), const _Event('x1'), reason: url);
      }
    });

    test('opens a profile link', () {
      expect(
        _router().resolve(Uri.parse('https://kezin.kz/u/u1')),
        const ProfileRouteContract('u1'),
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

    test('the first matching pattern wins and later ones can be added', () {
      final router = LinkRouter()
        ..register(
          LinkPattern.withId(name: 'a', prefix: 'e', contract: _Event.new),
        )
        ..register(
          LinkPattern.withId(
            name: 'b',
            prefix: 'i',
            contract: ProfileRouteContract.new,
          ),
        );
      expect(
        router.resolve(Uri.parse('https://kezin.kz/i/tok')),
        isA<ProfileRouteContract>(),
      );
    });
  });

  group('IncomingLinks', () {
    test('holds a link until ready and opens it once', () {
      final opened = <ClientRouteContract>[];
      final links = IncomingLinks(router: _router(), open: opened.add);

      final uri = Uri.parse('https://kezin.kz/e/a');
      expect(links.observe(uri), uri);
      expect(opened, isEmpty);
      links
        ..markReady()
        ..markReady();
      expect(opened, [const _Event('a')]);
    });

    test('a later link replaces a held one', () {
      final opened = <ClientRouteContract>[];
      IncomingLinks(router: _router(), open: opened.add)
        ..observe(Uri.parse('https://kezin.kz/e/a'))
        ..observe(Uri.parse('https://kezin.kz/e/b'))
        ..markReady();
      expect(opened, [const _Event('b')]);
    });

    test('opens at once when ready; ignores unknown and internal paths', () {
      final opened = <ClientRouteContract>[];
      IncomingLinks(router: _router(), open: opened.add)
        ..markReady()
        ..observe(Uri.parse('/home/profile'))
        ..observe(Uri.parse('https://kezin.kz/ru/almaty'))
        ..observe(Uri.parse('https://kezin.kz/e/c'));
      expect(opened, [const _Event('c')]);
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
  });
}
