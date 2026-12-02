part of 'scanner_bloc.dart';

/// Where the scanner is.
enum ScannerPhase {
  /// The viewfinder looks for a code.
  scanning,

  /// A code was read and is being sent.
  checking,

  /// A non-participant may join and check in with one action (BRQ-05 A13).
  joinOffer,

  /// The scan has an [ScannerState.outcome].
  done,

  /// The scan was refused or failed ([ScannerState.failure]).
  refused,
}

@freezed
sealed class ScannerState with _$ScannerState {
  const factory ScannerState({
    @Default(ScannerPhase.scanning) ScannerPhase phase,
    ScanOutcome? outcome,
    Failure? failure,

    /// The code read while [ScannerPhase.joinOffer] waits for the answer.
    String? token,
  }) = _ScannerState;
}
