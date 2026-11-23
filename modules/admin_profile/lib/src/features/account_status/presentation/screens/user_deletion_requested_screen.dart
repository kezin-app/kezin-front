import 'package:admin_profile/src/common/presentation/extensions/admin_profile_context_x.dart';
import 'package:auto_route/auto_route.dart';
import 'package:core/core_navigation/core_navigation_bloc.dart';
import 'package:design_system/design_system.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';

@RoutePage()
class UserDeletionRequestedScreen extends StatelessWidget {
  const UserDeletionRequestedScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(KezinSpacing.spacing16),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              KezinIcon(
                KezinIcons.trash,
                size: 56,
                color: context.kezinColors.error,
              ),
              const SizedBox(height: KezinSpacing.spacing24),
              Text(
                context.l10n.userDeletionRequestedTitle,
                textAlign: TextAlign.center,
                style: context.kezinText.headlineSmall,
              ),
              const SizedBox(height: KezinSpacing.spacing12),
              Text(
                context.l10n.userDeletionRequestedMessage,
                textAlign: TextAlign.center,
                style: context.kezinText.bodyMedium,
              ),
              const SizedBox(height: KezinSpacing.spacing32),
              KezinButton(
                onPressed: () {
                  context.router.markUrlStateForReplace();
                  context.read<CoreNavigationBloc>().add(
                    const CoreNavigationEvent.loggedOut(),
                  );
                },
                label: context.l10n.logout,
              ),
            ],
          ),
        ),
      ),
    );
  }
}
