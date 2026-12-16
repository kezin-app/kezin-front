import 'package:client_preferences/src/common/presentation/extensions/client_preferences_context_x.dart';
import 'package:client_preferences/src/features/user_preferences/domain/entities/consent_kind.dart';
import 'package:client_preferences/src/features/user_preferences/domain/entities/settings_data.dart';
import 'package:client_preferences/src/features/user_preferences/presentation/blocs/settings/settings_bloc.dart';
import 'package:core/core.dart';
import 'package:design_system/design_system.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared/shared.dart';

/// The body of the Settings screen: navigation rows, the feed switch, the
/// consent checkboxes and the account rows, with loading, offline and error
/// states with Retry.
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
    this.onCommercial,
    this.onDevices,
    this.onDocuments,
    this.onSignOut,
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

  /// "Report a problem" (BRQ-11 S1, a report about the app itself); the row
  /// shows only when the app can open the report.
  final VoidCallback? onReportProblem;

  /// "Blocked users" (BRQ-11 S3 step 2); shown when the app can open it.
  final VoidCallback? onBlockedUsers;

  /// "Commercial activity" (BRQ-02 S7); shown when the app can open it.
  final VoidCallback? onCommercial;

  /// "Devices" (BRQ-01 A19); shown when the app can open it.
  final VoidCallback? onDevices;

  /// "Documents and rules" (BRQ-14 S2.4); shown when the app can open it.
  final VoidCallback? onDocuments;

  /// "Log out" (BRQ-01 FR-010); the screen asks first.
  final VoidCallback? onSignOut;

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<SettingsBloc, SettingsState>(
      builder: (context, state) {
        final data = state.data;
        final preferences = _PreferencesGroup(
          languageName: languageName,
          onLanguageTap: onLanguageTap,
          onAppearanceTap: onAppearanceTap,
          onNotificationsTap: onNotificationsTap,
        );
        final account = [
          _AccountGroup(
            onCommercial: onCommercial,
            onDevices: onDevices,
            onBlockedUsers: onBlockedUsers,
            onDownloadData: onDownloadData,
            onDocuments: onDocuments,
            onReportProblem: onReportProblem,
          ),
          _LeaveGroup(onSignOut: onSignOut, onDeleteAccount: onDeleteAccount),
        ];
        if (data == null) {
          // The load state fills what is left of the screen below the rows
          // that need no data, so its Retry is in view; signing out and the
          // account rows stay reachable below it.
          return CustomScrollView(
            slivers: [
              SliverToBoxAdapter(child: KezinListView(groups: [preferences])),
              SliverFillRemaining(
                child: _LoadState(
                  failure: switch (state.loadStatus) {
                    ErrorStateStatus(:final failure) => failure,
                    LoadingStateStatus() => state.loadFailure,
                    _ => null,
                  },
                  retrying: state.loadStatus.isLoading,
                  onRetry: () => context.read<SettingsBloc>().add(
                    const SettingsEvent.started(),
                  ),
                ),
              ),
              SliverToBoxAdapter(child: KezinListView(groups: account)),
            ],
          );
        }
        return SingleChildScrollView(
          padding: const EdgeInsets.only(bottom: KezinSpacing.spacing16),
          child: KezinListView(
            groups: [
              preferences,
              _FeedGroup(
                personalized: data.feedPersonalized,
                saving: state.saving.contains(SettingsChange.feed),
              ),
              _ConsentsSection(
                data: data,
                saving: state.saving,
                onWithdrawPersonalData: onWithdrawPersonalData,
              ),
              ...account,
            ],
          ),
        );
      },
    );
  }
}

/// Language, appearance and notifications: they need no loaded settings.
class _PreferencesGroup extends StatelessWidget {
  const _PreferencesGroup({
    required this.languageName,
    required this.onLanguageTap,
    required this.onAppearanceTap,
    required this.onNotificationsTap,
  });

  final String languageName;
  final VoidCallback onLanguageTap;
  final VoidCallback onAppearanceTap;
  final VoidCallback onNotificationsTap;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return KezinListGroup(
      rounded: true,
      children: [
        KezinSettingsRow(
          title: l10n.notificationsTitle,
          leadingIcon: KezinIcons.bell,
          leadingTone: KezinSettingsLeadingTone.primary,
          onTap: onNotificationsTap,
        ),
        KezinSettingsRow(
          title: l10n.appearanceTitle,
          leadingIcon: KezinIcons.visibility,
          leadingTone: KezinSettingsLeadingTone.primary,
          onTap: onAppearanceTap,
        ),
        KezinSettingsRow(
          title: l10n.languageTitle,
          leadingIcon: KezinIcons.text,
          leadingTone: KezinSettingsLeadingTone.primary,
          value: languageName,
          onTap: onLanguageTap,
        ),
      ],
    );
  }
}

/// The non-personalized feed switch (BRQ-02 S4 step 2).
class _FeedGroup extends StatelessWidget {
  const _FeedGroup({required this.personalized, required this.saving});

  final bool personalized;
  final bool saving;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return KezinListGroup(
      rounded: true,
      children: [
        KezinSettingsRow(
          title: l10n.settingsFeedTitle,
          description: l10n.settingsFeedDescription,
          accessory: KezinSettingsAccessory.toggle,
          selected: !personalized,
          loading: saving,
          onSwitchChanged: (off) => context.read<SettingsBloc>().add(
            SettingsEvent.feedChanged(personalized: !off),
          ),
        ),
      ],
    );
  }
}

/// The consents as checkboxes, never switches (BRQ-02 S4 step 2, R6).
class _ConsentsSection extends StatelessWidget {
  const _ConsentsSection({
    required this.data,
    required this.saving,
    required this.onWithdrawPersonalData,
  });

  final SettingsData data;
  final Set<SettingsChange> saving;
  final VoidCallback onWithdrawPersonalData;

  static KezinCheckboxSelection _selection({required bool granted}) => granted
      ? KezinCheckboxSelection.checked
      : KezinCheckboxSelection.unchecked;

  KezinFieldAvailability _availability(SettingsChange change) =>
      saving.contains(change)
      ? KezinFieldAvailability.disabled
      : KezinFieldAvailability.enabled;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final bloc = context.read<SettingsBloc>();
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: KezinSpacing.spacing12,
      children: [
        Text(
          l10n.settingsConsentsTitle,
          style: context.kezinText.titleMedium?.copyWith(
            color: context.kezinColors.onSurface,
          ),
        ),
        KezinCheckbox(
          selection: _selection(granted: data.personalData.granted),
          label: l10n.settingsConsentPersonalDataLabel,
          description: l10n.settingsConsentPersonalDataDescription,
          // Only unticking does anything: it asks to delete the account (A7);
          // the box stays ticked meanwhile.
          onChanged: (granted) {
            if (!granted) onWithdrawPersonalData();
          },
        ),
        KezinCheckbox(
          selection: _selection(granted: data.location.granted),
          label: l10n.settingsConsentLocationLabel,
          description: l10n.settingsConsentLocationDescription,
          availability: _availability(SettingsChange.location),
          onChanged: (granted) => bloc.add(
            SettingsEvent.consentChanged(
              kind: ConsentKind.location,
              granted: granted,
            ),
          ),
        ),
        KezinCheckbox(
          selection: _selection(granted: data.marketing.granted),
          label: l10n.settingsConsentMarketingLabel,
          description: [
            l10n.settingsConsentMarketingDescription(data.marketingMaxPerWeek),
            // The text changed materially: the consent was switched off and
            // the user is told why (BRQ-10 A8).
            if (data.marketing.resetForNewText)
              l10n.settingsConsentMarketingReset,
          ].join('\n'),
          availability: _availability(SettingsChange.marketing),
          onChanged: (granted) => bloc.add(
            SettingsEvent.consentChanged(
              kind: ConsentKind.marketing,
              granted: granted,
            ),
          ),
        ),
      ],
    );
  }
}

/// The account pages. A row shows only when the app can open its page.
class _AccountGroup extends StatelessWidget {
  const _AccountGroup({
    required this.onDownloadData,
    this.onCommercial,
    this.onDevices,
    this.onBlockedUsers,
    this.onDocuments,
    this.onReportProblem,
  });

  final VoidCallback onDownloadData;
  final VoidCallback? onCommercial;
  final VoidCallback? onDevices;
  final VoidCallback? onBlockedUsers;
  final VoidCallback? onDocuments;
  final VoidCallback? onReportProblem;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return KezinListGroup(
      rounded: true,
      children: [
        if (onCommercial case final onCommercial?)
          KezinSettingsRow(
            title: l10n.settingsCommercial,
            description: l10n.settingsCommercialDescription,
            onTap: onCommercial,
          ),
        if (onDevices case final onDevices?)
          KezinSettingsRow(title: l10n.settingsDevices, onTap: onDevices),
        if (onBlockedUsers case final onBlocked?)
          KezinSettingsRow(title: l10n.settingsBlockedUsers, onTap: onBlocked),
        KezinSettingsRow(
          title: l10n.settingsDownloadData,
          onTap: onDownloadData,
        ),
        if (onDocuments case final onDocuments?)
          KezinSettingsRow(title: l10n.settingsDocuments, onTap: onDocuments),
        if (onReportProblem case final onReport?)
          KezinSettingsRow(title: l10n.settingsReportProblem, onTap: onReport),
      ],
    );
  }
}

/// Signing out and deleting the account, apart from the rest.
class _LeaveGroup extends StatelessWidget {
  const _LeaveGroup({required this.onDeleteAccount, this.onSignOut});

  final VoidCallback onDeleteAccount;
  final VoidCallback? onSignOut;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return KezinListGroup(
      rounded: true,
      children: [
        if (onSignOut case final onSignOut?)
          KezinListAction(title: l10n.settingsSignOut, onPressed: onSignOut),
        KezinListAction(
          title: l10n.settingsDeleteAccount,
          tone: KezinActionTone.destructive,
          onPressed: onDeleteAccount,
        ),
      ],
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
      illustration: offline
          ? StatusIllustration.offline
          : StatusIllustration.error,
      title: offline ? l10n.settingsOfflineTitle : l10n.settingsErrorTitle,
      description: failure.messageTextOrDefault(context),
      primaryActionLabel: l10n.settingsRetry,
      onPrimaryAction: onRetry,
      primaryActionLoading: retrying,
    );
  }
}
