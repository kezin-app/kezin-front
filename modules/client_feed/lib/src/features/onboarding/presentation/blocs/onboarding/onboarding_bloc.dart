import 'package:bloc_concurrency/bloc_concurrency.dart';
import 'package:client_feed/src/features/onboarding/domain/entities/onboarding_data.dart';
import 'package:client_feed/src/features/onboarding/domain/usecases/finish_onboarding_use_case.dart';
import 'package:client_feed/src/features/onboarding/domain/usecases/load_onboarding_use_case.dart';
import 'package:core/core.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:freezed_annotation/freezed_annotation.dart';
import 'package:injectable/injectable.dart';
import 'package:shared/shared.dart';

part 'onboarding_bloc.freezed.dart';
part 'onboarding_event.dart';
part 'onboarding_state.dart';

/// The optional guest onboarding (BRQ-01 S1 steps 1–2): a city (default
/// Almaty) and interests, or "Skip". Maps events to states; each event calls
/// one use case. A second tap while the choices are saved is dropped.
@injectable
class OnboardingBloc extends Bloc<OnboardingEvent, OnboardingState> {
  OnboardingBloc(this._load, this._finish) : super(const OnboardingState()) {
    on<_Started>(_onStarted, transformer: droppable());
    on<_CityChanged>(
      (event, emit) => emit(state.copyWith(cityId: event.cityId)),
    );
    on<_InterestToggled>(_onInterest);
    on<_Continued>(
      (event, emit) => _finishWith(
        emit,
        GuestChoices(cityId: state.cityId, interestIds: state.interestIds),
      ),
      transformer: droppable(),
    );
    on<_Skipped>(
      (event, emit) => _finishWith(emit, null),
      transformer: droppable(),
    );
  }

  final LoadOnboardingUseCase _load;
  final FinishOnboardingUseCase _finish;

  Future<void> _onStarted(_Started event, Emitter<OnboardingState> emit) async {
    emit(
      state.status.isError
          ? state.copyWith(isRetrying: true)
          : state.copyWith(status: const StateStatus.loading()),
    );
    final result = await _load(event.languageCode);
    result.fold(
      (failure) => emit(
        state.copyWith(status: StateStatus.error(failure), isRetrying: false),
      ),
      (OnboardingData data) {
        // Earlier choices that the catalog still has come back selected.
        final cityKnown = data.cities.any((c) => c.id == data.saved.cityId);
        final known = {for (final c in data.categories) c.id};
        emit(
          OnboardingState(
            status: const StateStatus.success(),
            data: data,
            cityId: cityKnown ? data.saved.cityId : data.defaultCityId,
            interestIds: [
              for (final id in data.saved.interestIds)
                if (known.contains(id)) id,
            ],
          ),
        );
      },
    );
  }

  void _onInterest(_InterestToggled event, Emitter<OnboardingState> emit) {
    emit(
      state.copyWith(
        interestIds: [
          for (final id in state.interestIds)
            if (id != event.id) id,
          if (event.selected) event.id,
        ],
      ),
    );
  }

  Future<void> _finishWith(
    Emitter<OnboardingState> emit,
    GuestChoices? choices,
  ) async {
    emit(state.copyWith(finishStatus: const StateStatus.loading()));
    final result = await _finish(choices);
    result.fold(
      (failure) =>
          emit(state.copyWith(finishStatus: StateStatus.error(failure))),
      (_) => emit(state.copyWith(finishStatus: const StateStatus.success())),
    );
  }
}
