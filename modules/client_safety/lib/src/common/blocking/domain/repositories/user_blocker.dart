import 'package:core/core.dart';
import 'package:dartz/dartz.dart';

/// Blocks a person from another feature of the module: "Also block this
/// user" of a message report (BRQ-09 S2 step 1, A8). The `blocks` feature
/// implements it; blocking is never part of the report itself (BRQ-11 R6).
abstract interface class UserBlocker {
  FutureEither<Unit> block(String userId);
}
