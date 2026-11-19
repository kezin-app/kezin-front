import 'dart:io';

/// Fails when a file of this package's `lib/` holds a visual literal or a
/// direct theme lookup outside the token and theme files.
///
/// Run from the package directory: `dart run tool/check_design_tokens.dart`.
/// With no argument it scans the `lib/` next to this `tool/`; pass a path to
/// scan another `lib/`.
void main(List<String> arguments) {
  final lib = arguments.isEmpty
      ? Directory.fromUri(Platform.script.resolve('../lib/'))
      : Directory(arguments.first);
  exitCode = runDesignTokenCheck(lib, out: stdout, err: stderr);
}

/// A forbidden pattern and the `lib/`-relative path prefixes where it is
/// allowed.
final class DesignTokenRule {
  const DesignTokenRule(this.label, this.pattern, this.allowedIn);

  final String label;
  final Pattern pattern;
  final List<String> allowedIn;

  bool allows(String relativePath) => allowedIn.any(relativePath.startsWith);
}

final class DesignTokenViolation {
  const DesignTokenViolation(this.path, this.line, this.label);

  /// Path relative to the scanned `lib/`, with forward slashes.
  final String path;
  final int line;
  final String label;

  @override
  String toString() => 'lib/$path:$line: $label';
}

const _tokens = 'src/tokens/';
const _theme = 'src/theme/';
const _accessors = 'src/extensions/build_context_kezin_x.dart';

final designTokenRules = <DesignTokenRule>[
  DesignTokenRule('Color(0x', RegExp(r'\bColor\(0x'), const [_tokens]),
  DesignTokenRule('Colors.', RegExp(r'\bColors\.'), const [_tokens, _theme]),
  DesignTokenRule(
    'Theme.of(',
    RegExp(r'\bTheme\.of\('),
    const [_theme, _accessors],
  ),
  DesignTokenRule('fromSeed', RegExp(r'\bfromSeed\b'), const []),
];

List<DesignTokenViolation> findDesignTokenViolations(Directory lib) {
  final root = lib.absolute.uri.path;
  final violations = <DesignTokenViolation>[];

  final files =
      lib
          .listSync(recursive: true, followLinks: false)
          .whereType<File>()
          .where((file) => file.path.endsWith('.dart'))
          .toList()
        ..sort((a, b) => a.path.compareTo(b.path));

  for (final file in files) {
    final relativePath = file.absolute.uri.path.substring(root.length);
    if (_isGenerated(relativePath)) continue;

    final lines = file.readAsLinesSync();
    for (var index = 0; index < lines.length; index++) {
      final line = lines[index];
      if (line.trimLeft().startsWith('//')) continue;

      for (final rule in designTokenRules) {
        if (rule.allows(relativePath)) continue;
        if (rule.pattern.allMatches(line).isEmpty) continue;
        violations.add(
          DesignTokenViolation(relativePath, index + 1, rule.label),
        );
      }
    }
  }
  return violations;
}

/// Prints the result and returns the process exit code: 0 when clean, 1 on
/// violations, 2 when [lib] does not exist.
int runDesignTokenCheck(
  Directory lib, {
  required StringSink out,
  required StringSink err,
}) {
  if (!lib.existsSync()) {
    err.writeln('Directory not found: ${lib.path}');
    return 2;
  }

  final violations = findDesignTokenViolations(lib);
  if (violations.isEmpty) {
    out.writeln('No design token violations found.');
    return 0;
  }

  err.writeln('Design token violations found:');
  violations.forEach(err.writeln);
  err.writeln(
    'Read colors through context.kezin* and put visual values in '
    'lib/src/tokens.',
  );
  return 1;
}

bool _isGenerated(String relativePath) =>
    relativePath.startsWith('gen/') ||
    RegExp(r'\.(?:g|gr|freezed|config)\.dart$').hasMatch(relativePath);
