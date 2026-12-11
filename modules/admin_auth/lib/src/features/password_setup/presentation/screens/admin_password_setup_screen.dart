import 'dart:async';

import 'package:admin_auth/src/common/config/constants/admin_auth_navigation_paths.dart';
import 'package:admin_auth/src/common/config/router/admin_auth_router.dart';
import 'package:admin_auth/src/common/presentation/extensions/admin_auth_context_x.dart';
import 'package:admin_auth/src/features/password_setup/presentation/blocs/password_setup/password_setup_bloc.dart';
import 'package:admin_auth/src/features/password_setup/presentation/extensions/password_setup_failure_text_x.dart';
import 'package:auto_route/auto_route.dart';
import 'package:core/core.dart';
import 'package:design_system/design_system.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared/shared.dart';
import 'package:shared/ui_desktop.dart';

/// First password of a staff account from its one-time setup link
/// (BRQ-13 §4.3, R11; D-10). Opened without a session; a used, expired or
/// malformed link shows a full-screen state. After the password is set the
/// sign-in screen opens with a confirmation.
@RoutePage()
class AdminPasswordSetupScreen extends StatefulWidget
    implements AutoRouteWrapper {
  const AdminPasswordSetupScreen({
    @QueryParam(AdminAuthNavigationPaths.passwordSetupTokenQuery) this.token,
    super.key,
  });

  /// The setup token of the link.
  final String? token;

  @override
  Widget wrappedRoute(BuildContext context) => BlocProvider(
    create: (context) => context.di<PasswordSetupBloc>(param1: token),
    child: this,
  );

  @override
  State<AdminPasswordSetupScreen> createState() =>
      _AdminPasswordSetupScreenState();
}

class _AdminPasswordSetupScreenState extends State<AdminPasswordSetupScreen> {
  final TextEditingController _passwordController = TextEditingController();
  final TextEditingController _confirmationController = TextEditingController();
  final FocusNode _confirmationFocusNode = FocusNode();

  @override
  void initState() {
    super.initState();
    if (widget.token != null) {
      // The bloc already holds the token; the one-time token must not stay
      // in the address bar or the browser history (BRQ-13 R11).
      WidgetsBinding.instance.addPostFrameCallback((_) => _hideToken());
    }
  }

  void _hideToken() => unawaited(
    SystemNavigator.routeInformationUpdated(
      uri: Uri(
        path:
            '/${AdminAuthNavigationPaths.signIn}/'
            '${AdminAuthNavigationPaths.passwordSetup}',
      ),
      replace: true,
    ),
  );

  @override
  void dispose() {
    _passwordController.dispose();
    _confirmationController.dispose();
    _confirmationFocusNode.dispose();
    super.dispose();
  }

  void _submit() => context.read<PasswordSetupBloc>().add(
    const PasswordSetupEvent.submitted(),
  );

  void _goToSignIn() => unawaited(
    context.router.replace(const AdminSignInRoute()),
  );

  void _onRequestEnded(BuildContext context, PasswordSetupState state) {
    // The bloc drops the password values once a request ends; the fields
    // follow. A broken rule sends nothing and keeps them for correction.
    if (state.password.isEmpty) _passwordController.clear();
    if (state.confirmation.isEmpty) _confirmationController.clear();
    if (!state.status.isSuccess) return;

    final router = context.router;
    final message = context.l10n.passwordSetupSuccess;
    _goToSignIn();
    // Shown after the frame that builds the sign-in screen, through the
    // app's messenger, so it is not tied to this screen's scaffold.
    WidgetsBinding.instance.addPostFrameCallback((_) {
      final signInContext = router.navigatorKey.currentContext;
      if (signInContext == null || !signInContext.mounted) return;
      KezinSnackbar.show(
        signInContext,
        message: message,
        tone: KezinSnackbarTone.success,
      );
    });
  }

  @override
  Widget build(BuildContext context) =>
      BlocConsumer<PasswordSetupBloc, PasswordSetupState>(
        listenWhen: (previous, current) =>
            previous.status.isLoading && !current.status.isLoading,
        listener: _onRequestEnded,
        builder: (context, state) {
          if (state.linkInvalid) {
            return Scaffold(
              body: AdminAnswerPageFrame(
                child: KezinAnswerPage(
                  status: KezinAnswerPageStatus.error,
                  title: context.l10n.passwordSetupLinkInvalidTitle,
                  description: context.l10n.passwordSetupLinkInvalidDescription,
                  primaryActionLabel: context.l10n.passwordSetupGoToSignIn,
                  onPrimaryAction: _goToSignIn,
                ),
              ),
            );
          }

          final bloc = context.read<PasswordSetupBloc>();
          final availability = state.isEditable
              ? KezinFieldAvailability.enabled
              : KezinFieldAvailability.disabled;
          final failure = state.failure;
          final bannerText = failure.bannerText(context);
          return Scaffold(
            body: SafeArea(
              child: Center(
                child: SingleChildScrollView(
                  padding: const EdgeInsets.all(KezinSpacing.spacing24),
                  child: ConstrainedBox(
                    constraints: const BoxConstraints(
                      maxWidth: KezinSize.dialogAlertMaxWidth,
                    ),
                    child: AutofillGroup(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Semantics(
                            header: true,
                            child: Text(
                              context.l10n.passwordSetupTitle,
                              style: context.kezinText.headlineSmall,
                            ),
                          ),
                          const SizedBox(height: KezinSpacing.spacing8),
                          Text(
                            context.l10n.passwordSetupDescription,
                            style: context.kezinText.bodyMedium,
                          ),
                          const SizedBox(height: KezinSpacing.spacing24),
                          if (bannerText != null) ...[
                            KezinBanner(
                              title: bannerText,
                              tone: KezinBannerTone.error,
                            ),
                            const SizedBox(height: KezinSpacing.spacing16),
                          ],
                          KezinPasswordField(
                            label: context.l10n.passwordSetupPasswordLabel,
                            controller: _passwordController,
                            helperText:
                                context.l10n.passwordSetupPasswordHelper,
                            errorText: failure.passwordErrorText(context),
                            autofocus: true,
                            newPassword: true,
                            availability: availability,
                            textInputAction: TextInputAction.next,
                            onChanged: (value) => bloc.add(
                              PasswordSetupEvent.passwordChanged(value),
                            ),
                            onSubmitted: (_) =>
                                _confirmationFocusNode.requestFocus(),
                          ),
                          const SizedBox(height: KezinSpacing.spacing16),
                          KezinPasswordField(
                            label: context.l10n.passwordSetupConfirmationLabel,
                            controller: _confirmationController,
                            focusNode: _confirmationFocusNode,
                            errorText: failure.confirmationErrorText(context),
                            newPassword: true,
                            availability: availability,
                            textInputAction: TextInputAction.done,
                            onChanged: (value) => bloc.add(
                              PasswordSetupEvent.confirmationChanged(value),
                            ),
                            onSubmitted: (_) => _submit(),
                          ),
                          const SizedBox(height: KezinSpacing.spacing24),
                          KezinButton(
                            label: context.l10n.passwordSetupSubmit,
                            loading: state.status.isLoading,
                            onPressed: state.canSubmit ? _submit : null,
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              ),
            ),
          );
        },
      );
}
