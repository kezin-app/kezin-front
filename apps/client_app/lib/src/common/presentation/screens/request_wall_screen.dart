import 'dart:math' as math;

import 'package:auto_route/auto_route.dart';
import 'package:client_app/src/common/client_app_localization_x.dart';
import 'package:design_system/design_system.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared/shared.dart';

/// What a guest sees when a link or notification opens one of their requests
/// (BRQ-02 S8 step 1, A18): the registration wall and Back, with no request
/// loaded. Registering or signing in stores [requestId] as the pending
/// destination, so the same request opens afterwards (Story 101.7).
@RoutePage()
class RequestWallScreen extends StatelessWidget {
  const RequestWallScreen({@PathParam() required this.requestId, super.key});

  final String requestId;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final shared = SharedLocalizations.of(context);
    final padding =
        MediaQuery.paddingOf(context) +
        const EdgeInsets.all(KezinSpacing.spacing24);
    return Scaffold(
      appBar: AppBar(),
      body: LayoutBuilder(
        builder: (context, constraints) => SingleChildScrollView(
          padding: padding,
          child: ConstrainedBox(
            constraints: BoxConstraints(
              minHeight: math.max(0, constraints.maxHeight - padding.vertical),
            ),
            child: Center(
              child: KezinRegistrationWall(
                title: l10n.requestWallTitle,
                description: l10n.requestWallDescription,
                benefits: [
                  l10n.otherProfileWallBenefitProfiles,
                  l10n.otherProfileWallBenefitJoin,
                  l10n.otherProfileWallBenefitChats,
                ],
                registerLabel: shared.registrationWallRegister,
                onRegister: () => context.startSignIn(
                  intent: PendingDestination.request(requestId),
                  mode: SignInMode.register,
                ),
                signInLabel: shared.registrationWallSignIn,
                onSignIn: () => context.startSignIn(
                  intent: PendingDestination.request(requestId),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
