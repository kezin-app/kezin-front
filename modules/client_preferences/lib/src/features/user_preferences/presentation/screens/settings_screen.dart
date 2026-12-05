import 'dart:async';

import 'package:auto_route/auto_route.dart';
import 'package:client_preferences/src/common/config/constants/client_preferences_constants.dart';
import 'package:client_preferences/src/common/config/router/client_preferences_router.dart';
import 'package:client_preferences/src/common/presentation/extensions/client_preferences_context_x.dart';
import 'package:client_preferences/src/features/user_preferences/presentation/blocs/locale/locale_bloc.dart';
import 'package:client_preferences/src/features/user_preferences/presentation/blocs/settings/settings_bloc.dart';
import 'package:client_preferences/src/features/user_preferences/presentation/widgets/settings_content.dart';
import 'package:design_system/design_system.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared/shared.dart';

/// Settings (BRQ-02 S4 steps 1–2, R6, R11): the interface language and
/// appearance, the non-personalized feed, the notification settings and the
/// consents (precise location C2, marketing C5) as checkboxes. No analytics
/// consent exists.
@RoutePage()
class SettingsScreen extends StatelessWidget implements AutoRouteWrapper {
  const SettingsScreen({super.key});

  @override
  Widget wrappedRoute(BuildContext context) => BlocProvider(
    create: (context) =>
        context.di<SettingsBloc>()..add(const SettingsEvent.started()),
    child: this,
  );

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return BlocListener<SettingsBloc, SettingsState>(
      listenWhen: (previous, current) =>
          previous.failureSerial != current.failureSerial,
      listener: (context, state) {
        final failure = state.saveFailure;
        if (failure == null) return;
        KezinSnackbar.show(
          context,
          message: failure.messageTextOrDefault(context),
          tone: KezinSnackbarTone.error,
        );
      },
      child: Scaffold(
        appBar: AppBar(title: Text(l10n.settingsTitle)),
        body: SafeArea(
          child: SettingsContent(
            languageName: _languageName(
              context,
              context.select<LocaleBloc, String?>(
                (bloc) => bloc.state.languageCode,
              ),
            ),
            onLanguageTap: () => unawaited(
              context.router.push(const UserPreferencesLocaleRoute()),
            ),
            onAppearanceTap: () => unawaited(
              context.router.push(const UserPreferencesAppearanceRoute()),
            ),
            // The notification settings of Story 110.4.
            onNotificationsTap: () => context.openClientRoute(
              const NotificationSettingsRouteContract(),
            ),
            onDownloadData: () =>
                context.openClientRoute(const DataExportRouteContract()),
            onDeleteAccount: () =>
                context.openClientRoute(const DeleteAccountRouteContract()),
            onWithdrawPersonalData: () =>
                unawaited(_confirmWithdrawal(context)),
            onBlockedUsers:
                RepositoryProvider.of<ClientRouteRegistry>(
                  context,
                ).canOpen(const BlockedUsersRouteContract())
                ? () => context.openClientRoute(
                    const BlockedUsersRouteContract(),
                  )
                : null,
            onReportProblem:
                RepositoryProvider.of<ClientRouteRegistry>(
                  context,
                ).canOpen(const ReportRouteContract.platform())
                ? () => context.openClientRoute(
                    const ReportRouteContract.platform(),
                  )
                : null,
          ),
        ),
      ),
    );
  }

  /// Withdrawing C1 is treated as deleting the account after a confirmation
  /// (BRQ-02 A7, BRQ-01 R9): on "Continue" the deletion flow opens with the
  /// consent-withdrawn reason, and the user still confirms there.
  static Future<void> _confirmWithdrawal(BuildContext context) async {
    final l10n = context.l10n;
    final proceed = await KezinAlert.show<bool>(
      context,
      title: l10n.settingsWithdrawTitle,
      description: l10n.settingsWithdrawMessage,
      tone: KezinOverlayTone.error,
      primaryAction: KezinOverlayAction(
        label: l10n.settingsWithdrawContinue,
        value: true,
        destructive: true,
      ),
      secondaryAction: KezinOverlayAction(label: l10n.dismiss, value: false),
    );
    if ((proceed ?? false) && context.mounted) {
      context.openClientRoute(
        const DeleteAccountRouteContract(
          reason: DeleteAccountReason.consentWithdrawn,
        ),
      );
    }
  }

  static String _languageName(BuildContext context, String? code) {
    final l10n = context.l10n;
    if (code == ClientPreferencesConstants.kazakh.languageCode) {
      return l10n.languageKazakhNative;
    }
    if (code == ClientPreferencesConstants.russian.languageCode) {
      return l10n.languageRussianNative;
    }
    if (code == ClientPreferencesConstants.english.languageCode) {
      return l10n.languageEnglishNative;
    }
    return l10n.languageSystemDefault;
  }
}
