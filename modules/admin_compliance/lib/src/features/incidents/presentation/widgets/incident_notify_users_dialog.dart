import 'dart:async';

import 'package:admin_compliance/src/common/domain/entities/log_filter_rules.dart';
import 'package:admin_compliance/src/common/presentation/extensions/admin_compliance_context_x.dart';
import 'package:admin_compliance/src/features/incidents/domain/entities/incident.dart';
import 'package:admin_compliance/src/features/incidents/presentation/blocs/incident_mutation_state.dart';
import 'package:admin_compliance/src/features/incidents/presentation/blocs/notify_users/notify_users_bloc.dart';
import 'package:admin_compliance/src/features/incidents/presentation/extensions/incident_labels_x.dart';
import 'package:core/core.dart';
import 'package:design_system/design_system.dart';
import 'package:design_system/ui_desktop.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared/ui_desktop.dart';

/// The dialog in which an admin tells affected users about an incident
/// (BRQ-13 S5 step 3, R10, AC11; Q-NOTIFICATIONS-2): the audience (listed
/// users or all active users), the texts in Russian, Kazakh and English and
/// an optional SMS. The notice cannot be recalled, so "Review and send" first
/// asks for a confirmation that names the audience and the channels. It
/// completes with the updated incident, or with null.
abstract final class IncidentNotifyUsersDialog {
  static Future<Incident?> show(
    BuildContext context, {
    required String incidentId,
  }) async {
    final bloc = sl<NotifyUsersBloc>();
    try {
      return await KezinDialog.show<Incident>(
        context,
        builder: (_) => BlocProvider.value(
          value: bloc,
          child: IncidentNotifyUsersDialogContent(incidentId: incidentId),
        ),
      );
    } finally {
      unawaited(bloc.close());
    }
  }
}

enum _Field { userIds, textRu, textKk, textEn }

class IncidentNotifyUsersDialogContent extends StatefulWidget {
  const IncidentNotifyUsersDialogContent({required this.incidentId, super.key});

  final String incidentId;

  @override
  State<IncidentNotifyUsersDialogContent> createState() =>
      _IncidentNotifyUsersDialogContentState();
}

class _IncidentNotifyUsersDialogContentState
    extends State<IncidentNotifyUsersDialogContent> {
  final _userIds = TextEditingController();
  final _textRu = TextEditingController();
  final _textKk = TextEditingController();
  final _textEn = TextEditingController();
  IncidentNoticeAudience _audience = IncidentNoticeAudience.allActiveUsers;
  bool _sms = false;
  Set<_Field> _errors = {};
  String? _failureMessage;

  bool get _listed => _audience == IncidentNoticeAudience.listedUsers;

  @override
  void dispose() {
    _userIds.dispose();
    _textRu.dispose();
    _textKk.dispose();
    _textEn.dispose();
    super.dispose();
  }

  List<String> get _ids => {
    for (final part in _userIds.text.split(RegExp(r'[,;\s]+')))
      if (part.trim().isNotEmpty) part.trim(),
  }.toList();

  NotifyUsersRequest get _request => NotifyUsersRequest(
    audience: _audience,
    userIds: _listed ? _ids : const [],
    sms: _sms,
    textRu: _textRu.text,
    textKk: _textKk.text,
    textEn: _textEn.text,
  );

  bool _textInvalid(TextEditingController controller) {
    final length = controller.text.trim().length;
    return length < 1 || length > IncidentStepRules.noticeTextMax;
  }

  Future<void> _review() async {
    final ids = _ids;
    final errors = <_Field>{
      if (_listed &&
          (ids.isEmpty ||
              ids.length > IncidentStepRules.userIdsMax ||
              ids.any((id) => !LogFilterRules.isUuidOrEmpty(id))))
        _Field.userIds,
      if (_textInvalid(_textRu)) _Field.textRu,
      if (_textInvalid(_textKk)) _Field.textKk,
      if (_textInvalid(_textEn)) _Field.textEn,
    };
    setState(() {
      _errors = errors;
      _failureMessage = null;
    });
    if (errors.isNotEmpty) return;
    final request = _request;
    final bloc = context.read<NotifyUsersBloc>();
    final confirmed = await _IncidentNotifyConfirmDialog.show(
      context,
      request: request,
    );
    if (confirmed) {
      bloc.add(
        NotifyUsersSubmittedEvent(
          incidentId: widget.incidentId,
          request: request,
        ),
      );
    }
  }

  void _onResult(BuildContext context, IncidentMutationState state) {
    final failure = state.failure;
    final saved = state.saved;
    if (failure == null) {
      if (saved != null) Navigator.of(context, rootNavigator: true).pop(saved);
      return;
    }
    setState(() => _failureMessage = failure.incidentMessage(context.l10n));
  }

  bool get _isDirty =>
      _sms ||
      _audience != IncidentNoticeAudience.allActiveUsers ||
      _userIds.text.trim().isNotEmpty ||
      _textRu.text.trim().isNotEmpty ||
      _textKk.text.trim().isNotEmpty ||
      _textEn.text.trim().isNotEmpty;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return BlocConsumer<NotifyUsersBloc, IncidentMutationState>(
      listenWhen: (previous, current) => previous.status != current.status,
      listener: _onResult,
      builder: (context, state) {
        final busy = state.status.isLoading;
        final availability = busy
            ? KezinFieldAvailability.disabled
            : KezinFieldAvailability.enabled;
        return AdminUnsavedGuard(
          isDirty: () => _isDirty,
          child: KezinDialog<Incident>(
            onClose: () => AdminUnsavedGuard.leave(context),
            title: l10n.incidentNotifyTitle,
            description: l10n.incidentNotifyDescription,
            length: KezinDialogLength.long,
            primaryAction: KezinOverlayAction<Incident>(
              label: l10n.incidentNotifyReview,
              closes: false,
              enabled: !busy,
              loading: busy,
              onPressed: () => unawaited(_review()),
            ),
            secondaryAction: KezinOverlayAction<Incident>(
              label: l10n.incidentStepCancel,
              enabled: !busy,
              closes: false,
              onPressed: () => AdminUnsavedGuard.leave(context),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              spacing: KezinSpacing.spacing16,
              children: [
                KezinRadioGroup<IncidentNoticeAudience>(
                  groupValue: _audience,
                  semanticLabel: l10n.incidentNotifyAudienceLabel,
                  onChanged: (value) {
                    if (!busy) setState(() => _audience = value);
                  },
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    spacing: KezinSpacing.spacing8,
                    children: [
                      KezinRadio<IncidentNoticeAudience>(
                        value: IncidentNoticeAudience.allActiveUsers,
                        label: l10n.incidentNotifyAudienceAll,
                        availability: availability,
                      ),
                      KezinRadio<IncidentNoticeAudience>(
                        value: IncidentNoticeAudience.listedUsers,
                        label: l10n.incidentNotifyAudienceListed,
                        availability: availability,
                      ),
                    ],
                  ),
                ),
                if (_listed)
                  KezinTextArea(
                    label: l10n.incidentNotifyUserIds,
                    controller: _userIds,
                    required: true,
                    helperText: l10n.incidentNotifyUserIdsHelper,
                    errorText: _errors.contains(_Field.userIds)
                        ? l10n.incidentNotifyUserIdsError
                        : null,
                    availability: availability,
                  ),
                KezinCheckbox(
                  label: l10n.incidentNotifySms,
                  description: l10n.incidentNotifySmsHelper,
                  selection: _sms
                      ? KezinCheckboxSelection.checked
                      : KezinCheckboxSelection.unchecked,
                  onChanged: (value) {
                    if (!busy) setState(() => _sms = value);
                  },
                ),
                KezinTextArea(
                  label: l10n.incidentNotifyTextRu,
                  controller: _textRu,
                  required: true,
                  errorText: _errors.contains(_Field.textRu)
                      ? l10n.incidentNotifyTextError
                      : null,
                  maxLength: IncidentStepRules.noticeTextMax,
                  availability: availability,
                ),
                KezinTextArea(
                  label: l10n.incidentNotifyTextKk,
                  controller: _textKk,
                  required: true,
                  errorText: _errors.contains(_Field.textKk)
                      ? l10n.incidentNotifyTextError
                      : null,
                  maxLength: IncidentStepRules.noticeTextMax,
                  availability: availability,
                ),
                KezinTextArea(
                  label: l10n.incidentNotifyTextEn,
                  controller: _textEn,
                  required: true,
                  errorText: _errors.contains(_Field.textEn)
                      ? l10n.incidentNotifyTextError
                      : null,
                  maxLength: IncidentStepRules.noticeTextMax,
                  availability: availability,
                ),
                if (_failureMessage != null)
                  KezinBanner(
                    tone: KezinBannerTone.error,
                    title: l10n.incidentStepErrorTitle,
                    message: _failureMessage,
                  ),
              ],
            ),
          ),
        );
      },
    );
  }
}

/// The confirmation before the notice is sent: it names who gets it and how,
/// and says it cannot be recalled.
abstract final class _IncidentNotifyConfirmDialog {
  static Future<bool> show(
    BuildContext context, {
    required NotifyUsersRequest request,
  }) async {
    final l10n = context.l10n;
    final audience = request.audience == IncidentNoticeAudience.listedUsers
        ? l10n.incidentNotifyConfirmAudienceListed(request.userIds.length)
        : l10n.incidentNotifyConfirmAudienceAll;
    final channels = request.sms
        ? l10n.incidentNotifyChannelsWithSms
        : l10n.incidentNotifyChannelsInAppPush;
    final confirmed = await KezinDialog.show<bool>(
      context,
      builder: (_) => KezinDialog<bool>(
        title: l10n.incidentNotifyConfirmTitle,
        description: l10n.incidentNotifyConfirmMessage(audience, channels),
        primaryAction: KezinOverlayAction<bool>(
          label: l10n.incidentNotifySend,
          value: true,
          destructive: true,
        ),
        secondaryAction: KezinOverlayAction<bool>(
          label: l10n.incidentNotifyBack,
          value: false,
        ),
        child: const SizedBox.shrink(),
      ),
    );
    return confirmed ?? false;
  }
}
