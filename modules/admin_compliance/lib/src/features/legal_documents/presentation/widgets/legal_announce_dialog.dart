import 'dart:async';

import 'package:admin_compliance/src/common/presentation/blocs/submit/submit_bloc.dart';
import 'package:admin_compliance/src/common/presentation/extensions/admin_compliance_context_x.dart';
import 'package:admin_compliance/src/features/legal_documents/domain/entities/legal_document.dart';
import 'package:admin_compliance/src/features/legal_documents/presentation/blocs/legal_version_actions/legal_announce_bloc.dart';
import 'package:admin_compliance/src/features/legal_documents/presentation/extensions/legal_labels_x.dart';
import 'package:core/core.dart';
import 'package:design_system/design_system.dart';
import 'package:design_system/ui_desktop.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared/ui_desktop.dart';

/// The dialog that announces a draft (BRQ-14 A3, 4.6; BRQ-01 A22): the
/// effective day, at least 10 calendar days ahead, and whether users are
/// asked for new consent. It is a Dialog because announcing cannot be undone
/// (a notice goes to users). It stays open on a failure and writes the
/// server's message in it; it completes with true when the version is
/// announced. Needs the [LegalAnnounceBloc] of the screen.
abstract final class LegalAnnounceDialog {
  static Future<bool> show(
    BuildContext context, {
    required LegalDocumentVersion version,
  }) async {
    final bloc = context.read<LegalAnnounceBloc>()
      ..add(const SubmitResetEvent());
    final done = await KezinDialog.show<bool>(
      context,
      builder: (_) => BlocProvider.value(
        value: bloc,
        child: LegalAnnounceDialogContent(version: version),
      ),
    );
    return done ?? false;
  }
}

class LegalAnnounceDialogContent extends StatefulWidget {
  const LegalAnnounceDialogContent({required this.version, super.key});

  final LegalDocumentVersion version;

  /// The notice before a new version takes effect (BRQ-14 A3), in days. The
  /// day picker starts one day later, so the effective moment (the start of
  /// the chosen day) is always at least this far ahead.
  static const noticeDays = 10;

  @override
  State<LegalAnnounceDialogContent> createState() =>
      _LegalAnnounceDialogContentState();
}

class _LegalAnnounceDialogContentState
    extends State<LegalAnnounceDialogContent> {
  late bool _reconsent = widget.version.requiresReconsent;
  DateTime? _day;
  bool _invalid = false;

  DateTime get _firstDay {
    final now = DateTime.now();
    return DateTime(
      now.year,
      now.month,
      now.day + LegalAnnounceDialogContent.noticeDays + 1,
    );
  }

  /// Leaves the date field first, so a date that was typed and not yet read
  /// (the field reads it when it loses focus) counts.
  Future<void> _submit() async {
    FocusManager.instance.primaryFocus?.unfocus();
    await Future<void>.delayed(Duration.zero);
    if (!mounted) return;
    final day = _day;
    final invalid = day == null || day.isBefore(_firstDay);
    setState(() => _invalid = invalid);
    if (invalid) return;
    context.read<LegalAnnounceBloc>().add(
      SubmitRequestedEvent(
        LegalAnnouncement(
          versionId: widget.version.versionId,
          effectiveAt: DateTime(day.year, day.month, day.day),
          requiresReconsent: _reconsent,
        ),
      ),
    );
  }

  void _onResult(BuildContext context, SubmitState<LegalDocument> state) {
    if (state.result != null) {
      Navigator.of(context, rootNavigator: true).pop(true);
    } else if (state.failure?.isLegalStale ?? false) {
      // The page reloads behind the dialog and shows what the server has.
      Navigator.of(context, rootNavigator: true).pop(true);
    }
  }

  bool get _isDirty =>
      _day != null || _reconsent != widget.version.requiresReconsent;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final first = _firstDay;
    return BlocConsumer<LegalAnnounceBloc, SubmitState<LegalDocument>>(
      listenWhen: (previous, current) => previous.status != current.status,
      listener: _onResult,
      builder: (context, state) {
        final busy = state.status.isLoading;
        final failure = state.failure;
        return AdminUnsavedGuard(
          isDirty: () => _isDirty,
          child: KezinDialog<bool>(
            onClose: () => AdminUnsavedGuard.leave(context),
            title: l10n.legalAnnounceTitle(
              widget.version.type.label(l10n),
              widget.version.version,
            ),
            description: l10n.legalAnnounceDescription,
            tone: KezinOverlayTone.warning,
            primaryAction: KezinOverlayAction<bool>(
              label: l10n.legalAnnounceAction,
              closes: false,
              enabled: !busy,
              loading: busy,
              onPressed: () => unawaited(_submit()),
            ),
            secondaryAction: KezinOverlayAction<bool>(
              label: l10n.legalCancel,
              enabled: !busy,
              closes: false,
              onPressed: () => AdminUnsavedGuard.leave(context),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              spacing: KezinSpacing.spacing16,
              children: [
                KezinDateField(
                  label: l10n.legalAnnounceDateLabel,
                  confirmLabel: l10n.complianceFilterSelect,
                  value: _day,
                  firstDate: first,
                  lastDate: DateTime(first.year + 5),
                  helperText: l10n.legalAnnounceDateHelper,
                  errorText: _invalid ? l10n.legalAnnounceDateError : null,
                  required: true,
                  availability: busy
                      ? KezinFieldAvailability.disabled
                      : KezinFieldAvailability.enabled,
                  onChanged: (day) => setState(() => _day = day),
                ),
                KezinCheckbox(
                  selection: _reconsent
                      ? KezinCheckboxSelection.checked
                      : KezinCheckboxSelection.unchecked,
                  label: l10n.legalReconsentLabel,
                  description: l10n.legalReconsentDescription,
                  onChanged: (value) => setState(() => _reconsent = value),
                ),
                if (failure != null)
                  KezinBanner(
                    tone: KezinBannerTone.error,
                    title: l10n.legalErrorTitle,
                    message: failure.legalMessage(l10n),
                  ),
              ],
            ),
          ),
        );
      },
    );
  }
}
