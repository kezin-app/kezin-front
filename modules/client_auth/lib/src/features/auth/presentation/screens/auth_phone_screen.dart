import 'dart:async';

import 'package:auto_route/auto_route.dart';
import 'package:client_auth/src/common/config/router/client_auth_router.dart';
import 'package:client_auth/src/common/presentation/extensions/client_auth_context_x.dart';
import 'package:client_auth/src/features/auth/domain/entities/phone_number.dart';
import 'package:client_auth/src/features/auth/domain/failures/invalid_phone_number_failure.dart';
import 'package:client_auth/src/features/auth/domain/failures/otp_limit_failure.dart';
import 'package:client_auth/src/features/auth/presentation/blocs/auth_phone/auth_phone_bloc.dart';
import 'package:client_auth/src/features/auth/presentation/extensions/auth_failure_text_x.dart';
import 'package:client_auth/src/features/auth/presentation/widgets/auth_otp_limit_sheet.dart';
import 'package:core/core.dart';
import 'package:design_system/design_system.dart';
import 'package:design_system/ui_mobile.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared/shared.dart';

/// Sign-in, step 1: the phone number, +7 preselected (BRQ-01 S3.1, A7,
/// A10, A11).
@RoutePage()
class AuthPhoneScreen extends StatefulWidget implements AutoRouteWrapper {
  const AuthPhoneScreen({super.key});

  @override
  Widget wrappedRoute(BuildContext context) => BlocProvider(
    create: (context) => context.di<AuthPhoneBloc>(),
    child: this,
  );

  @override
  State<AuthPhoneScreen> createState() => _AuthPhoneScreenState();
}

class _AuthPhoneScreenState extends State<AuthPhoneScreen> {
  final TextEditingController _controller = TextEditingController();
  KezinCountry _country = KezinCountry.fallback;

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  PhoneNumber get _phone => PhoneNumber(
    dialCode: _country.dialCode,
    nationalNumber: _country.nationalDigits(_controller.text),
    nationalLength: _country.nationalLength,
  );

  void _submit() =>
      context.read<AuthPhoneBloc>().add(AuthPhoneEvent.submitted(_phone));

  void _edited() =>
      context.read<AuthPhoneBloc>().add(const AuthPhoneEvent.edited());

  Future<void> _pickCountry() async {
    final picked = await KezinBottomSheet.show<KezinCountry>(
      context,
      useRootNavigator: true,
      builder: (sheetContext) => KezinBottomSheet<KezinCountry>(
        title: context.l10n.authCountryTitle,
        child: KezinCountryList(
          selected: _country,
          onSelected: (country) => Navigator.of(sheetContext).pop(country),
        ),
      ),
    );
    if (picked == null || picked == _country || !mounted) return;
    setState(() => _country = picked);
    _edited();
  }

  Future<void> _onStateChanged(
    BuildContext context,
    AuthPhoneState state,
  ) async {
    switch (state.status) {
      case SuccessStateStatus():
        final phone = state.phone;
        final request = state.request;
        if (phone != null && request != null) {
          final bloc = context.read<AuthPhoneBloc>();
          await context.router.push(
            AuthCodeRoute(phone: phone, request: request),
          );
          if (!bloc.isClosed) bloc.add(const AuthPhoneEvent.codeStepClosed());
        }
      case ErrorStateStatus(:final failure):
        switch (failure) {
          // Shown under the field.
          case InvalidPhoneNumberFailure():
            break;
          case OtpLimitFailure():
            await AuthOtpLimitSheet.show(
              context,
              failure: failure,
              onRetry: _submit,
              // The number is on this screen already.
              onBack: () {},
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
    // The flow opens over the guest shell (BRQ-01 R18, AC22): closing its
    // first screen pops the whole flow from the root router.
    final flowRouter = context.router.parent<StackRouter>();
    final close = flowRouter != null && flowRouter.canPop()
        ? () => unawaited(flowRouter.maybePop())
        : null;
    return BlocConsumer<AuthPhoneBloc, AuthPhoneState>(
      listenWhen: (previous, current) => previous.status != current.status,
      listener: _onStateChanged,
      builder: (context, state) {
        final invalid = switch (state.status) {
          ErrorStateStatus(:final failure) =>
            failure is InvalidPhoneNumberFailure,
          _ => false,
        };
        return Scaffold(
          appBar: KezinAppBar(
            title: l10n.authTitle,
            showBack: close != null,
            onBack: close,
          ),
          body: SafeArea(
            child: SingleChildScrollView(
              padding: const EdgeInsets.all(KezinSpacing.spacing16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                spacing: KezinSpacing.spacing16,
                children: [
                  const KezinAuthHero(),
                  Semantics(
                    header: true,
                    child: Text(
                      l10n.authPhoneHeadline,
                      style: text.headlineSmall?.copyWith(
                        color: scheme.onSurface,
                      ),
                    ),
                  ),
                  Text(
                    l10n.authPhoneDescription,
                    style: text.bodyMedium?.copyWith(
                      color: scheme.onSurfaceVariant,
                    ),
                  ),
                  KezinPhoneField(
                    label: l10n.authPhoneLabel,
                    country: _country,
                    onCountryPressed: () => unawaited(_pickCountry()),
                    controller: _controller,
                    placeholder: l10n.authPhonePlaceholder,
                    errorText: invalid ? l10n.authPhoneInvalid : null,
                    textInputAction: TextInputAction.done,
                    onChanged: (_) => _edited(),
                    onSubmitted: (_) => _submit(),
                  ),
                  KezinButton(
                    label: l10n.authGetCode,
                    loading: state.status.isLoading,
                    onPressed: _submit,
                  ),
                ],
              ),
            ),
          ),
        );
      },
    );
  }
}
