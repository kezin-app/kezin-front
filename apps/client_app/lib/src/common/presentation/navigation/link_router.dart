import 'package:shared/shared.dart';

/// Turns the path of a Kezin link into the route it opens, or null when the
/// pattern does not match. [segments] come without the language prefix.
typedef LinkResolver = ClientRouteContract? Function(List<String> segments);

/// One pattern of the link router (Story 103.8); modules and later epics
/// register theirs, for example Story 106.3 the private link `/i/{token}`.
class LinkPattern {
  const LinkPattern({required this.name, required this.resolve});

  /// `/{prefix}/{id}`: a path of two segments whose first is [prefix] and
  /// whose second is a plain id.
  factory LinkPattern.withId({
    required String name,
    required String prefix,
    required ClientRouteContract Function(String id) contract,
  }) => LinkPattern(
    name: name,
    resolve: (segments) {
      if (segments.length != 2 || segments.first != prefix) return null;
      final id = segments[1];
      return LinkRouter.isPlainId(id) ? contract(id) : null;
    },
  );

  final String name;
  final LinkResolver resolve;
}

/// Resolves the links of Kezin to routes (BRQ-01 S8 step 2, FR-009).
///
/// Only `https` links of [hosts] match; an optional language prefix is
/// ignored; the first matching pattern wins. Anything else resolves to null.
class LinkRouter {
  LinkRouter({List<LinkPattern> patterns = const []})
    : _patterns = List.of(patterns);

  /// The hosts the app is verified for (iOS associated domains, Android
  /// app links).
  static const hosts = {'kezin.kz', 'www.kezin.kz'};

  static const _languages = {'kk', 'ru', 'en'};
  static final _plainId = RegExp(r'^[A-Za-z0-9_-]+$');

  final List<LinkPattern> _patterns;

  static bool isPlainId(String value) => _plainId.hasMatch(value);

  /// Adds [pattern]; patterns registered earlier win.
  void register(LinkPattern pattern) => _patterns.add(pattern);

  ClientRouteContract? resolve(Uri uri) {
    if (uri.scheme != 'https' || !hosts.contains(uri.host.toLowerCase())) {
      return null;
    }
    var segments = uri.pathSegments.where((s) => s.isNotEmpty).toList();
    if (segments.isNotEmpty && _languages.contains(segments.first)) {
      segments = segments.sublist(1);
    }
    if (segments.isEmpty) return null;
    for (final pattern in _patterns) {
      final contract = pattern.resolve(segments);
      if (contract != null) return contract;
    }
    return null;
  }
}
