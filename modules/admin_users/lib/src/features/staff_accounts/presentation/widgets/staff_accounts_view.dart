import 'package:admin_users/src/common/presentation/blocs/user_list_bloc.dart';
import 'package:admin_users/src/common/presentation/extensions/admin_users_context_x.dart';
import 'package:admin_users/src/common/presentation/extensions/admin_users_failure_x.dart';
import 'package:admin_users/src/common/presentation/widgets/user_reason_dialog.dart';
import 'package:admin_users/src/features/staff_accounts/domain/entities/staff_account.dart';
import 'package:admin_users/src/features/staff_accounts/domain/entities/staff_account_action_params.dart';
import 'package:admin_users/src/features/staff_accounts/presentation/blocs/staff_account_action_bloc.dart';
import 'package:admin_users/src/features/staff_accounts/presentation/blocs/staff_accounts_bloc.dart';
import 'package:admin_users/src/features/staff_accounts/presentation/extensions/staff_account_labels_x.dart';
import 'package:admin_users/src/features/staff_accounts/presentation/widgets/staff_account_create_dialog.dart';
import 'package:admin_users/src/features/staff_accounts/presentation/widgets/staff_role_picker.dart';
import 'package:admin_users/src/features/staff_accounts/presentation/widgets/staff_setup_link_dialog.dart';
import 'package:core/core.dart';
import 'package:design_system/design_system.dart';
import 'package:design_system/ui_desktop.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:intl/intl.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared/admin_navigation.dart';
import 'package:shared/ui_desktop.dart';

/// The staff accounts (BRQ-13 4.2, 4.3, A17, R11; super admin only): role,
/// state, last sign-in and, in this list only, the emergency marker. The
/// super admin creates an account (its setup link is shown once), changes a
/// role, disables or enables an account, signs a member out everywhere and
/// issues a new setup link after a forgotten password; each step asks for a
/// reason in a dialog. One's own account offers neither a role change nor a
/// disable. There is no MFA state or reset (Q13).
class StaffAccountsView extends StatelessWidget {
  const StaffAccountsView({required this.onBack, super.key});

  final VoidCallback onBack;

  void _reload(BuildContext context) =>
      context.read<StaffAccountsBloc>().add(const UserListRefreshedEvent());

  Future<void> _create(BuildContext context) async {
    final created = await StaffAccountCreateDialog.show(context);
    if (created == null || !context.mounted) return;
    _reload(context);
    await StaffSetupLinkDialog.show(
      context,
      link: created.setupLink,
      memberName: created.account.displayName,
    );
  }

  Future<void> _changeRole(BuildContext context, StaffAccount account) async {
    final l10n = context.l10n;
    final role = ValueNotifier(account.role);
    final done =
        await UserReasonDialog.show<
          StaffAccountActionBloc,
          StaffAccountActionParams,
          StaffActionOutcome
        >(
          context,
          title: l10n.staffRoleChangeTitle,
          description: l10n.staffRoleChangeDescription(account.displayName),
          submitLabel: l10n.staffRoleChangeSubmit,
          note: StaffRolePicker(role: role),
          params: (reason) => StaffAccountActionParams(
            kind: StaffAccountActionKind.changeRole,
            userId: account.userId,
            reason: reason,
            role: role.value,
          ),
        );
    role.dispose();
    if (done == null || !context.mounted) return;
    KezinSnackbar.show(context, message: l10n.staffRoleChanged);
    _reload(context);
  }

  Future<void> _simple(
    BuildContext context,
    StaffAccount account,
    StaffAccountActionKind kind,
  ) async {
    final l10n = context.l10n;
    final name = account.displayName;
    final (title, description, submit, done, destructive) = switch (kind) {
      StaffAccountActionKind.disable => (
        l10n.staffDisableTitle,
        l10n.staffDisableDescription(name),
        l10n.staffDisableSubmit,
        l10n.staffDisabled,
        true,
      ),
      StaffAccountActionKind.enable => (
        l10n.staffEnableTitle,
        l10n.staffEnableDescription(name),
        l10n.staffEnableSubmit,
        l10n.staffEnabled,
        false,
      ),
      StaffAccountActionKind.revokeSessions => (
        l10n.staffRevokeTitle,
        l10n.staffRevokeDescription(name),
        l10n.staffRevokeSubmit,
        l10n.staffRevoked,
        true,
      ),
      _ => (
        l10n.staffReissueTitle,
        l10n.staffReissueDescription(name),
        l10n.staffReissueSubmit,
        l10n.staffReissued,
        true,
      ),
    };
    final outcome =
        await UserReasonDialog.show<
          StaffAccountActionBloc,
          StaffAccountActionParams,
          StaffActionOutcome
        >(
          context,
          title: title,
          description: description,
          submitLabel: submit,
          destructive: destructive,
          params: (reason) => StaffAccountActionParams(
            kind: kind,
            userId: account.userId,
            reason: reason,
          ),
        );
    if (outcome == null || !context.mounted) return;
    KezinSnackbar.show(context, message: done);
    _reload(context);
    final link = outcome.setupLink;
    if (link != null) {
      await StaffSetupLinkDialog.show(
        context,
        link: link,
        memberName: account.displayName,
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return BlocBuilder<StaffAccountsBloc, UserListState<OpenedStaffAccounts>>(
      builder: (context, state) {
        final failure = state.failure;
        if (failure != null && failure.isForbidden) {
          return const Center(child: AdminNotAvailableState());
        }
        final bloc = context.read<StaffAccountsBloc>();
        final opened = state.data;
        final loading = state.status.isLoading;
        final format = DateFormat.yMd(l10n.localeName).add_Hm();
        return Padding(
          padding: const EdgeInsets.all(KezinSpacing.spacing24),
          child: KezinTable<StaffAccount>(
            rows: opened?.accounts ?? const [],
            loading: loading && !state.refreshing,
            empty: KezinTableMessage(
              title: l10n.staffEmptyTitle,
              description: l10n.staffEmptyDescription,
            ),
            error: failure == null || opened != null
                ? null
                : KezinTableMessage(
                    title: failure is NoConnectionFailure
                        ? l10n.usersOfflineTitle
                        : l10n.usersErrorTitle,
                    description: failure.usersMessage(l10n),
                    actionLabel: l10n.usersRetry,
                    onAction: () => bloc.add(const UserListRefreshedEvent()),
                  ),
            header: KezinTableHeader(
              title: l10n.staffTitle,
              description: l10n.staffSubtitle,
              recordCount: opened?.totalItems,
              actions: [
                KezinButton(
                  label: l10n.usersRefresh,
                  type: KezinButtonType.text,
                  loading: loading && state.refreshing,
                  onPressed: loading && !state.refreshing
                      ? null
                      : () => bloc.add(
                          const UserListRefreshedEvent(fromButton: true),
                        ),
                ),
                KezinButton(
                  label: l10n.profileBack,
                  type: KezinButtonType.outlined,
                  onPressed: onBack,
                ),
                KezinButton(
                  label: l10n.staffCreate,
                  onPressed: () => _create(context),
                ),
              ],
            ),
            columns: [
              KezinTableColumn(
                label: l10n.staffColumnName,
                width: 220,
                flex: 1,
                cellBuilder: (context, account) => KezinTableCell.custom(
                  Row(
                    spacing: KezinSpacing.spacing8,
                    children: [
                      Flexible(
                        child: Text(
                          account.displayName,
                          overflow: TextOverflow.ellipsis,
                        ),
                      ),
                      if (account.isEmergency)
                        KezinStatusLabel(
                          label: l10n.staffEmergencyMarker,
                          tone: KezinStatusTone.warning,
                        ),
                    ],
                  ),
                ),
              ),
              KezinTableColumn(
                label: l10n.staffColumnEmail,
                width: 240,
                flex: 1,
                cellBuilder: (context, account) =>
                    KezinTableCell.text(account.email),
              ),
              KezinTableColumn(
                label: l10n.staffColumnRole,
                width: 140,
                cellBuilder: (context, account) =>
                    KezinTableCell.text(account.role.label(l10n)),
              ),
              KezinTableColumn(
                label: l10n.staffColumnState,
                width: 160,
                cellBuilder: (context, account) => KezinTableCell.status(
                  KezinStatusLabel(
                    label: account.state.label(l10n),
                    tone: account.state.tone,
                  ),
                ),
              ),
              KezinTableColumn(
                label: l10n.staffColumnLastSignIn,
                width: 170,
                cellBuilder: (context, account) => KezinTableCell.date(
                  switch (account.lastSignInAt) {
                    final at? => format.format(at.toLocal()),
                    _ => l10n.staffNeverSignedIn,
                  },
                ),
              ),
              KezinTableColumn(
                label: l10n.staffColumnActions,
                width: 640,
                cellBuilder: (context, account) {
                  final own = account.userId == opened?.selfUserId;
                  final disabled = account.state == StaffAccountState.disabled;
                  return KezinTableCell.actions([
                    if (!own)
                      KezinButton(
                        label: l10n.staffRoleChangeAction,
                        type: KezinButtonType.outlined,
                        size: KezinButtonSize.small,
                        expand: false,
                        semanticLabel: l10n.staffActionSemantics(
                          l10n.staffRoleChangeTitle,
                          account.displayName,
                        ),
                        onPressed: () => _changeRole(context, account),
                      ),
                    if (disabled)
                      KezinButton(
                        label: l10n.staffEnableAction,
                        type: KezinButtonType.outlined,
                        size: KezinButtonSize.small,
                        expand: false,
                        semanticLabel: l10n.staffActionSemantics(
                          l10n.staffEnableAction,
                          account.displayName,
                        ),
                        onPressed: () => _simple(
                          context,
                          account,
                          StaffAccountActionKind.enable,
                        ),
                      )
                    else if (!own)
                      KezinButton(
                        label: l10n.staffDisableAction,
                        type: KezinButtonType.outlined,
                        size: KezinButtonSize.small,
                        expand: false,
                        semanticLabel: l10n.staffActionSemantics(
                          l10n.staffDisableAction,
                          account.displayName,
                        ),
                        onPressed: () => _simple(
                          context,
                          account,
                          StaffAccountActionKind.disable,
                        ),
                      ),
                    KezinButton(
                      label: l10n.staffRevokeAction,
                      type: KezinButtonType.outlined,
                      size: KezinButtonSize.small,
                      expand: false,
                      semanticLabel: l10n.staffActionSemantics(
                        l10n.staffRevokeTitle,
                        account.displayName,
                      ),
                      onPressed: () => _simple(
                        context,
                        account,
                        StaffAccountActionKind.revokeSessions,
                      ),
                    ),
                    KezinButton(
                      label: l10n.staffReissueAction,
                      type: KezinButtonType.outlined,
                      size: KezinButtonSize.small,
                      expand: false,
                      semanticLabel: l10n.staffActionSemantics(
                        l10n.staffReissueTitle,
                        account.displayName,
                      ),
                      onPressed: () => _simple(
                        context,
                        account,
                        StaffAccountActionKind.reissueSetupLink,
                      ),
                    ),
                  ]);
                },
              ),
            ],
            pagination: opened == null || opened.totalPages <= 1
                ? null
                : KezinDesktopPagination(
                    currentIndex: (opened.page - 1).clamp(
                      0,
                      opened.totalPages - 1,
                    ),
                    pageCount: opened.totalPages,
                    rangeLabel: l10n.usersPagination(
                      opened.page,
                      opened.totalPages,
                    ),
                    onChanged: (index) =>
                        bloc.add(UserListPageChangedEvent(index + 1)),
                  ),
          ),
        );
      },
    );
  }
}
