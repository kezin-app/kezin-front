part of 'scanner_bloc.dart';

/// Where the scanner is.
enum ScannerPhase {
  /// The viewfinder looks for a code.
  scanning,

  /// A code was read and is being sent.
  checking,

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
  }) = _ScannerState;
}
