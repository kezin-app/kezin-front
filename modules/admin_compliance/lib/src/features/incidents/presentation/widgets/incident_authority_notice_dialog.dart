import 'dart:async';

import 'package:admin_compliance/src/common/presentation/extensions/admin_compliance_context_x.dart';
import 'package:admin_compliance/src/features/incidents/presentation/blocs/authority_notice/authority_notice_bloc.dart';
import 'package:admin_compliance/src/features/incidents/presentation/extensions/incident_labels_x.dart';
import 'package:core/core.dart';
import 'package:design_system/design_system.dart';
import 'package:design_system/ui_desktop.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared/ui_desktop.dart';

/// The prefilled notice to the authorized body in Russian and Kazakh with a
/// copy action for each (BRQ-13 S5 step 2, R10). Staff send it outside Kezin
/// and then record the "notify the authorized body" step. The dialog only
/// reads.
abstract final class IncidentAuthorityNoticeDialog {
  static Future<void> show(
    BuildContext context, {
    required String incidentId,
  }) async {
    final bloc = sl<AuthorityNoticeBloc>()
      ..add(AuthorityNoticeOpenedEvent(incidentId));
    try {
      await KezinDialog.show<void>(
        context,
        builder: (_) => BlocProvider.value(
          value: bloc,
          child: const IncidentAuthorityNoticeDialogContent(),
        ),
      );
    } finally {
      unawaited(bloc.close());
    }
  }
}

class IncidentAuthorityNoticeDialogContent extends StatelessWidget {
  const IncidentAuthorityNoticeDialogContent({super.key});

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return BlocBuilder<AuthorityNoticeBloc, AuthorityNoticeState>(
      builder: (context, state) {
        final notice = state.notice;
        final failure = state.failure;
        return KezinDialog<void>(
          title: l10n.incidentAuthorityNoticeTitle,
          description: l10n.incidentAuthorityNoticeDescription,
          length: KezinDialogLength.long,
          primaryAction: KezinOverlayAction<void>(label: l10n.complianceClose),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            spacing: KezinSpacing.spacing16,
            children: [
              if (failure != null)
                KezinBanner(
                  tone: KezinBannerTone.error,
                  title: l10n.complianceErrorTitle,
                  message: failure.incidentMessage(l10n),
                )
              else if (notice == null)
                KezinProgress(semanticLabel: l10n.complianceLoading)
              else ...[
                Text(
                  l10n.incidentAuthorityNoticeOperator(
                    notice.operatorName,
                    notice.operatorContact,
                  ),
                  style: context.kezinText.bodyMedium,
                ),
                IncidentNoticeText(
                  language: l10n.incidentAuthorityNoticeRu,
                  text: notice.ru,
                ),
                IncidentNoticeText(
                  language: l10n.incidentAuthorityNoticeKk,
                  text: notice.kk,
                ),
              ],
            ],
          ),
        );
      },
    );
  }
}

/// One language of the notice with a copy action.
class IncidentNoticeText extends StatelessWidget {
  const IncidentNoticeText({
    required this.language,
    required this.text,
    super.key,
  });

  final String language;
  final String text;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return KezinCaseSection(
      title: language,
      trailing: KezinButton(
        label: l10n.incidentAuthorityNoticeCopy,
        type: KezinButtonType.outlined,
        size: KezinButtonSize.small,
        expand: false,
        semanticLabel: l10n.incidentAuthorityNoticeCopySemantics(language),
        onPressed: () {
          unawaited(Clipboard.setData(ClipboardData(text: text)));
          KezinSnackbar.show(
            context,
            message: l10n.incidentAuthorityNoticeCopied,
          );
        },
      ),
      child: SelectableText(text, style: context.kezinText.bodyMedium),
    );
  }
}
