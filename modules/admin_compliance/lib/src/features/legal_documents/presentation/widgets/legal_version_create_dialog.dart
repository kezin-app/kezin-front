import 'package:admin_compliance/src/common/presentation/blocs/submit/submit_bloc.dart';
import 'package:admin_compliance/src/common/presentation/extensions/admin_compliance_context_x.dart';
import 'package:admin_compliance/src/features/legal_documents/domain/entities/legal_document.dart';
import 'package:admin_compliance/src/features/legal_documents/presentation/blocs/legal_version_actions/legal_version_create_bloc.dart';
import 'package:admin_compliance/src/features/legal_documents/presentation/extensions/legal_labels_x.dart';
import 'package:core/core.dart';
import 'package:design_system/design_system.dart';
import 'package:design_system/ui_desktop.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared/ui_desktop.dart';

/// The dialog that creates a draft version (BRQ-14 4.6, 4.7): the document
/// type, the version (`major.minor`, greater than every existing one) and
/// whether users are asked for new consent. It stays open on a failure and
/// writes the server's message in it; it completes with the new draft.
/// Needs the [LegalVersionCreateBloc] of the screen.
abstract final class LegalVersionCreateDialog {
  static Future<LegalDocument?> show(BuildContext context) {
    final bloc = context.read<LegalVersionCreateBloc>()
      ..add(const SubmitResetEvent());
    return KezinDialog.show<LegalDocument>(
      context,
      builder: (_) => BlocProvider.value(
        value: bloc,
        child: const LegalVersionCreateDialogContent(),
      ),
    );
  }
}

class LegalVersionCreateDialogContent extends StatefulWidget {
  const LegalVersionCreateDialogContent({super.key});

  @override
  State<LegalVersionCreateDialogContent> createState() =>
      _LegalVersionCreateDialogContentState();
}

class _LegalVersionCreateDialogContentState
    extends State<LegalVersionCreateDialogContent> {
  final _version = TextEditingController();
  LegalDocumentType? _type;
  bool _reconsent = false;
  bool _invalid = false;

  @override
  void dispose() {
    _version.dispose();
    super.dispose();
  }

  void _submit() {
    final type = _type;
    final version = _version.text.trim();
    final invalid =
        type == null ||
        version.length > LegalDocumentRules.versionMaxLength ||
        !LegalDocumentRules.versionPattern.hasMatch(version);
    setState(() => _invalid = invalid);
    if (invalid) return;
    context.read<LegalVersionCreateBloc>().add(
      SubmitRequestedEvent(
        LegalVersionDraft(
          type: type,
          version: version,
          requiresReconsent: _reconsent,
        ),
      ),
    );
  }

  void _onResult(
    BuildContext context,
    SubmitState<LegalDocument> state,
  ) {
    final created = state.result;
    if (created != null) {
      Navigator.of(context, rootNavigator: true).pop(created);
    }
  }

  bool get _isDirty =>
      _type != null || _reconsent || _version.text.trim().isNotEmpty;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return BlocConsumer<LegalVersionCreateBloc, SubmitState<LegalDocument>>(
      listenWhen: (previous, current) => previous.status != current.status,
      listener: _onResult,
      builder: (context, state) {
        final busy = state.status.isLoading;
        final failure = state.failure;
        return AdminUnsavedGuard(
          isDirty: () => _isDirty,
          child: KezinDialog<LegalDocument>(
            onClose: () => AdminUnsavedGuard.leave(context),
            title: l10n.legalCreateTitle,
            description: l10n.legalCreateDescription,
            primaryAction: KezinOverlayAction<LegalDocument>(
              label: l10n.legalCreateAction,
              closes: false,
              enabled: !busy,
              loading: busy,
              onPressed: _submit,
            ),
            secondaryAction: KezinOverlayAction<LegalDocument>(
              label: l10n.legalCancel,
              enabled: !busy,
              closes: false,
              onPressed: () => AdminUnsavedGuard.leave(context),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              spacing: KezinSpacing.spacing16,
              children: [
                KezinSelectField<LegalDocumentType>(
                  label: l10n.legalFilterType,
                  value: _type,
                  required: true,
                  errorText: _invalid && _type == null
                      ? l10n.legalCreateTypeError
                      : null,
                  options: [
                    for (final type in LegalDocumentType.values)
                      KezinSelectOption(value: type, label: type.label(l10n)),
                  ],
                  onChanged: busy
                      ? null
                      : (type) => setState(() => _type = type),
                ),
                KezinTextField(
                  label: l10n.legalCreateVersionLabel,
                  controller: _version,
                  helperText: l10n.legalCreateVersionHelper,
                  maxLength: LegalDocumentRules.versionMaxLength,
                  errorText:
                      _invalid &&
                          !LegalDocumentRules.versionPattern.hasMatch(
                            _version.text.trim(),
                          )
                      ? l10n.legalCreateVersionError
                      : null,
                  availability: busy
                      ? KezinFieldAvailability.disabled
                      : KezinFieldAvailability.enabled,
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
