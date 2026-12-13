/// Pages of the compliance section that only this module opens. The incident
/// that other modules open is in `AdminCompliancePaths` of `shared`.
abstract final class AdminComplianceNavigationPaths {
  /// The segments below the section's own, in its router.
  static const String homeSegment = '';
  static const String actionLogSegment = 'action-log';
  static const String accessLogSegment = 'access-log';
  static const String legalDocumentsSegment = 'legal-documents';
  static const String legalDocumentSegment = 'legal-documents/:versionId';
  static const String appConfigSegment = 'app-config';
  static const String serverConfigSegment = 'server-config';
  static const String incidentsSegment = 'incidents';

  /// The absolute paths below `/home`.
  static const String actionLog = '/home/compliance/$actionLogSegment';
  static const String accessLog = '/home/compliance/$accessLogSegment';
  static const String legalDocuments =
      '/home/compliance/$legalDocumentsSegment';
  static const String appConfig = '/home/compliance/$appConfigSegment';
  static const String serverConfig = '/home/compliance/$serverConfigSegment';
  static const String incidents = '/home/compliance/$incidentsSegment';

  /// The form of a place in the places section.
  static String placeOf(String placeId) => '/home/places/$placeId';

  static String legalDocumentOf(String versionId) =>
      '$legalDocuments/${Uri.encodeComponent(versionId)}';
}
