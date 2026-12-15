import 'package:admin_places/src/common/domain/entities/place_enums.dart';
import 'package:admin_places/src/common/domain/entities/place_rules.dart';
import 'package:admin_places/src/common/presentation/extensions/admin_places_context_x.dart';
import 'package:admin_places/src/features/places/domain/entities/place.dart';
import 'package:admin_places/src/features/places/presentation/blocs/place_state_change/place_state_change_bloc.dart';
import 'package:admin_places/src/features/places/presentation/extensions/place_failure_text_x.dart';
import 'package:core/core.dart';
import 'package:design_system/design_system.dart';
import 'package:design_system/ui_desktop.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared/ui_desktop.dart';

/// The dialog in which a moderator archives a place or returns an archived
/// one to the picker (BRQ-13 S6 step 3; BRQ-04 A20), with a required reason.
/// It stays open on a failure and writes the server's error in it; it closes
/// when the change is saved (completes with true) or when the place was
/// changed meanwhile (completes with false, so the list reloads). Needs the
/// [PlaceStateChangeBloc] of the screen.
abstract final class PlaceStateChangeDialog {
  static Future<bool> show(
    BuildContext context, {
    required String placeId,
    required PlaceState target,
  }) async {
    final bloc = context.read<PlaceStateChangeBloc>()
      ..add(const PlaceStateChangeResetEvent());
    final done = await KezinDialog.show<bool>(
      context,
      builder: (_) => BlocProvider.value(
        value: bloc,
        child: PlaceStateChangeDialogContent(placeId: placeId, target: target),
      ),
    );
    return done ?? false;
  }
}

class PlaceStateChangeDialogContent extends StatefulWidget {
  const PlaceStateChangeDialogContent({
    required this.placeId,
    required this.target,
    super.key,
  });

  final String placeId;
  final PlaceState target;

  @override
  State<PlaceStateChangeDialogContent> createState() =>
      _PlaceStateChangeDialogContentState();
}

class _PlaceStateChangeDialogContentState
    extends State<PlaceStateChangeDialogContent> {
  final _reason = TextEditingController();
  bool _reasonInvalid = false;
  String? _failureMessage;

  bool get _archive => widget.target == PlaceState.archived;

  @override
  void dispose() {
    _reason.dispose();
    super.dispose();
  }

  void _submit() {
    final length = _reason.text.trim().length;
    final invalid =
        length < PlaceRules.reasonMinLength ||
        length > PlaceRules.reasonMaxLength;
    setState(() {
      _reasonInvalid = invalid;
      _failureMessage = null;
    });
    if (invalid) return;
    context.read<PlaceStateChangeBloc>().add(
      PlaceStateChangeSubmittedEvent(
        PlaceStateChange(
          placeId: widget.placeId,
          target: widget.target,
          reason: _reason.text,
        ),
      ),
    );
  }

  void _onResult(BuildContext context, PlaceStateChangeState state) {
    final failure = state.failure;
    if (failure == null) {
      if (state.status is SuccessStateStatus) {
        Navigator.of(context, rootNavigator: true).pop(true);
      }
      return;
    }
    if (failure.isPlaceStale) {
      // The list reloads behind the dialog and shows the place as it is.
      Navigator.of(context, rootNavigator: true).pop(false);
      return;
    }
    setState(() => _failureMessage = failure.placeMessage(context.l10n));
  }

  bool get _isDirty => _reason.text.trim().isNotEmpty;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return BlocConsumer<PlaceStateChangeBloc, PlaceStateChangeState>(
      listenWhen: (previous, current) => previous.status != current.status,
      listener: _onResult,
      builder: (context, state) {
        final busy = state.status.isLoading;
        return AdminUnsavedGuard(
          isDirty: () => _isDirty,
          child: KezinDialog<bool>(
            onClose: () => AdminUnsavedGuard.leave(context),
            title: _archive ? l10n.placesArchiveTitle : l10n.placesRestoreTitle,
            description: _archive
                ? l10n.placesArchiveDescription
                : l10n.placesRestoreDescription,
            primaryAction: KezinOverlayAction<bool>(
              label: _archive ? l10n.placesArchive : l10n.placesRestore,
              closes: false,
              enabled: !busy,
              loading: busy,
              onPressed: _submit,
            ),
            secondaryAction: KezinOverlayAction<bool>(
              label: l10n.placesCancel,
              enabled: !busy,
              closes: false,
              onPressed: () => AdminUnsavedGuard.leave(context),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              spacing: KezinSpacing.spacing16,
              children: [
                KezinTextField(
                  label: l10n.placesReasonLabel,
                  controller: _reason,
                  helperText: l10n.placesReasonHelper,
                  errorText: _reasonInvalid ? l10n.placesReasonError : null,
                  maxLength: PlaceRules.reasonMaxLength,
                  availability: busy
                      ? KezinFieldAvailability.disabled
                      : KezinFieldAvailability.enabled,
                ),
                if (_failureMessage != null)
                  KezinBanner(
                    tone: KezinBannerTone.error,
                    title: l10n.placesActionErrorTitle,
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
