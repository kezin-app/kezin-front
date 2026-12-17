import 'dart:async';

import 'package:admin_auth/src/common/domain/entities/staff_session_end_reason.dart';
import 'package:admin_auth/src/common/presentation/extensions/admin_auth_context_x.dart';
import 'package:admin_auth/src/common/presentation/extensions/staff_session_end_reason_text_x.dart';
import 'package:admin_auth/src/features/sign_in/presentation/blocs/sign_in/sign_in_bloc.dart';
import 'package:admin_auth/src/features/sign_in/presentation/extensions/sign_in_failure_text_x.dart';
import 'package:auto_route/auto_route.dart';
import 'package:core/core.dart';
import 'package:design_system/design_system.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared/ui_desktop.dart';

/// Staff sign-in with e-mail and password (BRQ-13 R11, A16; D-32): no code
/// step. A failure shows above the fields; a lockout disables the button for
/// the locked e-mail until its end. After the server ended the session, the
/// reason shows first.
@RoutePage()
class AdminSignInScreen extends StatefulWidget {
  const AdminSignInScreen({super.key});

  @override
  State<AdminSignInScreen> createState() => _AdminSignInScreenState();
}

class _AdminSignInScreenState extends State<AdminSignInScreen> {
  final FocusNode _passwordFocusNode = FocusNode();
  Timer? _lockTimer;

  @override
  void dispose() {
    _lockTimer?.cancel();
    _passwordFocusNode.dispose();
    super.dispose();
  }

  void _scheduleUnlock(DateTime? lockedUntil) {
    _lockTimer?.cancel();
    _lockTimer = null;
    if (lockedUntil == null) return;
    final remaining = lockedUntil.difference(DateTime.now());
    final bloc = context.read<SignInBloc>();
    _lockTimer = Timer(
      remaining.isNegative ? Duration.zero : remaining,
      () => bloc.add(const SignInEvent.lockExpired()),
    );
  }

  void _submit() =>
      context.read<SignInBloc>().add(const SignInEvent.submitted());

  @override
  Widget build(BuildContext context) => BlocConsumer<SignInBloc, SignInState>(
    listenWhen: (previous, current) =>
        previous.lockedUntil != current.lockedUntil,
    listener: (context, state) => _scheduleUnlock(state.lockedUntil),
    builder: (context, state) {
      final bloc = context.read<SignInBloc>();
      final availability = state.isEditable
          ? DsFieldAvailability.enabled
          : DsFieldAvailability.disabled;
      final failure = state.visibleFailure;
      return AdminPageTitle(
        title: context.l10n.authTitle,
        child: Scaffold(
          body: SafeArea(
            child: Center(
              child: SingleChildScrollView(
                padding: const EdgeInsets.all(DsSpacing.spacing24),
                child: ConstrainedBox(
                  constraints: const BoxConstraints(
                    maxWidth: DsSize.dialogAlertMaxWidth,
                  ),
                  child: AutofillGroup(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Semantics(
                          header: true,
                          child: Text(
                            context.l10n.authTitle,
                            style: context.dsText.headlineSmall,
                          ),
                        ),
                        const SizedBox(height: DsSpacing.spacing24),
                        if (state.sessionEndReason case final reason?)
                          _SessionEndedNotice(reason: reason),
                        if (failure != null) ...[
                          DsBanner(
                            title: failure.signInMessage(context),
                            tone: DsBannerTone.error,
                          ),
                          const SizedBox(height: DsSpacing.spacing16),
                        ],
                        DsTextField(
                          label: context.l10n.authEmailLabel,
                          autofocus: true,
                          availability: availability,
                          keyboardType: TextInputType.emailAddress,
                          textInputAction: TextInputAction.next,
                          autocorrect: false,
                          autofillHints: const [
                            AutofillHints.username,
                            AutofillHints.email,
                          ],
                          onChanged: (value) =>
                              bloc.add(SignInEvent.emailChanged(value)),
                          onSubmitted: (_) => bloc.state.canSubmit
                              ? _submit()
                              : _passwordFocusNode.requestFocus(),
                        ),
                        const SizedBox(height: DsSpacing.spacing16),
                        DsPasswordField(
                          label: context.l10n.authPasswordLabel,
                          focusNode: _passwordFocusNode,
                          availability: availability,
                          textInputAction: TextInputAction.done,
                          onChanged: (value) =>
                              bloc.add(SignInEvent.passwordChanged(value)),
                          onSubmitted: (_) => _submit(),
                        ),
                        const SizedBox(height: DsSpacing.spacing24),
                        DsButton(
                          label: context.l10n.authSubmit,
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
        ),
      );
    },
  );
}

/// "Signed out after 30 minutes of inactivity" or "Your session has ended"
/// (BRQ-13 A16).
class _SessionEndedNotice extends StatelessWidget {
  const _SessionEndedNotice({required this.reason});

  final StaffSessionEndReason reason;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.only(bottom: DsSpacing.spacing16),
    child: DsBanner(title: reason.message(context)),
  );
}
