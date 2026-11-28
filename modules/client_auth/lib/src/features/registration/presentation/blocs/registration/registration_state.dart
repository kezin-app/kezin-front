part of 'registration_bloc.dart';

@freezed
sealed class RegistrationState with _$RegistrationState {
  const factory RegistrationState({
    /// Loading of the documents and catalogs.
    @Default(StateStatus.initial()) StateStatus loadStatus,

    /// Set once loaded.
    RegistrationData? data,

    /// C1 and C5 start unticked (BRQ-01 R9).
    @Default(false) bool c1Granted,
    @Default(false) bool c5Granted,

    /// A calendar date from the date field.
    DateTime? dateOfBirth,

    /// The 18+ check of [dateOfBirth].
    @Default(StateStatus.initial()) StateStatus ageStatus,

    /// As typed.
    @Default('') String displayName,
    @Default(<String>{}) Set<String> interestIds,

    /// Preselected with the default city once loaded.
    String? cityId,

    /// Creation of the account.
    @Default(StateStatus.initial()) StateStatus submitStatus,
  }) = _RegistrationState;
}
