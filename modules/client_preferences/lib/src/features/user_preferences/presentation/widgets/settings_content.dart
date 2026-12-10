import 'package:client_preferences/src/common/presentation/extensions/client_preferences_context_x.dart';
import 'package:client_preferences/src/features/user_preferences/domain/entities/consent_kind.dart';
import 'package:client_preferences/src/features/user_preferences/presentation/blocs/settings/settings_bloc.dart';
import 'package:core/core.dart';
import 'package:design_system/design_system.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared/shared.dart';

/// The body of the Settings screen: navigation rows, the feed switch and the
/// consent checkboxes, with loading, offline and error states with Retry.
class SettingsContent extends StatelessWidget {
  const SettingsContent({
    required this.languageName,
    required this.onLanguageTap,
    required this.onAppearanceTap,
    required this.onNotificationsTap,
    required this.onDownloadData,
    required this.onDeleteAccount,
    required this.onWithdrawPersonalData,
    this.onReportProblem,
    this.onBlockedUsers,
    super.key,
  });

  final String languageName;
  final VoidCallback onLanguageTap;
  final VoidCallback onAppearanceTap;
  final VoidCallback onNotificationsTap;

  /// "Download my data" (BRQ-02 S6).
  final VoidCallback onDownloadData;

  /// "Delete account" (BRQ-02 S5).
  final VoidCallback onDeleteAccount;

  /// The C1 checkbox was unticked: withdrawing it means deleting the
  /// account, which the screen confirms first (BRQ-02 A7).
  final VoidCallback onWithdrawPersonalData;

  /// "Report a problem" (BRQ-11 S1, a report about Kezin itself); the row
  /// shows only when the app can open the report.
  final VoidCallback? onReportProblem;

  /// "Blocked users" (BRQ-11 S3 step 2); shown when the app can open it.
  final VoidCallback? onBlockedUsers;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final text = context.kezinText;
    final scheme = context.kezinColors;
    return BlocBuilder<SettingsBloc, SettingsState>(
      builder: (context, state) {
        final bloc = context.read<SettingsBloc>();
        final data = state.data;
        final navigation = KezinListView(
          groups: [
            KezinListGroup(
              rounded: true,
              children: [
                KezinSettingsRow(
                  title: l10n.languageTitle,
                  value: languageName,
                  onTap: onLanguageTap,
                ),
                KezinSettingsRow(
                  title: l10n.appearanceTitle,
                  onTap: onAppearanceTap,
                ),
                KezinSettingsRow(
                  title: l10n.notificationsTitle,
                  onTap: onNotificationsTap,
                ),
              ],
            ),
            if (data != null)
              KezinListGroup(
                rounded: true,
                children: [
                  KezinSettingsRow(
                    title: l10n.settingsFeedTitle,
                    description: l10n.settingsFeedDescription,
                    accessory: KezinSettingsAccessory.toggle,
                    selected: !data.feedPersonalized,
                    loading: state.saving.contains(SettingsChange.feed),
                    onSwitchChanged: (off) => bloc.add(
                      SettingsEvent.feedChanged(personalized: !off),
                    ),
                  ),
                ],
              ),
          ],
        );
        if (data == null) {
          // The load state gets what is left of the screen below the rows that
          // need no data, so its Retry is in view (not squeezed into a box).
          return Column(
            children: [
              navigation,
              Expanded(
                child: _LoadState(
                  failure: switch (state.loadStatus) {
                    ErrorStateStatus(:final failure) => failure,
                    LoadingStateStatus() => state.loadFailure,
                    _ => null,
                  },
                  retrying: state.loadStatus.isLoading,
                  onRetry: () => bloc.add(const SettingsEvent.started()),
                ),
              ),
            ],
          );
        }
        return ListView(
          padding: const EdgeInsets.only(bottom: KezinSpacing.spacing32),
          children: [
            navigation,
            Padding(
              padding: const EdgeInsets.all(KezinSpacing.spacing16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                spacing: KezinSpacing.spacing12,
                children: [
                  Text(
                    l10n.settingsConsentsTitle,
                    style: text.titleMedium?.copyWith(
                      color: scheme.onSurface,
                    ),
                  ),
                  KezinCheckbox(
                    selection: data.personalData.granted
                        ? KezinCheckboxSelection.checked
                        : KezinCheckboxSelection.unchecked,
                    label: l10n.settingsConsentPersonalDataLabel,
                    description: l10n.settingsConsentPersonalDataDescription,
                    // Only unticking does anything: it asks to delete the
                    // account (A7); the box stays ticked meanwhile.
                    onChanged: (granted) {
                      if (!granted) onWithdrawPersonalData();
                    },
                  ),
                  KezinCheckbox(
                    selection: data.location.granted
                        ? KezinCheckboxSelection.checked
                        : KezinCheckboxSelection.unchecked,
                    label: l10n.settingsConsentLocationLabel,
                    description: l10n.settingsConsentLocationDescription,
                    availability: state.saving.contains(SettingsChange.location)
                        ? KezinFieldAvailability.disabled
                        : KezinFieldAvailability.enabled,
                    onChanged: (granted) => bloc.add(
                      SettingsEvent.consentChanged(
                        kind: ConsentKind.location,
                        granted: granted,
                      ),
                    ),
                  ),
                  KezinCheckbox(
                    selection: data.marketing.granted
                        ? KezinCheckboxSelection.checked
                        : KezinCheckboxSelection.unchecked,
                    label: l10n.settingsConsentMarketingLabel,
                    description: [
                      l10n.settingsConsentMarketingDescription(
                        data.marketingMaxPerWeek,
                      ),
                      // The text changed materially: the consent was
                      // switched off and the user is told why (BRQ-10 A8).
                      if (data.marketing.resetForNewText)
                        l10n.settingsConsentMarketingReset,
                    ].join('\n'),
                    availability:
                        state.saving.contains(SettingsChange.marketing)
                        ? KezinFieldAvailability.disabled
                        : KezinFieldAvailability.enabled,
                    onChanged: (granted) => bloc.add(
                      SettingsEvent.consentChanged(
                        kind: ConsentKind.marketing,
                        granted: granted,
                      ),
                    ),
                  ),
                  KezinListGroup(
                    rounded: true,
                    children: [
                      KezinSettingsRow(
                        title: l10n.settingsDownloadData,
                        onTap: onDownloadData,
                      ),
                      if (onBlockedUsers case final onBlocked?)
                        KezinSettingsRow(
                          title: l10n.settingsBlockedUsers,
                          onTap: onBlocked,
                        ),
                      if (onReportProblem case final onReport?)
                        KezinSettingsRow(
                          title: l10n.settingsReportProblem,
                          onTap: onReport,
                        ),
                      KezinListAction(
                        title: l10n.settingsDeleteAccount,
                        tone: KezinActionTone.destructive,
                        onPressed: onDeleteAccount,
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ],
        );
      },
    );
  }
}

class _LoadState extends StatelessWidget {
  const _LoadState({
    required this.onRetry,
    this.failure,
    this.retrying = false,
  });

  final Failure? failure;
  final VoidCallback onRetry;

  /// A retry runs: the failure stays on screen and Retry shows its loading
  /// state.
  final bool retrying;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final failure = this.failure;
    if (failure == null) {
      return KezinAnswerPage(
        status: KezinAnswerPageStatus.loading,
        title: l10n.settingsLoadingTitle,
        description: l10n.settingsLoadingDescription,
      );
    }
    final offline = failure is NoConnectionFailure;
    return KezinAnswerPage(
      status: offline
          ? KezinAnswerPageStatus.offline
          : KezinAnswerPageStatus.error,
      title: offline ? l10n.settingsOfflineTitle : l10n.settingsErrorTitle,
      description: failure.messageTextOrDefault(context),
      primaryActionLabel: l10n.settingsRetry,
      onPrimaryAction: onRetry,
      primaryActionLoading: retrying,
    );
  }
}
