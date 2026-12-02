import 'package:bloc_concurrency/bloc_concurrency.dart';
import 'package:client_attendance/src/common/domain/entities/scan_result.dart';
import 'package:client_attendance/src/features/scanner/domain/usecases/join_and_check_in_use_case.dart';
import 'package:client_attendance/src/features/scanner/domain/usecases/submit_scan_use_case.dart';
import 'package:core/core.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:freezed_annotation/freezed_annotation.dart';
import 'package:injectable/injectable.dart';
import 'package:shared/shared.dart';

part 'scanner_bloc.freezed.dart';
part 'scanner_event.dart';
part 'scanner_state.dart';

/// The in-app scanner of one event (BRQ-06 S1 steps 2-3): maps events to
/// states and calls one use case. A code read while another is being sent is
/// dropped, so one scan is one request.
@injectable
class ScannerBloc extends Bloc<ScannerEvent, ScannerState> {
  ScannerBloc(
    @factoryParam this.eventId,
    @factoryParam this.userId,
    this._submitScan,
    this._joinAndCheckIn,
  ) : super(const ScannerState()) {
    on<ScannerCodeRead>(_onCodeRead, transformer: droppable());
    on<ScannerJoinConfirmed>(_onJoinConfirmed, transformer: droppable());
    on<ScannerRestarted>((event, emit) => emit(const ScannerState()));
  }

  /// The event the user expects (the path event of the scan).
  final String eventId;

  /// The signed-in user; a queued scan is kept under this id.
  final String userId;

  final SubmitScanUseCase _submitScan;
  final JoinAndCheckInUseCase _joinAndCheckIn;

  Future<void> _onCodeRead(
    ScannerCodeRead event,
    Emitter<ScannerState> emit,
  ) async {
    if (state.phase != ScannerPhase.scanning) return;
    emit(const ScannerState(phase: ScannerPhase.checking));
    final result = await _submitScan(
      SubmitScanParams(userId: userId, eventId: eventId, token: event.token),
    );
    result.fold(
      (failure) =>
          emit(ScannerState(phase: ScannerPhase.refused, failure: failure)),
      (scan) => emit(
        scan.outcome == ScanOutcome.joinAvailable
            ? ScannerState(phase: ScannerPhase.joinOffer, token: event.token)
            : ScannerState(phase: ScannerPhase.done, outcome: scan.outcome),
      ),
    );
  }

  Future<void> _onJoinConfirmed(
    ScannerJoinConfirmed event,
    Emitter<ScannerState> emit,
  ) async {
    final token = state.token;
    if (state.phase != ScannerPhase.joinOffer || token == null) return;
    emit(ScannerState(phase: ScannerPhase.checking, token: token));
    final result = await _joinAndCheckIn(
      JoinAndCheckInParams(eventId: eventId, token: token, gate: event.gate),
    );
    result.fold(
      (failure) =>
          emit(ScannerState(phase: ScannerPhase.refused, failure: failure)),
      (scan) => emit(
        scan.outcome == ScanOutcome.joinDeclined
            ? ScannerState(phase: ScannerPhase.joinOffer, token: token)
            : ScannerState(phase: ScannerPhase.done, outcome: scan.outcome),
      ),
    );
  }
}
