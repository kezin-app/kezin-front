part of 'scanner_bloc.dart';

@freezed
sealed class ScannerEvent with _$ScannerEvent {
  /// The camera read a code.
  const factory ScannerEvent.codeRead(String token) = ScannerCodeRead;

  /// The user confirmed «Записаться и отметиться» (BRQ-05 A13); [gate] runs
  /// the checks before the first join.
  const factory ScannerEvent.joinConfirmed(BeforeFirstJoinGate gate) =
      ScannerJoinConfirmed;

  /// Back to the viewfinder after a refusal.
  const factory ScannerEvent.restarted() = ScannerRestarted;
}
