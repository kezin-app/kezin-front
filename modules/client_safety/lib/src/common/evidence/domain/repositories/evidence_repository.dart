import 'package:core/core.dart';

/// Uploads the screenshots of a report or an appeal (media purpose
/// `report_evidence`, at most 5 MB each; BRQ-11 S1 step 2).
abstract interface class EvidenceRepository {
  /// Uploads [file] and returns its media id.
  FutureEither<String> upload(AppPickedFile file);
}
