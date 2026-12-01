import 'package:core/core.dart';

/// The device photo picker (BRQ-04 S1.2): several images at once, up to
/// `limit`.
abstract interface class EventPhotoPicker {
  /// The chosen images; empty when the Organizer closed the picker.
  FutureEither<List<AppPickedFile>> pick(int limit);
}
