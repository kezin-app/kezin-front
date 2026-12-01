/// Where there is no browser nothing can be downloaded; the Web Admin runs
/// in the browser only, so this is reached by tests and tools.
Future<void> downloadCsv({
  required String fileName,
  required String content,
}) {
  throw UnsupportedError('CSV download needs a browser');
}
