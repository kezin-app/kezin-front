import 'package:core/core.dart';

/// The device gallery picker of the screenshots (BRQ-11 S1 step 2).
abstract interface class EvidencePicker {
  /// Up to [limit] images; empty when the user cancels.
  FutureEither<List<AppPickedFile>> pick(int limit);
}
