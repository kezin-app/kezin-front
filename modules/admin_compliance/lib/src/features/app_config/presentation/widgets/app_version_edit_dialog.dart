import 'package:admin_compliance/src/common/presentation/blocs/submit/submit_bloc.dart';
import 'package:admin_compliance/src/common/presentation/extensions/admin_compliance_context_x.dart';
import 'package:admin_compliance/src/common/presentation/extensions/app_config_failure_x.dart';
import 'package:admin_compliance/src/features/app_config/domain/entities/app_config.dart';
import 'package:admin_compliance/src/features/app_config/presentation/blocs/app_config_actions/app_version_save_bloc.dart';
import 'package:admin_compliance/src/features/app_config/presentation/extensions/app_config_labels_x.dart';
import 'package:core/core.dart';
import 'package:design_system/design_system.dart';
import 'package:design_system/ui_desktop.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared/ui_desktop.dart';

/// The dialog that sets the latest and minimum version of a platform (BRQ-01
/// S9, R15). It says that raising the minimum makes the update mandatory for
/// older installs. It stays open on a failure and writes the server's message
/// in it; it completes with true when the versions are saved. Needs the
/// [AppVersionSaveBloc] of the screen.
abstract final class AppVersionEditDialog {
  static Future<bool> show(
    BuildContext context, {
    required AppConfig config,
  }) async {
    final bloc = context.read<AppVersionSaveBloc>()
      ..add(const SubmitResetEvent());
    final done = await KezinDialog.show<bool>(
      context,
      builder: (_) => BlocProvider.value(
        value: bloc,
        child: AppVersionEditDialogContent(config: config),
      ),
    );
    return done ?? false;
  }
}

class AppVersionEditDialogContent extends StatefulWidget {
  const AppVersionEditDialogContent({required this.config, super.key});

  final AppConfig config;

  @override
  State<AppVersionEditDialogContent> createState() =>
      _AppVersionEditDialogContentState();
}

class _AppVersionEditDialogContentState
    extends State<AppVersionEditDialogContent> {
  late final _latest = TextEditingController(
    text: widget.config.latestVersion,
  );
  late final _minimum = TextEditingController(
    text: widget.config.minimumVersion,
  );
  late final _store = TextEditingController(text: widget.config.storeUrl);
  bool _invalid = false;

  @override
  void dispose() {
    _latest.dispose();
    _minimum.dispose();
    _store.dispose();
    super.dispose();
  }

  bool _badVersion(TextEditingController controller) =>
      !AppConfigRules.semverPattern.hasMatch(controller.text.trim());

  bool get _badStore {
    final text = _store.text.trim();
    return text.isNotEmpty &&
        (text.length > AppConfigRules.urlMaxLength ||
            !AppConfigRules.isHttpUrl(text));
  }

  void _submit() {
    final invalid = _badVersion(_latest) || _badVersion(_minimum) || _badStore;
    setState(() => _invalid = invalid);
    if (invalid) return;
    context.read<AppVersionSaveBloc>().add(
      SubmitRequestedEvent(
        AppVersionEdit(
          platform: widget.config.platform,
          latestVersion: _latest.text,
          minimumVersion: _minimum.text,
          storeUrl: _store.text,
        ),
      ),
    );
  }

  bool get _isDirty =>
      _latest.text.trim() != widget.config.latestVersion ||
      _minimum.text.trim() != widget.config.minimumVersion ||
      _store.text.trim() != widget.config.storeUrl;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final platform = widget.config.platform.label(l10n);
    return BlocConsumer<AppVersionSaveBloc, SubmitState<AppConfig>>(
      listenWhen: (previous, current) => previous.status != current.status,
      listener: (context, state) {
        if (state.result != null) {
          Navigator.of(context, rootNavigator: true).pop(true);
        }
      },
      builder: (context, state) {
        final busy = state.status.isLoading;
        final failure = state.failure;
        final availability = busy
            ? KezinFieldAvailability.disabled
            : KezinFieldAvailability.enabled;
        return AdminUnsavedGuard(
          isDirty: () => _isDirty,
          child: KezinDialog<bool>(
            onClose: () => AdminUnsavedGuard.leave(context),
            title: l10n.appVersionDialogTitle(platform),
            description: l10n.appVersionDialogDescription,
            tone: KezinOverlayTone.warning,
            primaryAction: KezinOverlayAction<bool>(
              label: l10n.appVersionSave,
              closes: false,
              enabled: !busy,
              loading: busy,
              onPressed: _submit,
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
                KezinTextField(
                  label: l10n.appVersionLatest,
                  controller: _latest,
                  helperText: l10n.appVersionFormatHelper,
                  errorText: _invalid && _badVersion(_latest)
                      ? l10n.appVersionFormatError
                      : null,
                  availability: availability,
                ),
                KezinTextField(
                  label: l10n.appVersionMinimum,
                  controller: _minimum,
                  helperText: l10n.appVersionMinimumHelper,
                  errorText: _invalid && _badVersion(_minimum)
                      ? l10n.appVersionFormatError
                      : null,
                  availability: availability,
                ),
                KezinTextField(
                  label: l10n.appVersionStoreUrl,
                  controller: _store,
                  errorText: _invalid && _badStore
                      ? l10n.appConfigUrlError
                      : null,
                  availability: availability,
                ),
                if (failure != null)
                  KezinBanner(
                    tone: KezinBannerTone.error,
                    title: l10n.legalErrorTitle,
                    message: failure.appConfigMessage(l10n),
                  ),
              ],
            ),
          ),
        );
      },
    );
  }
}
