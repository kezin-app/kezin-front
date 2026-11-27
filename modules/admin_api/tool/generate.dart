// Regenerates lib/gen/api from openapi/openapi.yaml.
//
// swagger_parser cannot read `unevaluatedProperties` (four
// `AdminUserProfile*View` schemas), so this writes a copy of the contract
// without those lines to .dart_tool/admin_api/openapi.yaml (the
// `schema_path` of swagger_parser.yaml) and then runs swagger_parser on it.
// Arguments are passed through, so `--check` compares without writing.
import 'dart:io';

Future<void> main(List<String> arguments) async {
  final packageRoot = File.fromUri(Platform.script).parent.parent;
  final source = File('${packageRoot.path}/openapi/openapi.yaml');
  final target = File('${packageRoot.path}/.dart_tool/admin_api/openapi.yaml');

  final lines = source.readAsLinesSync().where(
    (line) => line.trim() != 'unevaluatedProperties: false',
  );
  target
    ..createSync(recursive: true)
    ..writeAsStringSync('${lines.join('\n')}\n');

  final process = await Process.start(
    Platform.resolvedExecutable,
    ['run', 'swagger_parser', ...arguments],
    workingDirectory: packageRoot.path,
    mode: ProcessStartMode.inheritStdio,
  );
  exit(await process.exitCode);
}
