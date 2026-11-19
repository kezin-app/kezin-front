import 'package:auto_route/auto_route.dart';
import 'package:client_profile/src/common/config/constants/client_profile_constants.dart';
import 'package:client_profile/src/common/presentation/extensions/client_profile_context_x.dart';
import 'package:client_profile/src/features/profile/presentation/blocs/user_profile/user_profile_bloc.dart';
import 'package:client_profile/src/features/profile/presentation/blocs/user_profile_edit/user_profile_edit_bloc.dart';
import 'package:client_profile/src/features/profile/presentation/widgets/user_profile_edit_form.dart';
import 'package:core/core.dart';
import 'package:design_system/design_system.dart';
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
  final phoneFieldLayerLink = LayerLink();
  final fullNameController = TextEditingController();
  final phoneNumberController = TextEditingController();
  final countryCodeSelector = BaseCountryDialCodeSelectorOverlay();
  bool _profileInitialized = false;

  void _onCountryCodeSelected(KezinCountry value) {
    context.read<UserProfileEditBloc>().add(
      UserProfileEditEvent.countryCodeSelected(_countryDialCodeFrom(value)),
    );
  }

  @override
  void dispose() {
    countryCodeSelector.close();
    fullNameController.dispose();
    phoneNumberController.dispose();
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
        phoneFieldLayerLink: phoneFieldLayerLink,
        onDismissOverlay: countryCodeSelector.hide,
        onFullNameChanged: _onFullNameChanged,
        onPhoneNumberChanged: _onPhoneNumberChanged,
        onCountryCodeTap: _showCountryCodeOverlay,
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
    final accepted = await BaseDialog.show<bool>(
      context,
      title: context.l10n.profileEditLogoutDialogTitle,
      description: context.l10n.profileEditLogoutDialogMessage,
      primaryLabel: context.l10n.profileEditLogout,
      secondaryLabel: context.l10n.dismiss,
      primaryValue: true,
      secondaryValue: false,
      primaryFirst: true,
    );
    if ((accepted ?? false) && mounted) {
      context.read<CoreNavigationBloc>().add(
        const CoreNavigationEvent.loggedOut(),
      );
    }
  }

  Future<void> _onRemoveAccountPressed() async {
    final accepted = await BaseDialog.show<bool>(
      context,
      title: context.l10n.profileEditRemoveAccountDialogTitle,
      description: context.l10n.profileEditRemoveAccountDialogMessage,
      primaryLabel: context.l10n.profileEditRemoveAccount,
      secondaryLabel: context.l10n.dismiss,
      primaryValue: true,
      secondaryValue: false,
      primaryFirst: true,
    );
    if ((accepted ?? false) && mounted) {
      context.read<UserProfileBloc>().add(
        const UserProfileEvent.accountDeletionRequested(),
      );
    }
  }

  Future<bool?> _showDiscardChangesDialog() {
    return BaseDialog.show<bool>(
      context,
      title: context.l10n.profileEditDiscardChangesTitle,
      description: context.l10n.profileEditDiscardChangesMessage,
      primaryLabel: context.l10n.profileEditDiscardChanges,
      secondaryLabel: context.l10n.dismiss,
      primaryValue: true,
      secondaryValue: false,
      primaryFirst: true,
    );
  }

  void _showCountryCodeOverlay() {
    if (countryCodeSelector.isVisible) {
      countryCodeSelector.hide();
      return;
    }

    countryCodeSelector.show(
      context: context,
      layerLink: phoneFieldLayerLink,
      dialCodes: _countryOptions,
      onSelected: _onCountryCodeSelected,
    );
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
    return BaseBottomSheet.show<bool?>(
      routeName: 'phone_verification_request',
      title: context.l10n.profileEditPhoneVerificationRequestTitle,
      context: context,
      actions: [
        KezinButton(
          type: KezinButtonType.outlined,
          onPressed: () => Navigator.pop<bool>(context, false),
          label: context.l10n.dismiss,
        ),
        KezinButton(
          onPressed: () => Navigator.pop<bool>(context, true),
          label: context.l10n.profileEditPhoneVerificationSendCode,
          trailingIcon: KezinIcons.arrowForward,
        ),
      ],
      builder: (context) => Padding(
        padding: const EdgeInsets.symmetric(horizontal: 16),
        child: Text(
          context.l10n.profileEditPhoneVerificationRequestMessage(
            phoneNumber.displayValue,
          ),
        ),
      ),
    );
  }

  Future<void> _showOtpBottomSheet(
    UserProfileEditBloc bloc,
    UserPhoneNumber phoneNumber,
  ) {
    return BaseBottomSheet.show(
      context: context,
      title: context.l10n.profileEditOtpBottomSheetTitle,
      builder: (context) => BlocProvider.value(
        value: bloc,
        child: BlocBuilder<UserProfileEditBloc, UserProfileEditState>(
          builder: (context, state) => BaseOtpVerificationBottomSheet(
            errorText: state.otpInvalid
                ? context.l10n.profileEditInvalidOtpMessage
                : null,
            loading: state.otpStatus.isLoading,
            buttonLabel: context.l10n.profileEditVerifyNow,
            otpLength: state.otpLength,
            onOtpSubmitted: (otpCode) {
              context.read<UserProfileEditBloc>().add(
                UserProfileEditEvent.otpSubmitted(otpCode),
              );
            },
            description: context.l10n.profileEditOtpBottomSheetDescription(
              phoneNumber.displayValue,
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
    final codes = ClientProfileConstants.countryDialCodes;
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
