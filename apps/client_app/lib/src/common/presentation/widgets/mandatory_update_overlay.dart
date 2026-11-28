import 'package:client_app/src/common/client_app_localization_x.dart';
import 'package:client_auth/client_auth.dart';
import 'package:design_system/design_system.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';

/// The blocking full-screen state below the minimum supported version
/// (BRQ-01 S9.3, R15, AC17): only "Update", no Back. It fills the stack it
/// sits in and covers everything behind it, guests included. When the store
/// cannot be opened the action reads "Try again" (A24).
class MandatoryUpdateOverlay extends StatelessWidget {
  const MandatoryUpdateOverlay({super.key});

  @override
  Widget build(BuildContext context) =>
      BlocBuilder<AppUpdateBloc, AppUpdateState>(
        buildWhen: (previous, current) =>
            (previous.update is AppUpdateMandatory) !=
                (current.update is AppUpdateMandatory) ||
            previous.storeFailed != current.storeFailed,
        builder: (context, state) {
          if (state.update is! AppUpdateMandatory) {
            return const SizedBox.shrink();
          }
          return Positioned.fill(
            child: PopScope(
              canPop: false,
              child: KezinAnswerPage(
                status: KezinAnswerPageStatus.empty,
                illustration: KezinIllustrations.updateRequired,
                title: context.l10n.appUpdateRequiredTitle,
                description: state.storeFailed
                    ? context.l10n.appUpdateStoreFailedDescription
                    : context.l10n.appUpdateRequiredDescription,
                primaryActionLabel: state.storeFailed
                    ? context.l10n.retry
                    : context.l10n.appUpdateAction,
                onPrimaryAction: () => context.read<AppUpdateBloc>().add(
                  const AppUpdateEvent.openStoreRequested(),
                ),
              ),
            ),
          );
        },
      );
}
