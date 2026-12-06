import 'package:auto_route/auto_route.dart';
import 'package:client_profile/src/common/config/constants/client_profile_constants.dart';
import 'package:client_profile/src/common/presentation/extensions/client_profile_context_x.dart';
import 'package:client_profile/src/features/profile/presentation/blocs/user_profile/user_profile_bloc.dart';
import 'package:client_profile/src/features/profile/presentation/blocs/user_profile_edit/user_profile_edit_bloc.dart';
import 'package:client_profile/src/features/profile/presentation/widgets/user_profile_edit_form.dart';
import 'package:core/core.dart';
import 'package:design_system/design_system.dart';
import 'package:design_system/ui_mobile.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared/shared.dart';

@RoutePage()
class UserProfileEditScreen extends StatefulWidget implements AutoRouteWrapper {
  const UserProfileEditScreen({super.key});

  @override
  Widget wrappedRoute(BuildContext context) {
    return BlocProvider(
      create: (context) => context.di<UserProfileEditBloc>(),
      child: this,
    );
  }

  @override
  State<UserProfileEditScreen> createState() => _UserProfileEditScreenState();
}

class _UserProfileEditScreenState extends State<UserProfileEditScreen>
    with UiFailureHandlerMixin {
  final fullNameController = TextEditingController();
  final phoneNumberController = TextEditingController();
  final otpCodeController = TextEditingController();
  bool _profileInitialized = false;

  void _onCountryCodeSelected(KezinCountry value) {
    context.read<UserProfileEditBloc>().add(
      UserProfileEditEvent.countryCodeSelected(_countryDialCodeFrom(value)),
    );
  }

  @override
  void dispose() {
    fullNameController.dispose();
    phoneNumberController.dispose();
    otpCodeController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final profileState = context.watch<UserProfileBloc>().state;
    final editState = context.watch<UserProfileEditBloc>().state;

    final profileToInitialize = _profileToInitialize(profileState);
    if (profileToInitialize != null) {
      _scheduleProfileInitialization(profileToInitialize);
    }

    return MultiBlocListener(
      listeners: [
        BlocListener<UserProfileBloc, UserProfileState>(
          listenWhen: (previous, current) =>
              previous.profileStatus != current.profileStatus ||
              previous.accountDeletionStatus != current.accountDeletionStatus,
          listener: _onProfileStateChanged,
        ),
        BlocListener<UserProfileEditBloc, UserProfileEditState>(
          listenWhen: (previous, current) =>
              previous.saveStatus != current.saveStatus,
          listener: _onEditStateChanged,
        ),
      ],
      child: UserProfileEditForm(
        fullName: editState.fullName,
        phoneNumber: editState.phoneNumber,
        saveStatus: editState.saveStatus,
        hasUnsavedChanges: editState.hasUnsavedChanges,
        canSaveChanges: editState.canSaveChanges,
        accountDeletionStatus: profileState.accountDeletionStatus,
        country: _countryFromPhoneNumber(editState.phoneNumber.value),
        isInitialLoading:
            profileState.profileStatus.isLoading &&
            fullNameController.text.isEmpty,
        fullNameController: fullNameController,
        phoneNumberController: phoneNumberController,
        onFullNameChanged: _onFullNameChanged,
        onPhoneNumberChanged: _onPhoneNumberChanged,
        onCountryCodeTap: (anchor) => _pickCountry(
          anchor,
          _countryFromPhoneNumber(editState.phoneNumber.value),
        ),
        onSavePressed: _onSavePressed,
        onLogoutPressed: _onLogoutPressed,
        onRemoveAccountPressed: _onRemoveAccountPressed,
        onVerifyPhonePressed: () => _onVerifyPhonePressed(editState),
        onPopDiscardRequested: _showDiscardChangesDialog,
      ),
    );
  }

  Future<void> _onProfileStateChanged(
    BuildContext context,
    UserProfileState state,
  ) async {
    if (state.profileStatus case ErrorStateStatus(:final failure)) {
      await handleFailure(failure, context);
      if (!context.mounted) {
        return;
      }
    }
    switch (state.accountDeletionStatus) {
      case ErrorStateStatus(:final failure):
        await handleFailure(failure, context);
        if (!context.mounted) {
          return;
        }
        context.read<UserProfileBloc>().add(
          const UserProfileEvent.accountDeletionStatusReset(),
        );
      case SuccessStateStatus():
        context.read<UserProfileBloc>().add(
          const UserProfileEvent.accountDeletionStatusReset(),
        );
        context.read<CoreNavigationBloc>().add(
          const CoreNavigationEvent.refreshUser(),
        );
      default:
        break;
    }
  }

  Future<void> _onEditStateChanged(
    BuildContext context,
    UserProfileEditState state,
  ) async {
    final failure = switch (state.saveStatus) {
      ErrorStateStatus(:final failure) => failure,
      _ => null,
    };
    if (failure != null && _hasInlineFieldErrors(failure)) {
      return;
    }
    switch (state.saveStatus) {
      case ErrorStateStatus(:final failure):
        await handleFailure(failure, context);
      case SuccessStateStatus():
        _handleSaveSuccess(context);
      default:
        break;
    }
  }

  bool _hasInlineFieldErrors(Failure failure) {
    final fieldErrors = failure.details?.fieldErrors;
    return failure.details?.type == FailureType.inline &&
        fieldErrors != null &&
        fieldErrors.isNotEmpty;
  }

  void _handleSaveSuccess(BuildContext context) {
    KezinSnackbar.show(
      context,
      message: context.l10n.profileSavedSuccessMessage,
      tone: KezinSnackbarTone.success,
    );
    context.read<UserProfileEditBloc>().add(
      const UserProfileEditEvent.resetAfterSave(),
    );
    context.read<UserProfileBloc>().add(const UserProfileEvent.started());
  }

  void _onFullNameChanged(String value) {
    context.read<UserProfileEditBloc>().add(
      UserProfileEditEvent.fullNameChanged(value),
    );
  }

  void _onPhoneNumberChanged(String value) {
    context.read<UserProfileEditBloc>().add(
      UserProfileEditEvent.phoneNumberChanged(value: value),
    );
  }

  void _onSavePressed() {
    context.read<UserProfileEditBloc>().add(
      const UserProfileEditEvent.saveChangesRequested(),
    );
  }

  Future<void> _onLogoutPressed() async {
    final accepted = await KezinAlert.show<bool>(
      context,
      title: context.l10n.profileEditLogoutDialogTitle,
      description: context.l10n.profileEditLogoutDialogMessage,
      tone: KezinOverlayTone.warning,
      primaryAction: KezinOverlayAction(
        label: context.l10n.profileEditLogout,
        value: true,
      ),
      secondaryAction: KezinOverlayAction(
        label: context.l10n.dismiss,
        value: false,
      ),
    );
    if ((accepted ?? false) && mounted) {
      context.read<CoreNavigationBloc>().add(
        const CoreNavigationEvent.loggedOut(),
      );
    }
  }

  Future<void> _onRemoveAccountPressed() async {
    final accepted = await KezinAlert.show<bool>(
      context,
      title: context.l10n.profileEditRemoveAccountDialogTitle,
      description: context.l10n.profileEditRemoveAccountDialogMessage,
      tone: KezinOverlayTone.error,
      primaryAction: KezinOverlayAction(
        label: context.l10n.profileEditRemoveAccount,
        value: true,
        destructive: true,
      ),
      secondaryAction: KezinOverlayAction(
        label: context.l10n.dismiss,
        value: false,
      ),
    );
    if ((accepted ?? false) && mounted) {
      context.read<UserProfileBloc>().add(
        const UserProfileEvent.accountDeletionRequested(),
      );
    }
  }

  Future<bool?> _showDiscardChangesDialog() {
    return KezinAlert.show<bool>(
      context,
      title: context.l10n.profileEditDiscardChangesTitle,
      description: context.l10n.profileEditDiscardChangesMessage,
      tone: KezinOverlayTone.error,
      primaryAction: KezinOverlayAction(
        label: context.l10n.profileEditDiscardChanges,
        value: true,
        destructive: true,
      ),
      secondaryAction: KezinOverlayAction(
        label: context.l10n.dismiss,
        value: false,
      ),
    );
  }

  Future<void> _pickCountry(BuildContext anchor, KezinCountry selected) async {
    final country = await KezinBottomSheet.show<KezinCountry>(
      anchor,
      builder: (sheetContext) => KezinBottomSheet<KezinCountry>(
        child: KezinCountryList(
          selected: selected,
          countries: _countryOptions,
          onSelected: (value) => Navigator.pop(sheetContext, value),
        ),
      ),
    );
    if (country != null && mounted) _onCountryCodeSelected(country);
  }

  Future<void> _onVerifyPhonePressed(UserProfileEditState editState) async {
    FocusManager.instance.primaryFocus?.unfocus();
    final phoneNumber = editState.phoneNumber.value;
    final accepted = await _showVerifyPhoneBottomSheet(phoneNumber);
    if (accepted != true || !mounted) {
      return;
    }

    final bloc = context.read<UserProfileEditBloc>()
      ..add(const UserProfileEditEvent.otpSheetOpened());
    await _showOtpBottomSheet(bloc, phoneNumber);
  }

  Future<bool?> _showVerifyPhoneBottomSheet(UserPhoneNumber phoneNumber) {
    return KezinBottomSheet.show<bool>(
      context,
      builder: (context) => KezinBottomSheet<bool>(
        title: context.l10n.profileEditPhoneVerificationRequestTitle,
        content: context.l10n.profileEditPhoneVerificationRequestMessage(
          phoneNumber.displayValue,
        ),
        primaryAction: KezinOverlayAction(
          label: context.l10n.profileEditPhoneVerificationSendCode,
          value: true,
        ),
        secondaryAction: KezinOverlayAction(
          label: context.l10n.dismiss,
          value: false,
        ),
      ),
    );
  }

  Future<void> _showOtpBottomSheet(
    UserProfileEditBloc bloc,
    UserPhoneNumber phoneNumber,
  ) {
    otpCodeController.clear();
    void submit(String code) =>
        bloc.add(UserProfileEditEvent.otpSubmitted(code));
    return KezinBottomSheet.show<void>(
      context,
      builder: (context) => BlocProvider.value(
        value: bloc,
        child: BlocListener<UserProfileEditBloc, UserProfileEditState>(
          // Verified: the overlay has done its job.
          listenWhen: (previous, current) =>
              previous.otpStatus != current.otpStatus &&
              current.otpStatus.isSuccess,
          listener: (context, _) => Navigator.of(context).pop(),
          child: BlocBuilder<UserProfileEditBloc, UserProfileEditState>(
            builder: (context, state) =>
                ValueListenableBuilder<TextEditingValue>(
                  valueListenable: otpCodeController,
                  builder: (context, code, _) => KezinBottomSheet<void>(
                    title: context.l10n.profileEditOtpBottomSheetTitle,
                    content: context.l10n.profileEditOtpBottomSheetDescription(
                      phoneNumber.displayValue,
                    ),
                    primaryAction: KezinOverlayAction(
                      label: context.l10n.profileEditVerifyNow,
                      closes: false,
                      // Verify only a complete code.
                      enabled: code.text.length == state.otpLength,
                      loading: state.otpStatus.isLoading,
                      onPressed: () => submit(code.text),
                    ),
                    child: KezinOtpInput(
                      controller: otpCodeController,
                      label: context.l10n.profileEditOtpCodeLabel,
                      length: state.otpLength,
                      autofocus: true,
                      loading: state.otpStatus.isLoading,
                      errorText: state.otpInvalid
                          ? context.l10n.profileEditInvalidOtpMessage
                          : null,
                      // A complete code or the keyboard's done submits it.
                      onCompleted: submit,
                      onSubmitted: (code) {
                        if (code.length == state.otpLength) submit(code);
                      },
                    ),
                  ),
                ),
          ),
        ),
      ),
    );
  }

  UserProfile? _profileToInitialize(UserProfileState state) {
    if (_profileInitialized || !state.profileStatus.isSuccess) {
      return null;
    }
    return state.profile;
  }

  void _scheduleProfileInitialization(UserProfile profile) {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted || _profileInitialized) {
        return;
      }
      _initializeProfileForm(profile);
    });
  }

  void _initializeProfileForm(UserProfile profile) {
    _profileInitialized = true;
    fullNameController.text = profile.fullName;
    final phoneNumber = profile.phoneNumber;
    phoneNumberController.text = phoneNumber == null
        ? ''
        : _countryFromPhoneNumber(phoneNumber)
              .formatNational(phoneNumber.number);
    context.read<UserProfileEditBloc>().add(
      UserProfileEditEvent.started(profile),
    );
  }

  KezinCountry _countryFromPhoneNumber(UserPhoneNumber phoneNumber) {
    final options = _countryOptions;
    for (final country in options) {
      if (country.isoCode == phoneNumber.countryCode) return country;
    }
    for (final country in options) {
      if (country.dialCode == phoneNumber.dialCode) return country;
    }
    return KezinCountry.fallback;
  }

  CountryDialCode _countryDialCodeFrom(KezinCountry value) {
    const codes = ClientProfileConstants.countryDialCodes;
    for (final code in codes) {
      if (code.countryCode == value.isoCode) return code;
    }
    for (final code in codes) {
      if (code.dialCode == value.dialCode) return code;
    }
    return CountryDialCode(
      countryCode: value.isoCode,
      dialCode: value.dialCode,
    );
  }

  List<KezinCountry> get _countryOptions => [
    for (final code in ClientProfileConstants.countryDialCodes)
      ?KezinCountry.fromIsoCode(code.countryCode),
  ];
}
