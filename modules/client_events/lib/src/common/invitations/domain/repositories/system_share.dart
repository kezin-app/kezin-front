import 'package:core/core.dart';
import 'package:dartz/dartz.dart';

/// The OS share sheet (BRQ-07 S1): the app sends nothing itself, the person
/// picks the app.
abstract interface class SystemShare {
  /// A share sheet that cannot open is a failure.
  FutureEither<Unit> share({required String text, String? subject});
}
