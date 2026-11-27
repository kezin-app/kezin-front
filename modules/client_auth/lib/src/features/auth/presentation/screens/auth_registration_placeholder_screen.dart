import 'package:auto_route/auto_route.dart';
import 'package:client_auth/src/common/presentation/extensions/client_auth_context_x.dart';
import 'package:design_system/design_system.dart';
import 'package:material_ui/material_ui.dart';

/// What `RegistrationRouteContract` opens until the registration screens
/// (Story 101.3, D5): the number has no account yet; back returns to the
/// shell. The registration token stays held for 101.3.
@RoutePage()
class AuthRegistrationPlaceholderScreen extends StatelessWidget {
  const AuthRegistrationPlaceholderScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return Scaffold(
      body: SafeArea(
        child: KezinAnswerPage(
          status: KezinAnswerPageStatus.empty,
          title: l10n.authRegistrationTitle,
          description: l10n.authRegistrationDescription,
          primaryActionLabel: l10n.authRegistrationBack,
          // The page's own navigator: the root stack pops it and clears
          // the registration request.
          onPrimaryAction: () => Navigator.of(context).maybePop(),
        ),
      ),
    );
  }
}
