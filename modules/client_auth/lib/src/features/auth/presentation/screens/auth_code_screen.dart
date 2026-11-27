import 'package:auto_route/auto_route.dart';
import 'package:client_auth/src/common/presentation/extensions/client_auth_context_x.dart';
import 'package:client_auth/src/features/auth/domain/entities/phone_number.dart';
import 'package:client_auth/src/features/auth/domain/entities/sms_code_request.dart';
import 'package:client_auth/src/features/auth/domain/entities/sms_sign_in_outcome.dart';
import 'package:client_auth/src/features/auth/domain/failures/otp_code_invalid_failure.dart';
import 'package:client_auth/src/features/auth/domain/failures/otp_code_unusable_failure.dart';
import 'package:client_auth/src/features/auth/domain/failures/otp_delivery_failed_failure.dart';
import 'package:client_auth/src/features/auth/domain/failures/otp_limit_failure.dart';
import 'package:client_auth/src/features/auth/presentation/blocs/auth_code/auth_code_bloc.dart';
import 'package:client_auth/src/features/auth/presentation/extensions/auth_failure_text_x.dart';
import 'package:client_auth/src/features/auth/presentation/widgets/auth_otp_limit_sheet.dart';
import 'package:client_auth/src/features/auth/presentation/widgets/auth_resend_countdown.dart';
import 'package:core/core.dart';
import 'package:design_system/design_system.dart';
import 'package:design_system/ui_mobile.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared/shared.dart';

/// Sign-in, step 2: the 6-digit SMS code (BRQ-01 S3.3–S3.4, R7, A8, A9,
/// A11). A sign-in closes the flow; a new number opens the registration.
@RoutePage()
class AuthCodeScreen extends StatefulWidget implements AutoRouteWrapper {
  const AuthCodeScreen({required this.phone, required this.request, super.key});

  final PhoneNumber phone;
  final SmsCodeRequest request;

  @override
  Widget wrappedRoute(BuildContext context) => BlocProvider(
    create: (context) =>
        context.di<AuthCodeBloc>(param1: phone, param2: request),
    child: this,
  );

  @override
  State<AuthCodeScreen> createState() => _AuthCodeScreenState();
}

class _AuthCodeScreenState extends State<AuthCodeScreen> {
  final TextEditingController _controller = TextEditingController();

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  void _submit(String code) =>
      context.read<AuthCodeBloc>().add(AuthCodeEvent.submitted(code));

  void _resend() =>
      context.read<AuthCodeBloc>().add(const AuthCodeEvent.resendRequested());

  void _onVerifyChanged(BuildContext context, AuthCodeState state) {
    switch (state.status) {
      case SuccessStateStatus():
        switch (state.outcome) {
          // The root resolver drops the flow once the user loads (D6).
          case SmsSignedIn():
            context.read<CoreNavigationBloc>().add(
              const CoreNavigationEvent.authenticated(),
            );
          case SmsRegistrationRequired():
            context.openClientRoute(const RegistrationRouteContract());
          case null:
            break;
        }
      case ErrorStateStatus(:final failure):
        switch (failure) {
          // Shown under the field; the wrong code is cleared.
          case OtpCodeInvalidFailure() || OtpCodeUnusableFailure():
            _controller.clear();
          default:
            KezinSnackbar.show(
              context,
              message: failure.authMessage(context),
              tone: KezinSnackbarTone.error,
            );
        }
      default:
        break;
    }
  }

  Future<void> _onResendChanged(
    BuildContext context,
    AuthCodeState state,
  ) async {
    switch (state.resendStatus) {
      case SuccessStateStatus():
        _controller.clear();
      case ErrorStateStatus(:final failure):
        switch (failure) {
          // Shown above the resend button.
          case OtpDeliveryFailedFailure():
            break;
          case OtpLimitFailure():
            final router = context.router;
            await AuthOtpLimitSheet.show(
              context,
              failure: failure,
              onRetry: _resend,
              onBack: router.maybePop,
            );
          default:
            KezinSnackbar.show(
              context,
              message: failure.authMessage(context),
              tone: KezinSnackbarTone.error,
            );
        }
      default:
        break;
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final scheme = context.kezinColors;
    final text = context.kezinText;
    return MultiBlocListener(
      listeners: [
        BlocListener<AuthCodeBloc, AuthCodeState>(
          listenWhen: (previous, current) => previous.status != current.status,
          listener: _onVerifyChanged,
        ),
        BlocListener<AuthCodeBloc, AuthCodeState>(
          listenWhen: (previous, current) =>
              previous.resendStatus != current.resendStatus,
          listener: _onResendChanged,
        ),
      ],
      child: BlocBuilder<AuthCodeBloc, AuthCodeState>(
        builder: (context, state) {
          final failure = switch (state.status) {
            ErrorStateStatus(:final failure) => failure,
            _ => null,
          };
          final unusable = failure is OtpCodeUnusableFailure;
          final verifying = state.status.isLoading;
          final codeLength = state.request.codeLength;
          final phone = state.phone;
          return Scaffold(
            appBar: KezinAppBar(title: l10n.authCodeTitle),
            body: SafeArea(
              child: SingleChildScrollView(
                padding: const EdgeInsets.all(KezinSpacing.spacing16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  spacing: KezinSpacing.spacing16,
                  children: [
                    Text(
                      l10n.authCodeSentTo(_formatPhone(phone)),
                      style: text.bodyMedium?.copyWith(
                        color: scheme.onSurfaceVariant,
                      ),
                    ),
                    KezinOtpInput(
                      length: codeLength,
                      label: l10n.authCodeLabel,
                      controller: _controller,
                      autofocus: true,
                      loading: verifying,
                      errorText: failure?.codeFieldMessage(context),
                      availability: unusable
                          ? KezinFieldAvailability.disabled
                          : KezinFieldAvailability.enabled,
                      onChanged: (_) => context.read<AuthCodeBloc>().add(
                        const AuthCodeEvent.edited(),
                      ),
                      onCompleted: _submit,
                    ),
                    AuthResendCountdown(
                      availableAt: state.request.resendAvailableAt,
                      sending: state.resendStatus.isLoading,
                      ready: unusable,
                      errorText: switch (state.resendStatus) {
                        ErrorStateStatus(:final failure)
                            when failure is OtpDeliveryFailedFailure =>
                          failure.authMessage(context),
                        _ => null,
                      },
                      onPressed: _resend,
                    ),
                    ValueListenableBuilder<TextEditingValue>(
                      valueListenable: _controller,
                      builder: (context, value, _) => KezinButton(
                        label: l10n.authCodeSubmit,
                        loading: verifying,
                        onPressed: value.text.length == codeLength && !unusable
                            ? () => _submit(value.text)
                            : null,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          );
        },
      ),
    );
  }
}

/// [phone] grouped as the phone field shows it, for example
/// `+7 701 123 45 67`.
String _formatPhone(PhoneNumber phone) {
  final country = KezinCountry.fromDialCode(phone.dialCode);
  final national = country == null
      ? phone.nationalNumber
      : country.formatNational(phone.nationalNumber);
  return '${phone.dialCode} $national';
}
