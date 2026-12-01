import 'package:admin_compliance/src/common/presentation/blocs/submit/submit_bloc.dart';
import 'package:admin_compliance/src/common/presentation/extensions/admin_compliance_context_x.dart';
import 'package:admin_compliance/src/features/legal_documents/domain/entities/legal_document.dart';
import 'package:admin_compliance/src/features/legal_documents/presentation/blocs/legal_version_actions/legal_publish_bloc.dart';
import 'package:admin_compliance/src/features/legal_documents/presentation/extensions/legal_labels_x.dart';
import 'package:core/core.dart';
import 'package:design_system/design_system.dart';
import 'package:design_system/ui_desktop.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';

/// The dialog that makes the first version of a document type effective at
/// once (BRQ-14 4.6; D-25). It is a Dialog because it cannot be undone. It
/// stays open on a failure and writes the server's message in it; it
/// completes with true when the version is effective. Needs the
/// [LegalPublishBloc] of the screen.
abstract final class LegalPublishDialog {
  static Future<bool> show(
    BuildContext context, {
    required LegalDocumentVersion version,
  }) async {
    final bloc = context.read<LegalPublishBloc>()
      ..add(const SubmitResetEvent());
    final done = await KezinDialog.show<bool>(
      context,
      builder: (_) => BlocProvider.value(
        value: bloc,
        child: LegalPublishDialogContent(version: version),
      ),
    );
    return done ?? false;
  }
}

class LegalPublishDialogContent extends StatelessWidget {
  const LegalPublishDialogContent({required this.version, super.key});

  final LegalDocumentVersion version;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return BlocConsumer<LegalPublishBloc, SubmitState<LegalDocument>>(
      listenWhen: (previous, current) => previous.status != current.status,
      listener: (context, state) {
        if (state.result != null || (state.failure?.isLegalStale ?? false)) {
          Navigator.of(context, rootNavigator: true).pop(true);
        }
      },
      builder: (context, state) {
        final busy = state.status.isLoading;
        final failure = state.failure;
        return KezinDialog<bool>(
          title: l10n.legalPublishTitle(
            version.type.label(l10n),
            version.version,
          ),
          description: l10n.legalPublishDescription,
          tone: KezinOverlayTone.warning,
          primaryAction: KezinOverlayAction<bool>(
            label: l10n.legalPublishAction,
            closes: false,
            enabled: !busy,
            loading: busy,
            onPressed: () => context.read<LegalPublishBloc>().add(
              SubmitRequestedEvent(version.versionId),
            ),
          ),
          secondaryAction: KezinOverlayAction<bool>(
            label: l10n.legalCancel,
            value: false,
            enabled: !busy,
          ),
          child: failure == null
              ? null
              : KezinBanner(
                  tone: KezinBannerTone.error,
                  title: l10n.legalErrorTitle,
                  message: failure.legalMessage(l10n),
                ),
        );
      },
    );
  }
}
