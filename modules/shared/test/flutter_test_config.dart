import 'dart:async';

import 'package:flutter_test/flutter_test.dart';

import 'support/kezin_golden_comparator.dart';

/// Runs every test file of `shared` with [KezinGoldenComparator], so golden
/// files stay next to their test and tiny anti-aliasing differences between
/// hosts (macOS, CI Linux) do not fail a golden.
///
/// Goldens use the flutter_test default font (glyphs are boxes); Roboto is
/// deliberately not loaded, so text renders the same on every host.
/// Regenerate them with `fvm flutter test --update-goldens <path>`.
Future<void> testExecutable(FutureOr<void> Function() testMain) async {
  final comparator = goldenFileComparator;
  if (comparator is LocalFileComparator) {
    goldenFileComparator = KezinGoldenComparator(
      comparator.basedir.resolve('golden_test.dart'),
    );
  }
  await testMain();
}
