import 'package:auto_route/auto_route.dart';
import 'package:client_profile/src/common/config/constants/client_profile_constants.dart';
import 'package:client_profile/src/common/presentation/extensions/client_profile_context_x.dart';
import 'package:client_profile/src/features/profile/presentation/blocs/create_user_profile/create_user_profile_bloc.dart';
import 'package:client_profile/src/features/profile/presentation/widgets/user_profile_edit_form.dart';
import 'package:core/core.dart';
import 'package:design_system/design_system.dart';
import 'package:design_system/ui_mobile.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared/shared.dart';

@RoutePage()
class UserDataRegistrationScreen extends StatefulWidget
    implements AutoRouteWrapper {
  const UserDataRegistrationScreen({super.key});

  @override
  Widget wrappedRoute(BuildContext context) {
    return BlocProvider(
      create: (context) =>
          context.di<CreateUserProfileBloc>()
            ..add(const CreateUserProfileEvent.started()),
      child: this,
    );
  }

  @override
  State<UserDataRegistrationScreen> createState() =>
      _UserDataRegistrationScreenState();
}

class _UserDataRegistrationScreenState extends State<UserDataRegistrationScreen>
    with UiFailureHandlerMixin {
  final fullNameController = TextEditingController();
  final phoneNumberController = TextEditingController();

  void _onCountryCodeSelected(KezinCountry value) {
    context.read<CreateUserProfileBloc>().add(
      CreateUserProfileEvent.countryCodeSelected(_countryDialCodeFrom(value)),
    );
  }

  @override
  void dispose() {
    fullNameController.dispose();
    phoneNumberController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final bloc = context.watch<CreateUserProfileBloc>();
    final state = bloc.state;
    return BlocListener<CreateUserProfileBloc, CreateUserProfileState>(
      listenWhen: (previous, current) =>
          previous.saveStatus != current.saveStatus,
      listener: (context, state) async {
        final failure = switch (state.saveStatus) {
          ErrorStateStatus(:final failure) => failure,
          _ => null,
        };
        final fieldErrors = failure?.details?.fieldErrors;
        if (failure != null &&
            failure.details?.type == FailureType.inline &&
            fieldErrors != null &&
            fieldErrors.isNotEmpty) {
          return;
        }
        switch (state.saveStatus) {
          case ErrorStateStatus(:final failure):
            await handleFailure(failure, context);
          case SuccessStateStatus():
            KezinSnackbar.show(
              context,
              message: l10n.profileSavedSuccessMessage,
              tone: KezinSnackbarTone.success,
            );
            context.read<CoreNavigationBloc>().add(
              const CoreNavigationEvent.refreshUser(),
            );
          default:
            break;
        }
      },
      child: UserProfileEditForm(
        fullName: state.fullName,
        phoneNumber: state.phoneNumber,
        saveStatus: state.saveStatus,
        hasUnsavedChanges: state.hasUnsavedChanges,
        canSaveChanges: state.canSaveChanges,
        country: _countryFromPhoneNumber(state.phoneNumber.value),
        fullNameController: fullNameController,
        phoneNumberController: phoneNumberController,
        onFullNameChanged: (value) {
          bloc.add(CreateUserProfileEvent.fullNameChanged(value));
        },
        onPhoneNumberChanged: (value) {
          bloc.add(CreateUserProfileEvent.phoneNumberChanged(value: value));
        },
        onCountryCodeTap: (anchor) => _pickCountry(
          anchor,
          _countryFromPhoneNumber(state.phoneNumber.value),
        ),
        onSavePressed: () {
          bloc.add(const CreateUserProfileEvent.saveRequested());
        },
        onPopDiscardRequested: () => showDiscardChangesDialog(context),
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

  Future<bool?> showDiscardChangesDialog(BuildContext context) {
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
