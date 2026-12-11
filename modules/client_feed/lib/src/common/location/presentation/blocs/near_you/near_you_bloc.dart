import 'package:bloc_concurrency/bloc_concurrency.dart';
import 'package:client_feed/src/common/location/domain/entities/approximate_location.dart';
import 'package:client_feed/src/common/location/domain/entities/near_you_district.dart';
import 'package:client_feed/src/common/location/domain/entities/near_you_outcome.dart';
import 'package:client_feed/src/common/location/domain/entities/near_you_selection.dart';
import 'package:client_feed/src/common/location/domain/usecases/accept_near_you_explanation_use_case.dart';
import 'package:client_feed/src/common/location/domain/usecases/name_near_you_district_use_case.dart';
import 'package:client_feed/src/common/location/domain/usecases/open_location_settings_use_case.dart';
import 'package:client_feed/src/common/location/domain/usecases/read_near_you_district_use_case.dart';
import 'package:client_feed/src/common/location/domain/usecases/resolve_near_you_use_case.dart';
import 'package:client_feed/src/common/location/domain/usecases/save_near_you_district_use_case.dart';
import 'package:core/core.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:freezed_annotation/freezed_annotation.dart';
import 'package:injectable/injectable.dart';

part 'near_you_bloc.freezed.dart';
part 'near_you_event.dart';
part 'near_you_state.dart';

/// "Near you" of the feed (BRQ-03 S6, BRQ-01 S7): the approximate position
/// after an explanation, or the district the person chose. Maps events to
/// states; each event calls one use case. A tap while a request runs is
/// dropped; a silent check never shows a prompt and never raises an error.
@injectable
class NearYouBloc extends Bloc<NearYouEvent, NearYouState> {
  NearYouBloc(
    this._resolve,
    this._accept,
    this._readDistrict,
    this._saveDistrict,
    this._openSettings,
    this._nameDistrict,
  ) : super(const NearYouState()) {
    on<_Started>(_onStarted, transformer: droppable());
    on<_Tapped>(_onTapped, transformer: droppable());
    on<_Resumed>(_onResumed, transformer: restartable());
    on<_ExplanationAccepted>(_onAccepted, transformer: droppable());
    on<_ExplanationDismissed>(
      (event, emit) => emit(state.copyWith(prompt: NearYouPrompt.none)),
    );
    on<_DistrictPicked>(_onDistrictPicked);
    on<_DistrictChangeRequested>(
      (event, emit) =>
          emit(state.copyWith(prompt: NearYouPrompt.districtPicker)),
    );
    on<_PickerDismissed>(
      (event, emit) => emit(state.copyWith(prompt: NearYouPrompt.none)),
    );
    on<_LanguageChanged>(_onLanguageChanged, transformer: restartable());
    on<_SettingsRequested>(
      (event, emit) => _openSettings(const NoParams()),
      transformer: droppable(),
    );
  }

  final ResolveNearYouUseCase _resolve;
  final AcceptNearYouExplanationUseCase _accept;
  final ReadNearYouDistrictUseCase _readDistrict;
  final SaveNearYouDistrictUseCase _saveDistrict;
  final OpenLocationSettingsUseCase _openSettings;
  final NameNearYouDistrictUseCase _nameDistrict;

  Future<void> _onStarted(_Started event, Emitter<NearYouState> emit) async {
    final district = (await _readDistrict(const NoParams())).getOrElse(
      () => null,
    );
    emit(state.copyWith(district: district));
    await _check(emit, interactive: false);
  }

  Future<void> _onResumed(_Resumed event, Emitter<NearYouState> emit) =>
      _check(emit, interactive: false);

  Future<void> _onTapped(_Tapped event, Emitter<NearYouState> emit) =>
      _check(emit, interactive: true);

  Future<void> _check(
    Emitter<NearYouState> emit, {
    required bool interactive,
  }) async {
    emit(state.copyWith(working: interactive));
    final result = await _resolve(
      ResolveNearYouParams(interactive: interactive),
    );
    _apply(
      emit,
      result.getOrElse(() => const NearYouNeedsDistrict()),
      interactive: interactive,
    );
  }

  Future<void> _onAccepted(
    _ExplanationAccepted event,
    Emitter<NearYouState> emit,
  ) async {
    emit(state.copyWith(prompt: NearYouPrompt.none, working: true));
    final result = await _accept(const NoParams());
    _apply(
      emit,
      result.getOrElse(() => const NearYouNeedsDistrict()),
      interactive: true,
    );
  }

  Future<void> _onDistrictPicked(
    _DistrictPicked event,
    Emitter<NearYouState> emit,
  ) async {
    // Used at once; a storage failure only means it is not remembered.
    emit(
      state.copyWith(
        district: event.district,
        prompt: NearYouPrompt.none,
      ),
    );
    await _saveDistrict(event.district);
  }

  Future<void> _onLanguageChanged(
    _LanguageChanged event,
    Emitter<NearYouState> emit,
  ) async {
    final district = state.district;
    if (district == null) return;
    final result = await _nameDistrict(
      NameNearYouDistrictParams(
        district: district,
        cityId: event.cityId,
        languageCode: event.languageCode,
      ),
    );
    // Another district was picked meanwhile: it is named already.
    if (state.district != district) return;
    result.fold(
      (_) {},
      (named) => emit(state.copyWith(district: named)),
    );
  }

  /// Applies [outcome]. A silent check shows no prompt; a position that is
  /// gone (permission revoked) is dropped and the district or the manual
  /// city is used, without an error (BRQ-01 A17).
  void _apply(
    Emitter<NearYouState> emit,
    NearYouOutcome outcome, {
    required bool interactive,
  }) {
    switch (outcome) {
      case NearYouLocated(:final location):
        emit(
          state.copyWith(
            location: location,
            settingsNeeded: false,
            prompt: NearYouPrompt.none,
            working: false,
          ),
        );
      case NearYouNeedsExplanation():
        emit(
          state.copyWith(
            location: null,
            settingsNeeded: false,
            prompt: NearYouPrompt.explanation,
            working: false,
          ),
        );
      case NearYouNeedsDistrict():
        emit(
          state.copyWith(
            location: null,
            settingsNeeded: false,
            prompt: interactive ? NearYouPrompt.districtPicker : state.prompt,
            working: false,
          ),
        );
      case NearYouNeedsSettings():
        emit(
          state.copyWith(
            location: null,
            settingsNeeded: true,
            // The chosen district stays; without one the person picks now.
            prompt: interactive && state.district == null
                ? NearYouPrompt.districtPicker
                : state.prompt,
            working: false,
          ),
        );
      case NearYouIdle():
        emit(
          state.copyWith(
            location: null,
            settingsNeeded: false,
            working: false,
          ),
        );
    }
  }
}
