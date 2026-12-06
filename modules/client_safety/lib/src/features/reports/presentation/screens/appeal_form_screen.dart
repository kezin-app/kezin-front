import 'dart:async';

import 'package:auto_route/auto_route.dart';
import 'package:client_safety/src/common/config/constants/client_safety_constants.dart';
import 'package:client_safety/src/common/presentation/extensions/client_safety_context_x.dart';
import 'package:client_safety/src/features/reports/domain/entities/appeal_target.dart';
import 'package:client_safety/src/features/reports/presentation/blocs/appeal_form/appeal_form_bloc.dart';
import 'package:client_safety/src/features/reports/presentation/extensions/report_failure_text_x.dart';
import 'package:client_safety/src/features/reports/presentation/widgets/report_evidence_list.dart';
import 'package:core/core.dart';
import 'package:design_system/design_system.dart';
import 'package:design_system/ui_mobile.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:intl/intl.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared/shared.dart';

/// The appeal of a decision (BRQ-11 S2 step 3, S4 step 2, AC9): the decision
/// is pre-filled by the contract, the text is optional. The acknowledgment
/// shows the appeal's case number and deadline; the screen closes with
/// `true` once an appeal exists, so the request behind it reloads.
@RoutePage()
class AppealFormScreen extends StatefulWidget implements AutoRouteWrapper {
  const AppealFormScreen({
    @PathParam() required this.appealCaseId,
    @queryParam this.subject,
    super.key,
  });

  /// The id of what is appealed, as [subject] says.
  final String appealCaseId;

  /// The `name` of `AppealSubject`; a moderation decision when absent.
  final String? subject;

  AppealTarget get _target =>
      AppealTarget.fromPath(appealCaseId: appealCaseId, subject: subject);

  @override
  Widget wrappedRoute(BuildContext context) => BlocProvider(
    create: (context) => context.di<AppealFormBloc>(param1: _target),
    child: this,
  );

  @override
  State<AppealFormScreen> createState() => _AppealFormScreenState();
}

class _AppealFormScreenState extends State<AppealFormScreen> {
  final TextEditingController _text = TextEditingController();

  @override
  void dispose() {
    _text.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final locale = Localizations.localeOf(context).toLanguageTag();
    return BlocConsumer<AppealFormBloc, AppealFormState>(
      listenWhen: (previous, current) => previous.status != current.status,
      listener: (context, state) {
        final status = state.status;
        if (status is ErrorStateStatus) {
          KezinSnackbar.show(
            context,
            message: status.failure.appealMessage(context),
            tone: KezinSnackbarTone.error,
          );
        }
      },
      builder: (context, state) {
        final receipt = state.receipt;
        final submitting = state.status.isLoading;
        return Scaffold(
          appBar: KezinAppBar(title: l10n.appealTitle),
          body: SafeArea(
            child: ListView(
              padding: const EdgeInsets.all(KezinSpacing.spacing16),
              children: [
                if (receipt != null)
                  KezinReportSent(
                    title: l10n.appealSentTitle,
                    body: l10n.appealSentBody,
                    details: l10n.reportSentDetails(
                      receipt.caseNumber,
                      DateFormat.yMMMMd(
                        locale,
                      ).format(receipt.dueAt.toLocal()),
                    ),
                    doneLabel: l10n.reportSentDone,
                    onDone: () =>
                        unawaited(context.router.maybePop<bool>(true)),
                  )
                else
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    spacing: KezinSpacing.spacing16,
                    children: [
                      Text(
                        widget._target.subject ==
                                AppealSubject.automatedDecision
                            ? l10n.appealAutomatedIntro
                            : l10n.appealIntro,
                        style: context.kezinText.bodyLarge?.copyWith(
                          color: context.kezinColors.onSurface,
                        ),
                      ),
                      KezinTextArea(
                        label: l10n.appealTextLabel,
                        controller: _text,
                        helperText: l10n.appealTextHelper,
                        errorText: state.descriptionValid
                            ? null
                            : l10n.reportFormCommentTooShort,
                        maxLength: ClientSafetyConstants.maxDescription,
                        availability: submitting
                            ? KezinFieldAvailability.disabled
                            : KezinFieldAvailability.enabled,
                        onChanged: (value) => context
                            .read<AppealFormBloc>()
                            .add(AppealFormEvent.descriptionChanged(value)),
                      ),
                      ReportEvidenceList(
                        files: state.files,
                        enabled: !submitting,
                        onRemove: (index) => context.read<AppealFormBloc>().add(
                          AppealFormEvent.screenshotRemoved(index),
                        ),
                      ),
                      if (state.files.length < AppealFormBloc.maxScreenshots)
                        KezinButton(
                          label: l10n.reportFormScreenshots,
                          type: KezinButtonType.outlined,
                          onPressed: submitting
                              ? null
                              : () => context.read<AppealFormBloc>().add(
                                  const AppealFormEvent.screenshotsRequested(),
                                ),
                        ),
                      KezinButton(
                        label: l10n.appealSubmit,
                        loading: submitting,
                        onPressed: state.descriptionValid
                            ? () => context.read<AppealFormBloc>().add(
                                const AppealFormEvent.submitted(),
                              )
                            : null,
                      ),
                      KezinButton(
                        label: l10n.reportFormCancel,
                        type: KezinButtonType.outlined,
                        onPressed: submitting
                            ? null
                            : () => unawaited(context.router.maybePop()),
                      ),
                    ],
                  ),
              ],
            ),
          ),
        );
      },
    );
  }
}
