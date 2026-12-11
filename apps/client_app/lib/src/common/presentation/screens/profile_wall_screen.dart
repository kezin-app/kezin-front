import 'dart:math' as math;

import 'package:auto_route/auto_route.dart';
import 'package:client_app/src/common/client_app_localization_x.dart';
import 'package:design_system/design_system.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared/shared.dart';

/// What a guest sees when something opens someone else's profile (BRQ-01 S11,
/// A26, AC20; BRQ-02 A13, AC13; Story 102.2, D2): the registration wall and
/// Back, with no profile request and no profile data.
///
/// «Зарегистрироваться» and «Уже есть аккаунт? Войти» open the sign-in flow
/// and store [userId] as the pending destination, so the same profile opens
/// after signing in (Story 101.7).
@RoutePage()
class ProfileWallScreen extends StatelessWidget {
  const ProfileWallScreen({@PathParam() required this.userId, super.key});

  final String userId;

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
                title: l10n.otherProfileWallTitle,
                description: l10n.otherProfileWallDescription,
                benefits: [
                  l10n.otherProfileWallBenefitProfiles,
                  l10n.otherProfileWallBenefitJoin,
                  l10n.otherProfileWallBenefitChats,
                ],
                registerLabel: shared.registrationWallRegister,
                onRegister: () => context.startSignIn(
                  intent: PendingDestination.profile(userId),
                  mode: SignInMode.register,
                ),
                signInLabel: shared.registrationWallSignIn,
                onSignIn: () => context.startSignIn(
                  intent: PendingDestination.profile(userId),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
