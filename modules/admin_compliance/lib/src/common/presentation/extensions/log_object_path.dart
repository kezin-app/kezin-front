import 'package:admin_compliance/src/common/config/constants/admin_compliance_navigation_paths.dart';
import 'package:shared/admin_navigation.dart';

/// The page of the object a log entry is about, or null when the admin has no
/// page for that type (or the entry names no object). A case link keeps the
/// profile and the event card in the view of that case.
String? logObjectPath(String objectType, String? objectId, {String? caseId}) {
  if (objectId == null) return null;
  return switch (objectType) {
    'user' => AdminUsersPaths.profileOf(objectId, caseId: caseId),
    'event' => AdminEventsPaths.eventOf(objectId, caseId: caseId),
    'report_case' => AdminModerationPaths.caseOf(objectId),
    'incident' => AdminCompliancePaths.incidentOf(objectId),
    'place' => AdminComplianceNavigationPaths.placeOf(objectId),
    'legal_document_version' => AdminComplianceNavigationPaths.legalDocumentOf(
      objectId,
    ),
    _ => null,
  };
}

/// The case of an entry, unless the object link already is that case.
String? logCasePath(String objectType, String? caseId) =>
    caseId == null || objectType == 'report_case'
    ? null
    : AdminModerationPaths.caseOf(caseId);
