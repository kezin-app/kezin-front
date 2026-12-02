part of 'scanner_bloc.dart';

@freezed
sealed class ScannerEvent with _$ScannerEvent {
  /// The camera read a code.
  const factory ScannerEvent.codeRead(String token) = ScannerCodeRead;

  /// Back to the viewfinder after a refusal.
  const factory ScannerEvent.restarted() = ScannerRestarted;
}
