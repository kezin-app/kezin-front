import 'package:admin_moderation/src/common/presentation/extensions/admin_moderation_context_x.dart';
import 'package:admin_moderation/src/features/queue/presentation/blocs/case_search/case_search_bloc.dart';
import 'package:core/core.dart';
import 'package:design_system/design_system.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared/admin_navigation.dart';
import 'package:shared/shared.dart';

/// Opens a case by its number, also an answered or closed one, which the
/// queue does not list (BRQ-13 S1 step 2). Needs the `CaseSearchBloc` above
/// it.
class QueueCaseSearch extends StatefulWidget {
  const QueueCaseSearch({super.key});

  @override
  State<QueueCaseSearch> createState() => _QueueCaseSearchState();
}

class _QueueCaseSearchState extends State<QueueCaseSearch> {
  final _controller = TextEditingController();

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  void _submit() {
    final number = _controller.text.trim();
    if (number.isEmpty) return;
    context.read<CaseSearchBloc>().add(CaseSearchSubmittedEvent(number));
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return BlocConsumer<CaseSearchBloc, CaseSearchState>(
      listenWhen: (previous, current) => previous.status != current.status,
      listener: (context, state) {
        final failure = state.failure;
        final caseId = state.caseId;
        if (failure != null) {
          KezinSnackbar.show(
            context,
            message: failure.messageTextOrDefault(context),
            tone: KezinSnackbarTone.error,
          );
        } else if (state.status is SuccessStateStatus) {
          if (caseId == null) {
            KezinSnackbar.show(context, message: l10n.queueCaseNotFound);
          } else {
            _controller.clear();
            context.openAdminPath(AdminModerationPaths.caseOf(caseId));
          }
        }
      },
      builder: (context, state) {
        final busy = state.status.isLoading;
        return Row(
          spacing: KezinSpacing.spacing8,
          children: [
            Expanded(
              child: KezinSearchBar(
                placeholder: l10n.queueCaseSearchHint,
                controller: _controller,
                onSubmitted: (_) => _submit(),
              ),
            ),
            ValueListenableBuilder(
              valueListenable: _controller,
              builder: (context, value, _) => KezinButton(
                label: l10n.queueCaseSearchSubmit,
                type: KezinButtonType.outlined,
                expand: false,
                loading: busy,
                onPressed: busy || value.text.trim().isEmpty ? null : _submit,
              ),
            ),
          ],
        );
      },
    );
  }
}
