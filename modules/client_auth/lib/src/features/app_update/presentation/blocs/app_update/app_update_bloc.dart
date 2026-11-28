import 'package:client_auth/src/features/app_update/domain/entities/app_update.dart';
import 'package:client_auth/src/features/app_update/domain/usecases/dismiss_app_update_use_case.dart';
import 'package:client_auth/src/features/app_update/domain/usecases/load_app_update_use_case.dart';
import 'package:client_auth/src/features/app_update/domain/usecases/open_store_use_case.dart';
import 'package:core/core.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:freezed_annotation/freezed_annotation.dart';
import 'package:injectable/injectable.dart';

part 'app_update_bloc.freezed.dart';
part 'app_update_event.dart';
part 'app_update_state.dart';

/// The app-update notice (BRQ-01 S9): `none`, an optional banner or the
/// mandatory blocking state. Each event calls one use case.
@injectable
class AppUpdateBloc extends Bloc<AppUpdateEvent, AppUpdateState> {
  AppUpdateBloc(this._load, this._dismiss, this._openStore)
    : super(const AppUpdateState()) {
    on<_Started>((event, emit) => _check(emit));
    on<_Resumed>((event, emit) => _check(emit));
    on<_Dismissed>(_onDismissed);
    on<_OpenStoreRequested>(_onOpenStoreRequested);
  }

  final LoadAppUpdateUseCase _load;
  final DismissAppUpdateUseCase _dismiss;
  final OpenStoreUseCase _openStore;

  /// A failed check changes nothing: no banner and no error (S9, AC16).
  Future<void> _check(Emitter<AppUpdateState> emit) async {
    final result = await _load(const NoParams());
    result.fold((_) {}, (update) {
      // The same answer keeps the "Try again" of a failed store launch.
      if (update == state.update) return;
      emit(AppUpdateState(update: update));
    });
  }

  Future<void> _onDismissed(
    _Dismissed event,
    Emitter<AppUpdateState> emit,
  ) async {
    final update = state.update;
    if (update is! AppUpdateOptional) return;
    // The banner goes at once; a write that fails shows it again next time.
    emit(const AppUpdateState());
    await _dismiss(update.latestVersion);
  }

  Future<void> _onOpenStoreRequested(
    _OpenStoreRequested event,
    Emitter<AppUpdateState> emit,
  ) async {
    final storeUrl = switch (state.update) {
      AppUpdateOptional(:final storeUrl) => storeUrl,
      AppUpdateMandatory(:final storeUrl) => storeUrl,
      AppUpdateNone() => null,
    };
    if (state.update is AppUpdateNone) return;
    final result = await _openStore(storeUrl);
    emit(state.copyWith(storeFailed: result.isLeft()));
  }
}
