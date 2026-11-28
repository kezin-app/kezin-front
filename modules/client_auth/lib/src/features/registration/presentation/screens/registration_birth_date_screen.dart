import 'dart:async';

import 'package:auto_route/auto_route.dart';
import 'package:client_auth/src/common/config/router/client_auth_router.dart';
import 'package:client_auth/src/common/presentation/extensions/client_auth_context_x.dart';
import 'package:client_auth/src/features/registration/domain/failures/registration_age_failure.dart';
import 'package:client_auth/src/features/registration/domain/rules/registration_age.dart';
import 'package:client_auth/src/features/registration/presentation/blocs/registration/registration_bloc.dart';
import 'package:client_auth/src/features/registration/presentation/extensions/registration_failure_text_x.dart';
import 'package:client_auth/src/features/registration/presentation/widgets/registration_step_layout.dart';
import 'package:clock/clock.dart';
import 'package:core/core.dart';
import 'package:design_system/design_system.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';

/// Registration, step 2 (BRQ-01 S5.3, R10, A14, AC10): the date of birth,
/// no future dates and none before 1900 (D5). Under 18 in Asia/Almaty
/// replaces the flow with the stop screen and sends nothing.
@RoutePage()
class RegistrationBirthDateScreen extends StatelessWidget {
  const RegistrationBirthDateScreen({super.key});

  /// The earliest date of birth the field accepts (D5).
  static final DateTime firstDate = DateTime(1900);

  void _onAgeChanged(BuildContext context, RegistrationState state) {
    switch (state.ageStatus) {
      case SuccessStateStatus():
        unawaited(context.router.push(const RegistrationProfileRoute()));
      case ErrorStateStatus(:final failure):
        if (failure is UnderMinimumAgeFailure) {
          // A stop: Back leaves the registration, not the stop screen.
          unawaited(
            context.router.replaceAll([const RegistrationUnderAgeRoute()]),
          );
        } else {
          KezinSnackbar.show(
            context,
            message: failure.registrationMessage(context),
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
    final bloc = context.read<RegistrationBloc>();
    return BlocConsumer<RegistrationBloc, RegistrationState>(
      listenWhen: (previous, current) =>
          previous.ageStatus != current.ageStatus,
      listener: _onAgeChanged,
      builder: (context, state) => RegistrationStepLayout(
        step: 2,
        headline: l10n.registrationBirthDateHeadline,
        description: l10n.registrationBirthDateDescription(
          RegistrationAge.minimum,
        ),
        action: KezinButton(
          label: l10n.registrationContinue,
          loading: state.ageStatus.isLoading,
          onPressed: state.dateOfBirth == null
              ? null
              : () => bloc.add(const RegistrationEvent.dateOfBirthSubmitted()),
        ),
        children: [
          KezinDateField(
            label: l10n.registrationBirthDateLabel,
            pickerTitle: l10n.registrationBirthDateLabel,
            confirmLabel: l10n.registrationBirthDateConfirm,
            firstDate: firstDate,
            lastDate: DateUtils.dateOnly(clock.now()),
            value: state.dateOfBirth,
            required: true,
            useRootNavigator: true,
            onChanged: (date) =>
                bloc.add(RegistrationEvent.dateOfBirthChanged(date)),
          ),
        ],
      ),
    );
  }
}
