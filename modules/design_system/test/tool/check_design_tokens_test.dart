import 'dart:io';

import 'package:flutter_test/flutter_test.dart';

import '../../tool/check_design_tokens.dart';

void main() {
  late Directory lib;

  setUp(() {
    lib = Directory.systemTemp.createTempSync('check_design_tokens_test');
  });

  tearDown(() {
    lib.deleteSync(recursive: true);
  });

  void write(String path, String source) {
    File('${lib.path}/$path')
      ..createSync(recursive: true)
      ..writeAsStringSync(source);
  }

  int run(StringBuffer out, StringBuffer err) =>
      runDesignTokenCheck(lib, out: out, err: err);

  test('reports path, line and pattern and exits with 1', () {
    write(
      'src/widgets/bad.dart',
      'final a = Color(0xFF000000);\n'
          'final b = Colors.red;\n'
          'final c = Theme.of(context);\n'
          'final d = ColorScheme.fromSeed(seedColor: a);\n',
    );
    final out = StringBuffer();
    final err = StringBuffer();

    expect(run(out, err), 1);
    expect(
      err.toString(),
      allOf(
        contains('lib/src/widgets/bad.dart:1: Color(0x'),
        contains('lib/src/widgets/bad.dart:2: Colors.'),
        contains('lib/src/widgets/bad.dart:3: Theme.of('),
        contains('lib/src/widgets/bad.dart:4: fromSeed'),
      ),
    );
  });

  test('allows literals in token files and lookups in theme files', () {
    write('src/tokens/palette.dart', 'const a = Color(0xFF000000);\n');
    write(
      'src/theme/theme.dart',
      'final a = Colors.transparent;\nfinal b = Theme.of(context);\n',
    );
    write(
      'src/extensions/build_context_kezin_x.dart',
      'final a = Theme.of(context).colorScheme;\n',
    );
    final out = StringBuffer();
    final err = StringBuffer();

    expect(run(out, err), 0);
    expect(err.toString(), isEmpty);
    expect(out.toString(), contains('No design token violations found.'));
  });

  test('rejects hex outside tokens and fromSeed everywhere', () {
    write('src/theme/theme.dart', 'const a = Color(0xFF000000);\n');
    write('src/tokens/palette.dart', 'final s = ColorScheme.fromSeed();\n');
    write(
      'src/extensions/build_context_kezin_x.dart',
      'final a = Colors.red;\n',
    );

    expect(
      findDesignTokenViolations(lib).map((v) => v.toString()),
      unorderedEquals([
        'lib/src/theme/theme.dart:1: Color(0x',
        'lib/src/tokens/palette.dart:1: fromSeed',
        'lib/src/extensions/build_context_kezin_x.dart:1: Colors.',
      ]),
    );
  });

  test('ignores generated code, comments and Kezin names', () {
    write('gen/assets.gen.dart', 'final a = Color(0xFF000000);\n');
    write('src/widgets/model.g.dart', 'final a = Colors.red;\n');
    write(
      'src/widgets/ok.dart',
      '/// Never call Theme.of(context) here.\n'
          'final a = KezinBrandColors.light;\n'
          'final b = context.kezinColors.primary;\n'
          'final c = KezinTheme.of(context);\n',
    );

    expect(findDesignTokenViolations(lib), isEmpty);
  });

  test('exits with 2 when the directory is missing', () {
    final err = StringBuffer();

    expect(
      runDesignTokenCheck(
        Directory('${lib.path}/missing'),
        out: StringBuffer(),
        err: err,
      ),
      2,
    );
    expect(err.toString(), contains('Directory not found'));
  });

  test('the design system lib is clean', () {
    // The working directory is the package or the workspace root,
    // depending on how the tests are started.
    final packageLib =
        [
          Directory('lib'),
          Directory('modules/design_system/lib'),
        ].firstWhere(
          (dir) => File('${dir.path}/design_system.dart').existsSync(),
          orElse: () => fail(
            'design_system lib/ not found from ${Directory.current.path}; '
            'run the tests from the package or the workspace root.',
          ),
        );

    expect(findDesignTokenViolations(packageLib), isEmpty);
  });
}
