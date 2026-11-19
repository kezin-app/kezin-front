import 'package:client_profile/src/common/presentation/extensions/client_profile_context_x.dart';
import 'package:client_profile/src/features/profile/presentation/helpers/user_profile_phone_number_validation.dart';
import 'package:client_profile/src/features/profile/presentation/widgets/user_profile_full_name_text_field.dart';
import 'package:core/core.dart';
import 'package:design_system/design_system.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared/shared.dart';

class UserProfileEditForm extends StatelessWidget {
  const UserProfileEditForm({
    required this.fullName,
    required this.phoneNumber,
    required this.saveStatus,
    required this.hasUnsavedChanges,
    required this.canSaveChanges,
    required this.country,
    required this.fullNameController,
    required this.phoneNumberController,
    required this.phoneFieldLayerLink,
    required this.onDismissOverlay,
    required this.onFullNameChanged,
    required this.onPhoneNumberChanged,
    required this.onCountryCodeTap,
    required this.onSavePressed,
    required this.onPopDiscardRequested,
    super.key,
    this.accountDeletionStatus = const StateStatus.initial(),
    this.onLogoutPressed,
    this.onRemoveAccountPressed,
    this.onVerifyPhonePressed,
    this.showPhoneVerificationPrompt = false,
    this.showPhoneVerified = false,
    this.isInitialLoading = false,
  });

  final FieldState<String> fullName;
  final FieldState<UserPhoneNumber> phoneNumber;
  final StateStatus saveStatus;
  final bool hasUnsavedChanges;
  final bool canSaveChanges;
  final StateStatus accountDeletionStatus;
  final bool showPhoneVerificationPrompt;
  final bool showPhoneVerified;
  final KezinCountry? country;
  final TextEditingController fullNameController;
  final TextEditingController phoneNumberController;
  final LayerLink phoneFieldLayerLink;
  final VoidCallback onDismissOverlay;
  final ValueChanged<String> onFullNameChanged;
  final ValueChanged<String> onPhoneNumberChanged;
  final VoidCallback onCountryCodeTap;
  final VoidCallback onSavePressed;
  final VoidCallback? onLogoutPressed;
  final VoidCallback? onRemoveAccountPressed;
  final VoidCallback? onVerifyPhonePressed;
  final Future<bool?> Function() onPopDiscardRequested;
  final bool isInitialLoading;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;

    if (isInitialLoading && fullNameController.text.isEmpty) {
      return const Scaffold(body: Center(child: CircularProgressIndicator()));
    }

    return PopScope(
      canPop: !hasUnsavedChanges,
      onPopInvokedWithResult: (didPop, result) async {
        if (didPop || !hasUnsavedChanges) {
          return;
        }

        final shouldPop = await onPopDiscardRequested();
        if (shouldPop ?? false) {
          if (!context.mounted) {
            return;
          }
          Navigator.of(context).pop();
        }
      },
      child: Scaffold(
        appBar: AppBar(title: Text(l10n.profileEditTitle)),
        body: GestureDetector(
          behavior: HitTestBehavior.opaque,
          onTap: () {
            FocusScope.of(context).unfocus();
            onDismissOverlay();
          },
          child: CustomScrollView(
            slivers: [
              SliverPadding(
                padding: const EdgeInsets.symmetric(
                  horizontal: DesignSpacingTokens.md,
                ),
                sliver: SliverList(
                  delegate: SliverChildListDelegate([
                    const SizedBox(height: DesignSpacingTokens.xl),
                    UserProfileFullNameTextField(
                      controller: fullNameController,
                      errorText: fullName.error,
                      onChanged: onFullNameChanged,
                    ),
                    const SizedBox(height: DesignSpacingTokens.md),
                    CompositedTransformTarget(
                      link: phoneFieldLayerLink,
                      child: KezinPhoneField(
                        label: l10n.profileEditPhoneNumberLabel,
                        country: country ?? KezinCountry.fallback,
                        onCountryPressed: onCountryCodeTap,
                        controller: phoneNumberController,
                        textInputAction: TextInputAction.done,
                        errorText: mapPhoneNumberErrorText(
                          context,
                          phoneNumber.error,
                        ),
                        successText: showPhoneVerified
                            ? l10n.profileEditPhoneVerified
                            : null,
                        onChanged: (value) => onPhoneNumberChanged(
                          (country ?? KezinCountry.fallback).nationalOf(value),
                        ),
                      ),
                    ),
                    if (showPhoneVerificationPrompt && !showPhoneVerified)
                      Wrap(
                        alignment: WrapAlignment.end,
                        crossAxisAlignment: WrapCrossAlignment.center,
                        spacing: KezinSpacing.spacing4,
                        children: [
                          Text(
                            l10n.profileEditPhoneVerificationPrompt,
                            style: context.kezinText.bodySmall?.copyWith(
                              color: context.kezinColors.onSurfaceVariant,
                            ),
                          ),
                          KezinLink(
                            label: l10n.profileEditVerifyNow,
                            onPressed: onVerifyPhonePressed,
                          ),
                        ],
                      ),
                    if (onLogoutPressed != null ||
                        onRemoveAccountPressed != null) ...[
                      const SizedBox(height: DesignSpacingTokens.xl),
                      if (onLogoutPressed != null)
                        KezinButton(
                          type: KezinButtonType.outlined,
                          onPressed: onLogoutPressed,
                          label: l10n.profileEditLogout,
                        ),
                      if (onLogoutPressed != null &&
                          onRemoveAccountPressed != null)
                        const SizedBox(height: DesignSpacingTokens.sm),
                      if (onRemoveAccountPressed != null)
                        KezinButton(
                          type: KezinButtonType.outlined,
                          tone: KezinActionTone.destructive,
                          onPressed: onRemoveAccountPressed,
                          label: l10n.profileEditRemoveAccount,
                          leadingIcon: KezinIcons.trash,
                          loading: accountDeletionStatus.isLoading,
                        ),
                    ],
                    const SizedBox(height: 96),
                  ]),
                ),
              ),
            ],
          ),
        ),
        floatingActionButton: Padding(
          padding: const EdgeInsets.symmetric(
            horizontal: DesignSpacingTokens.md,
          ),
          child: KezinButton(
            onPressed: canSaveChanges ? onSavePressed : null,
            loading: saveStatus.isLoading,
            label: l10n.profileEditSaveChanges,
          ),
        ),
        floatingActionButtonLocation: FloatingActionButtonLocation.centerFloat,
      ),
    );
  }
}
