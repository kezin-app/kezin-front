import 'dart:async';

import 'package:admin_compliance/src/common/config/router/admin_compliance_router.dart';
import 'package:admin_compliance/src/common/presentation/blocs/submit/submit_bloc.dart';
import 'package:admin_compliance/src/common/presentation/extensions/admin_compliance_context_x.dart';
import 'package:admin_compliance/src/common/presentation/extensions/back_to_list_x.dart';
import 'package:admin_compliance/src/common/presentation/extensions/compliance_formatter.dart';
import 'package:admin_compliance/src/features/legal_documents/domain/entities/legal_document.dart';
import 'package:admin_compliance/src/features/legal_documents/presentation/blocs/legal_version/legal_version_bloc.dart';
import 'package:admin_compliance/src/features/legal_documents/presentation/blocs/legal_version_actions/legal_text_save_bloc.dart';
import 'package:admin_compliance/src/features/legal_documents/presentation/extensions/legal_labels_x.dart';
import 'package:admin_compliance/src/features/legal_documents/presentation/widgets/legal_announce_dialog.dart';
import 'package:admin_compliance/src/features/legal_documents/presentation/widgets/legal_publish_dialog.dart';
import 'package:admin_compliance/src/features/legal_documents/presentation/widgets/legal_text_draft.dart';
import 'package:admin_compliance/src/features/legal_documents/presentation/widgets/legal_text_editor.dart';
import 'package:auto_route/auto_route.dart';
import 'package:design_system/design_system.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared/admin_navigation.dart';
import 'package:shared/shared.dart';
import 'package:shared/ui_desktop.dart';

/// One version of a legal document (BRQ-14 S2, A3, 4.6): its state and
/// dates, the note that KK and RU are authoritative and EN a courtesy
/// translation, the text per language, and for a draft the actions that
/// save a text, announce the version or, for the first version of a type,
/// publish it at once. Roles that cannot change documents read the texts.
class LegalDocumentView extends StatefulWidget {
  const LegalDocumentView({super.key});

  @override
  State<LegalDocumentView> createState() => _LegalDocumentViewState();
}

class _LegalDocumentViewState extends State<LegalDocumentView> {
  LegalLanguage _language = LegalLanguage.kk;
  final Map<(String, LegalLanguage), LegalTextDraft> _drafts = {};

  @override
  void dispose() {
    for (final draft in _drafts.values) {
      draft.dispose();
    }
    super.dispose();
  }

  LegalTextDraft _draftOf(String versionId, LegalDocumentText? text) {
    final key = (versionId, _language);
    final draft = _drafts[key];
    if (draft != null && draft.basedOn == text?.updatedAt) return draft;
    if (draft != null) {
      WidgetsBinding.instance.addPostFrameCallback((_) => draft.dispose());
    }
    return _drafts[key] = LegalTextDraft(text);
  }

  /// Whether a draft holds text that was not saved. Only the roles that
  /// change documents have drafts.
  bool get _isDirty => _drafts.values.any((draft) => draft.isDirty);

  /// Announcing and publishing take the saved texts, so typed ones would be
  /// lost: asked first.
  Future<bool> _mayDropDrafts() async {
    final unsaved = context.read<AdminUnsavedChanges?>();
    return !_isDirty ||
        unsaved == null ||
        await unsaved.confirm(AdminLeaveKind.discard);
  }

  Future<void> _announce(LegalDocumentVersion version) async {
    if (!await _mayDropDrafts() || !mounted) return;
    final bloc = context.read<LegalVersionBloc>();
    final done = await LegalAnnounceDialog.show(context, version: version);
    if (done) bloc.add(const LegalVersionRefreshedEvent());
  }

  Future<void> _publish(LegalDocumentVersion version) async {
    if (!await _mayDropDrafts() || !mounted) return;
    final bloc = context.read<LegalVersionBloc>();
    final done = await LegalPublishDialog.show(context, version: version);
    if (done) bloc.add(const LegalVersionRefreshedEvent());
  }

  void _onSaved(BuildContext context, SubmitState<LegalDocument> state) {
    final saved = state.result;
    if (saved != null) {
      for (final MapEntry(key: (versionId, language), value: draft)
          in _drafts.entries) {
        if (versionId == saved.version.versionId) {
          draft.settle(saved.textOf(language));
        }
      }
      KezinSnackbar.show(context, message: context.l10n.legalTextSaved);
      context.read<LegalVersionBloc>().add(const LegalVersionRefreshedEvent());
    } else if (state.failure?.isLegalStale ?? false) {
      context.read<LegalVersionBloc>().add(const LegalVersionRefreshedEvent());
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final state = context.watch<LegalVersionBloc>().state;
    final document = state.document;
    final failure = document == null ? state.failure : null;
    if (failure != null && failure.isForbidden) {
      return const Center(child: AdminNotAvailableState());
    }
    if (failure != null && failure.isLegalVersionMissing) {
      return Center(
        child: KezinStateView(
          illustration: StatusIllustration.empty,
          title: l10n.legalNotFoundTitle,
          description: l10n.legalNotFoundDescription,
          actionLabel: l10n.legalNotFoundBack,
          expandAction: false,
          onAction: () => context.backTo(
            AdminLegalDocumentsRoute.name,
            const AdminLegalDocumentsRoute(),
          ),
        ),
      );
    }
    if (document == null) {
      return Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        spacing: KezinSpacing.spacing24,
        children: [
          KezinAdminPageHeader(
            onBack: () => context.router.maybePop(),
            backLabel: l10n.legalTitle,
            title: l10n.legalTitle,
          ),
          if (failure != null)
            KezinBanner(
              tone: KezinBannerTone.error,
              title: l10n.complianceErrorTitle,
              message: failure.legalMessage(l10n),
              primaryActionLabel: l10n.complianceRetry,
              onPrimaryAction: () => context.read<LegalVersionBloc>().add(
                const LegalVersionRefreshedEvent(),
              ),
            )
          else
            KezinProgress(semanticLabel: l10n.complianceLoading),
        ],
      );
    }
    final version = document.version;
    final editable =
        document.canWrite && version.status == LegalDocumentStatus.draft;
    final format = ComplianceFormatter(l10n);
    final text = document.textOf(_language);
    return AdminUnsavedGuard(
      isDirty: () => _isDirty,
      child: BlocListener<LegalTextSaveBloc, SubmitState<LegalDocument>>(
        listenWhen: (previous, current) => previous.status != current.status,
        listener: _onSaved,
        child: SingleChildScrollView(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            spacing: KezinSpacing.spacing24,
            children: [
              KezinAdminPageHeader(
                onBack: () => context.router.maybePop(),
                backLabel: l10n.legalTitle,
                title: l10n.legalVersionHeading(
                  version.type.label(l10n),
                  version.version,
                ),
                labels: [
                  KezinStatusLabel(
                    label: version.status.label(l10n),
                    tone: version.status.tone,
                  ),
                ],
                actions: [
                  if (editable) ...[
                    if (document.canPublishNow)
                      KezinButton(
                        label: l10n.legalPublishAction,
                        type: KezinButtonType.outlined,
                        expand: false,
                        onPressed: () => unawaited(_publish(version)),
                      ),
                    KezinButton(
                      label: l10n.legalAnnounceAction,
                      expand: false,
                      onPressed: () => unawaited(_announce(version)),
                    ),
                  ],
                ],
              ),
              KezinCaseFacts(
                minColumnWidth: 200,
                facts: [
                  KezinCaseFact(
                    label: l10n.legalFactAnnounced,
                    value: format.dateTimeOr(
                      version.announcedAt,
                      l10n.complianceNone,
                    ),
                  ),
                  KezinCaseFact(
                    label: l10n.legalFactEffective,
                    value: format.dateTimeOr(
                      version.effectiveAt,
                      l10n.complianceNone,
                    ),
                  ),
                  KezinCaseFact(
                    label: l10n.legalFactSuperseded,
                    value: format.dateTimeOr(
                      version.supersededAt,
                      l10n.complianceNone,
                    ),
                  ),
                  KezinCaseFact(
                    label: l10n.legalColumnConsent,
                    value: version.requiresReconsent
                        ? l10n.legalConsentAsked
                        : l10n.legalConsentNotAsked,
                  ),
                ],
              ),
              KezinBanner(
                title: l10n.legalAuthoritativeTitle,
                message: l10n.legalAuthoritativeMessage,
              ),
              if (editable && !version.hasAuthoritativeTexts)
                KezinBanner(
                  tone: KezinBannerTone.warning,
                  title: l10n.legalTextsMissingTitle,
                  message: l10n.legalTextsMissingMessage,
                ),
              Align(
                alignment: AlignmentDirectional.centerStart,
                child: ConstrainedBox(
                  constraints: const BoxConstraints(
                    maxWidth: KezinSize.fieldMaxWidth,
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    spacing: KezinSpacing.spacing16,
                    children: [
                      KezinSegmentedControl(
                        semanticLabel: l10n.legalLanguageSwitch,
                        segments: [
                          for (final language in LegalLanguage.values)
                            KezinSegment(label: language.label(l10n)),
                        ],
                        selectedIndex: LegalLanguage.values.indexOf(_language),
                        onChanged: (index) => setState(
                          () => _language = LegalLanguage.values[index],
                        ),
                      ),
                      if (editable)
                        LegalTextEditor(
                          key: ValueKey(
                            '${version.versionId}-${_language.value}-'
                            '${text?.updatedAt.toIso8601String()}',
                          ),
                          versionId: version.versionId,
                          language: _language,
                          draft: _draftOf(version.versionId, text),
                        )
                      else
                        LegalTextReader(text: text),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
