import 'package:auto_route/auto_route.dart';
import 'package:client_safety/src/common/presentation/extensions/client_safety_context_x.dart';
import 'package:client_safety/src/common/presentation/widgets/safety_load_state.dart';
import 'package:client_safety/src/features/blocks/presentation/blocs/blocked_users/blocked_users_bloc.dart';
import 'package:client_safety/src/features/blocks/presentation/extensions/block_failure_text_x.dart';
import 'package:core/core.dart';
import 'package:design_system/design_system.dart';
import 'package:design_system/ui_mobile.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared/shared.dart';

/// Settings, Blocked users (BRQ-11 S3 step 2): the people the user blocked,
/// each with "Unblock". Unblocking is not revealed to the other person.
@RoutePage()
class BlockedUsersScreen extends StatelessWidget implements AutoRouteWrapper {
  const BlockedUsersScreen({super.key});

  @override
  Widget wrappedRoute(BuildContext context) => BlocProvider(
    create: (context) =>
        context.di<BlockedUsersBloc>()..add(const BlockedUsersEvent.started()),
    child: this,
  );

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return BlocConsumer<BlockedUsersBloc, BlockedUsersState>(
      listenWhen: (previous, current) =>
          current.failure != null && previous.failure != current.failure,
      listener: (context, state) {
        final failure = state.failure;
        if (failure == null) return;
        KezinSnackbar.show(
          context,
          message: failure.blockMessage(context),
          tone: KezinSnackbarTone.error,
        );
        context.read<BlockedUsersBloc>().add(
          const BlockedUsersEvent.noticeShown(),
        );
      },
      builder: (context, state) => Scaffold(
        appBar: KezinAppBar(title: l10n.blockedUsersTitle),
        body: SafeArea(
          child: switch (state.status) {
            SuccessStateStatus() when state.users.isEmpty => KezinAnswerPage(
              status: KezinAnswerPageStatus.empty,
              illustration: StatusIllustration.empty,
              title: l10n.blockedUsersEmptyTitle,
              description: l10n.blockedUsersEmptyDescription,
            ),
            SuccessStateStatus() => ListView(
              padding: const EdgeInsets.all(KezinSpacing.spacing16),
              children: [
                for (final user in state.users)
                  Padding(
                    padding: const EdgeInsets.only(
                      bottom: KezinSpacing.spacing8,
                    ),
                    child: Row(
                      spacing: KezinSpacing.spacing12,
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        KezinAvatar(
                          name: user.name,
                          image: resolveMediaImage(
                            user.avatarUrl,
                            baseUrl: Env.api.url,
                            maxWidth: mediaDecodeSize(context, 40),
                          ),
                        ),
                        Flexible(
                          child: Text(
                            user.name,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: context.kezinText.bodyLarge,
                          ),
                        ),
                        Flexible(
                          child: KezinButton(
                            label: l10n.blockedUsersUnblock,
                            type: KezinButtonType.outlined,
                            size: KezinButtonSize.small,
                            expand: false,
                            loading: state.unblocking == user.userId,
                            onPressed: state.unblocking == null
                                ? () => context.read<BlockedUsersBloc>().add(
                                    BlockedUsersEvent.unblocked(user.userId),
                                  )
                                : null,
                          ),
                        ),
                      ],
                    ),
                  ),
              ],
            ),
            _ => SafetyLoadState(
              failure: switch (state.status) {
                ErrorStateStatus(:final failure) => failure,
                _ => null,
              },
              retrying: state.retrying,
              onRetry: () => context.read<BlockedUsersBloc>().add(
                const BlockedUsersEvent.started(),
              ),
            ),
          },
        ),
      ),
    );
  }
}
