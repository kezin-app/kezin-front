import 'dart:async';

import 'package:brand/brand.dart';
import 'package:client_safety/src/common/config/constants/client_safety_constants.dart';
import 'package:client_safety/src/common/presentation/extensions/client_safety_context_x.dart';
import 'package:client_safety/src/features/reports/domain/entities/report_target.dart';
import 'package:client_safety/src/features/reports/presentation/blocs/guest_complaint/guest_complaint_bloc.dart';
import 'package:core/core.dart';
import 'package:design_system/design_system.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:url_launcher/url_launcher.dart';

/// The fields of the guest complaint: the complaint e-mail of the app, the
/// e-mail for the reply, the category, the description and "happened
/// offline". The widget keeps the text controllers; the bloc keeps values.
class GuestComplaintForm extends StatefulWidget {
  const GuestComplaintForm({
    required this.target,
    required this.state,
    super.key,
  });

  final ReportTarget target;
  final GuestComplaintState state;

  @override
  State<GuestComplaintForm> createState() => _GuestComplaintFormState();
}

class _GuestComplaintFormState extends State<GuestComplaintForm> {
  static final _mailto = Uri(
    scheme: 'mailto',
    path: BrandConfig.complaintEmail,
  );

  final TextEditingController _email = TextEditingController();
  final TextEditingController _comment = TextEditingController();
  bool _emailTouched = false;
  bool _commentTouched = false;

  @override
  void dispose() {
    _email.dispose();
    _comment.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final text = context.kezinText;
    final scheme = context.kezinColors;
    final bloc = context.read<GuestComplaintBloc>();
    final state = widget.state;
    final submitting = state.submitStatus.isLoading;
    final availability = submitting
        ? KezinFieldAvailability.disabled
        : KezinFieldAvailability.enabled;
    final today = DateTime.now();
    return ListView(
      padding: const EdgeInsets.all(KezinSpacing.spacing16),
      children: [
        Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          spacing: KezinSpacing.spacing16,
          children: [
            Text(
              l10n.guestComplaintIntro,
              style: text.bodyLarge?.copyWith(color: scheme.onSurface),
            ),
            KezinButton(
              label: l10n.guestComplaintWrite(
                BrandConfig.complaintEmail,
              ),
              type: KezinButtonType.text,
              expand: false,
              onPressed: () => unawaited(launchUrl(_mailto)),
            ),
            KezinTextField(
              label: l10n.guestComplaintEmailLabel,
              controller: _email,
              required: true,
              keyboardType: TextInputType.emailAddress,
              autofillHints: const [AutofillHints.email],
              availability: availability,
              errorText: _emailTouched && !state.emailValid
                  ? l10n.guestComplaintEmailInvalid
                  : null,
              onChanged: (value) {
                setState(() => _emailTouched = true);
                bloc.add(GuestComplaintEvent.emailChanged(value));
              },
            ),
            Text(
              l10n.reportFormReasonsTitle,
              style: text.titleMedium?.copyWith(color: scheme.onSurface),
            ),
            KezinRadioGroup<String>(
              groupValue: state.categoryCode,
              onChanged: (code) =>
                  bloc.add(GuestComplaintEvent.categoryChosen(code)),
              semanticLabel: l10n.reportFormReasonsTitle,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  for (final category in state.categories)
                    KezinRadio<String>(
                      value: category.code,
                      label: category.label,
                      availability: availability,
                    ),
                ],
              ),
            ),
            KezinTextArea(
              label: l10n.reportFormCommentLabel,
              controller: _comment,
              helperText: l10n.reportFormCommentHelper,
              errorText: _commentTouched && !state.descriptionValid
                  ? l10n.reportFormCommentTooShort
                  : null,
              maxLength: ClientSafetyConstants.maxDescription,
              required: true,
              availability: availability,
              onChanged: (value) {
                setState(() => _commentTouched = true);
                bloc.add(GuestComplaintEvent.descriptionChanged(value));
              },
            ),
            KezinCheckbox(
              selection: state.offline
                  ? KezinCheckboxSelection.checked
                  : KezinCheckboxSelection.unchecked,
              label: l10n.reportFormOffline,
              availability: availability,
              onChanged: (value) =>
                  bloc.add(GuestComplaintEvent.offlineChanged(value: value)),
            ),
            if (state.offline)
              KezinDateField(
                label: l10n.reportFormOfflineDate,
                pickerTitle: l10n.reportFormOfflineDate,
                confirmLabel: l10n.reportFormOfflineDateConfirm,
                firstDate: today.subtract(const Duration(days: 365)),
                lastDate: today,
                value: state.offlineDate,
                required: true,
                useRootNavigator: true,
                availability: availability,
                onChanged: (date) =>
                    bloc.add(GuestComplaintEvent.offlineDateChanged(date)),
              ),
            KezinButton(
              label: l10n.guestComplaintSubmit,
              loading: submitting,
              onPressed: state.canSubmit
                  ? () => bloc.add(const GuestComplaintEvent.submitted())
                  : null,
            ),
          ],
        ),
      ],
    );
  }
}
