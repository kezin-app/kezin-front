import 'package:admin_profile/src/common/presentation/extensions/admin_profile_context_x.dart';
import 'package:admin_profile/src/features/profile/presentation/helpers/user_profile_phone_number_validation.dart';
import 'package:admin_profile/src/features/profile/presentation/widgets/user_profile_full_name_text_field.dart';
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
    this.onRemoveAccountPressed,
    this.onVerifyPhonePressed,
    this.showPhoneVerificationPrompt = false,
    this.showPhoneVerified = false,
    this.isInitialLoading = false,
    this.avatarUrl,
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
  final VoidCallback? onRemoveAccountPressed;
  final VoidCallback? onVerifyPhonePressed;
  final Future<bool?> Function() onPopDiscardRequested;
  final bool isInitialLoading;
  final String? avatarUrl;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;

    if (isInitialLoading && fullNameController.text.isEmpty) {
      return const Center(child: CircularProgressIndicator());
    }

    final body = Stack(
      children: [
        Positioned.fill(
          child: GestureDetector(
            behavior: HitTestBehavior.opaque,
            onTap: () {
              FocusScope.of(context).unfocus();
              onDismissOverlay();
            },
            child: CustomScrollView(
              slivers: [
                SliverToBoxAdapter(
                  child: Padding(
                    padding: const EdgeInsets.only(
                      top: DesignSpacingTokens.xl,
                      bottom: DesignSpacingTokens.lg,
                    ),
                    child: Center(
                      child: KezinAvatar(
                        size: KezinAvatarSize.extraLarge,
                        name: fullName.value,
                        image: resolveMediaImage(
                          avatarUrl,
                          baseUrl: context.di<CoreAppConfig>().baseUrl,
                          // No profile version here; uploads evict the URL.
                          maxWidth: mediaDecodeSize(
                            context,
                            KezinAvatarSize.extraLarge.dimension,
                          ),
                          maxHeight: mediaDecodeSize(
                            context,
                            KezinAvatarSize.extraLarge.dimension,
                          ),
                        ),
                      ),
                    ),
                  ),
                ),
                SliverPadding(
                  padding: const EdgeInsets.symmetric(
                    horizontal: DesignSpacingTokens.md,
                  ),
                  sliver: SliverList(
                    delegate: SliverChildListDelegate([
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
                            (country ?? KezinCountry.fallback).nationalOf(
                              value,
                            ),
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
                      if (onRemoveAccountPressed != null) ...[
                        const SizedBox(height: DesignSpacingTokens.xl),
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
        ),
        Positioned(
          left: DesignSpacingTokens.md,
          right: DesignSpacingTokens.md,
          bottom: DesignSpacingTokens.md,
          child: KezinButton(
            onPressed: canSaveChanges ? onSavePressed : null,
            loading: saveStatus.isLoading,
            label: l10n.profileEditSaveChanges,
          ),
        ),
      ],
    );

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
      child: body,
    );
  }
}
