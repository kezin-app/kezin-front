import 'dart:async';

import 'package:auto_route/auto_route.dart';
import 'package:client_auth/src/common/presentation/extensions/client_auth_context_x.dart';
import 'package:client_auth/src/features/registration/domain/rules/registration_age.dart';
import 'package:design_system/design_system.dart';
import 'package:material_ui/material_ui.dart';

/// The stop of a date of birth under 18 (BRQ-01 A14, AC10, D5): the
/// explanation; no account is created and no request is sent. Back to
/// the app closes the registration.
@RoutePage()
class RegistrationUnderAgeScreen extends StatelessWidget {
  const RegistrationUnderAgeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final flowRouter = context.router.parent<StackRouter>();
    return Scaffold(
      body: SafeArea(
        child: KezinAnswerPage(
          status: KezinAnswerPageStatus.error,
          title: l10n.registrationUnderAgeTitle,
          description: l10n.registrationUnderAgeDescription(
            RegistrationAge.minimum,
          ),
          primaryActionLabel: l10n.registrationUnderAgeBack,
          onPrimaryAction: flowRouter == null
              ? null
              : () => unawaited(flowRouter.maybePop()),
        ),
      ),
    );
  }
}
