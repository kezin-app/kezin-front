import 'package:admin_compliance/src/common/presentation/blocs/submit/submit_bloc.dart';
import 'package:admin_compliance/src/common/presentation/extensions/admin_compliance_context_x.dart';
import 'package:admin_compliance/src/common/presentation/extensions/app_config_failure_x.dart';
import 'package:admin_compliance/src/features/app_config/domain/entities/app_config.dart';
import 'package:admin_compliance/src/features/app_config/presentation/blocs/app_config_actions/map_config_save_bloc.dart';
import 'package:admin_compliance/src/features/app_config/presentation/blocs/map_config/map_config_bloc.dart';
import 'package:core/core.dart';
import 'package:design_system/design_system.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';

/// The fields of the map configuration. Roles that cannot change it see the
/// values in disabled fields. Saving shows as the loading state of the
/// button; a failure of the server is written under the fields. Needs the
/// [MapConfigSaveBloc] and [MapConfigBloc] of the screen.
class MapConfigForm extends StatefulWidget {
  const MapConfigForm({required this.view, super.key});

  final MapConfigView view;

  @override
  State<MapConfigForm> createState() => _MapConfigFormState();
}

class _MapConfigFormState extends State<MapConfigForm> {
  late final _template = TextEditingController(
    text: widget.view.config.tileUrlTemplate,
  );
  late final _attribution = TextEditingController(
    text: widget.view.config.attributionText,
  );
  late final _attributionUrl = TextEditingController(
    text: widget.view.config.attributionUrl,
  );
  late final _minZoom = TextEditingController(
    text: '${widget.view.config.minZoom}',
  );
  late final _maxZoom = TextEditingController(
    text: '${widget.view.config.maxZoom}',
  );
  late final _lat = TextEditingController(
    text: '${widget.view.config.centerLat}',
  );
  late final _lng = TextEditingController(
    text: '${widget.view.config.centerLng}',
  );
  bool _invalid = false;

  @override
  void dispose() {
    for (final controller in [
      _template,
      _attribution,
      _attributionUrl,
      _minZoom,
      _maxZoom,
      _lat,
      _lng,
    ]) {
      controller.dispose();
    }
    super.dispose();
  }

  int? _zoom(TextEditingController controller) {
    final value = int.tryParse(controller.text.trim());
    return value == null ||
            value < AppConfigRules.zoomMin ||
            value > AppConfigRules.zoomMax
        ? null
        : value;
  }

  double? _degrees(TextEditingController controller, double limit) {
    final value = double.tryParse(controller.text.trim());
    return value == null || value.abs() > limit ? null : value;
  }

  /// The configuration as typed, or null when a number is not valid.
  MapConfig? get _draft {
    final minZoom = _zoom(_minZoom);
    final maxZoom = _zoom(_maxZoom);
    final lat = _degrees(_lat, 90);
    final lng = _degrees(_lng, 180);
    if (minZoom == null || maxZoom == null || lat == null || lng == null) {
      return null;
    }
    return MapConfig(
      tileUrlTemplate: _template.text,
      attributionText: _attribution.text,
      attributionUrl: _attributionUrl.text,
      minZoom: minZoom,
      maxZoom: maxZoom,
      centerLat: lat,
      centerLng: lng,
    );
  }

  void _save() {
    final draft = _draft;
    setState(() => _invalid = draft == null);
    if (draft == null) return;
    context.read<MapConfigSaveBloc>().add(SubmitRequestedEvent(draft));
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final canWrite = widget.view.canWrite;
    return BlocConsumer<MapConfigSaveBloc, SubmitState<MapConfig>>(
      listenWhen: (previous, current) => previous.status != current.status,
      listener: (context, state) {
        if (state.result != null) {
          KezinSnackbar.show(context, message: l10n.mapConfigSaved);
          context.read<MapConfigBloc>().add(const MapConfigRefreshedEvent());
        }
      },
      builder: (context, state) {
        final busy = state.status.isLoading;
        final failure = state.failure;
        final availability = busy || !canWrite
            ? KezinFieldAvailability.disabled
            : KezinFieldAvailability.enabled;
        String? numberError(bool bad) =>
            _invalid && bad ? l10n.mapConfigNumberError : null;
        return Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          spacing: KezinSpacing.spacing16,
          children: [
            KezinTextField(
              label: l10n.mapConfigTileUrl,
              controller: _template,
              helperText: l10n.mapConfigTileUrlHelper,
              maxLength: AppConfigRules.tileUrlMaxLength,
              availability: availability,
            ),
            KezinTextField(
              label: l10n.mapConfigAttribution,
              controller: _attribution,
              helperText: l10n.mapConfigAttributionHelper,
              maxLength: AppConfigRules.attributionMaxLength,
              availability: availability,
            ),
            KezinTextField(
              label: l10n.mapConfigAttributionUrl,
              controller: _attributionUrl,
              availability: availability,
            ),
            // Two pairs, so the longer labels stay on one line and the fields
            // of a row line up.
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              spacing: KezinSpacing.spacing16,
              children: [
                Expanded(
                  child: KezinTextField(
                    label: l10n.mapConfigMinZoom,
                    controller: _minZoom,
                    errorText: numberError(_zoom(_minZoom) == null),
                    availability: availability,
                  ),
                ),
                Expanded(
                  child: KezinTextField(
                    label: l10n.mapConfigMaxZoom,
                    controller: _maxZoom,
                    errorText: numberError(_zoom(_maxZoom) == null),
                    availability: availability,
                  ),
                ),
              ],
            ),
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              spacing: KezinSpacing.spacing16,
              children: [
                Expanded(
                  child: KezinTextField(
                    label: l10n.mapConfigCenterLat,
                    controller: _lat,
                    errorText: numberError(_degrees(_lat, 90) == null),
                    availability: availability,
                  ),
                ),
                Expanded(
                  child: KezinTextField(
                    label: l10n.mapConfigCenterLng,
                    controller: _lng,
                    errorText: numberError(_degrees(_lng, 180) == null),
                    availability: availability,
                  ),
                ),
              ],
            ),
            if (failure != null)
              KezinBanner(
                tone: KezinBannerTone.error,
                title: l10n.legalErrorTitle,
                message: failure.appConfigMessage(l10n),
              ),
            if (canWrite)
              Align(
                alignment: AlignmentDirectional.centerEnd,
                child: KezinButton(
                  label: l10n.mapConfigSave,
                  expand: false,
                  loading: busy,
                  onPressed: _save,
                ),
              ),
          ],
        );
      },
    );
  }
}
