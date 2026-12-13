import 'package:admin_moderation/src/common/presentation/extensions/admin_moderation_context_x.dart';
import 'package:admin_moderation/src/common/presentation/widgets/reload_on_return.dart';
import 'package:admin_moderation/src/features/case/domain/entities/case_list_item.dart';
import 'package:admin_moderation/src/features/case/presentation/blocs/case_list/case_list_bloc.dart';
import 'package:admin_moderation/src/features/case/presentation/widgets/case_group_view.dart';
import 'package:auto_route/auto_route.dart';
import 'package:core/core.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';

/// A case group as the list of its member cases (BRQ-13 A3; D-36), at
/// `/home/moderation/groups/:groupId`.
@RoutePage()
class AdminCaseGroupScreen extends StatelessWidget implements AutoRouteWrapper {
  const AdminCaseGroupScreen({
    @PathParam('groupId') required this.groupId,
    super.key,
  });

  final String groupId;

  @override
  Widget wrappedRoute(BuildContext context) => BlocProvider(
    create: (context) =>
        sl<CaseListBloc>()
          ..add(CaseListStartedEvent(CaseListQuery.group(groupId))),
    child: this,
  );

  @override
  Widget build(BuildContext context) => ReloadOnReturn(
    onReturn: () =>
        context.read<CaseListBloc>().add(const CaseListRefreshedEvent()),
    child: CaseGroupView(title: context.l10n.caseGroupTitle),
  );
}
