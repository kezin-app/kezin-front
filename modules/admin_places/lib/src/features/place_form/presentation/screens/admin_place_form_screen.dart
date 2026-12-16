import 'package:admin_places/src/common/config/router/admin_places_router.dart';
import 'package:admin_places/src/common/presentation/extensions/admin_places_context_x.dart';
import 'package:admin_places/src/features/place_form/domain/services/place_photo_drop_source.dart';
import 'package:admin_places/src/features/place_form/presentation/blocs/place_confirm/place_confirm_bloc.dart';
import 'package:admin_places/src/features/place_form/presentation/blocs/place_form/place_form_bloc.dart';
import 'package:admin_places/src/features/place_form/presentation/blocs/place_location_search/place_location_search_bloc.dart';
import 'package:admin_places/src/features/place_form/presentation/blocs/place_photo_upload/place_photo_upload_bloc.dart';
import 'package:admin_places/src/features/place_form/presentation/blocs/place_save/place_save_bloc.dart';
import 'package:admin_places/src/features/place_form/presentation/extensions/place_form_labels_x.dart';
import 'package:admin_places/src/features/place_form/presentation/widgets/place_form_view.dart';
import 'package:auto_route/auto_route.dart';
import 'package:core/core.dart';
import 'package:design_system/design_system.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared/admin_navigation.dart';
import 'package:shared/shared.dart';
import 'package:shared/ui_desktop.dart';

/// The place form (BRQ-13 S6 steps 1-2, 4): `/home/places/new` adds a place
/// and `/home/places/<id>` edits one. The segment `new` is never a place id.
@RoutePage()
class AdminPlaceFormScreen extends StatelessWidget implements AutoRouteWrapper {
  const AdminPlaceFormScreen({
    @PathParam('placeId') required this.placeId,
    super.key,
  });

  final String placeId;

  String? get _editedPlaceId =>
      placeId == AdminPlacesPaths.newSegment ? null : placeId;

  @override
  Widget wrappedRoute(BuildContext context) =>
      RepositoryProvider<PlacePhotoDropSource>(
        create: (context) => sl<PlacePhotoDropSource>(),
        child: MultiBlocProvider(
          providers: [
            BlocProvider(
              create: (context) =>
                  sl<PlaceFormBloc>()
                    ..add(PlaceFormStartedEvent(placeId: _editedPlaceId)),
            ),
            BlocProvider(create: (context) => sl<PlaceSaveBloc>()),
            BlocProvider(create: (context) => sl<PlaceConfirmBloc>()),
            BlocProvider(create: (context) => sl<PlaceLocationSearchBloc>()),
            BlocProvider(create: (context) => sl<PlacePhotoUploadBloc>()),
          ],
          child: this,
        ),
      );

  @override
  Widget build(BuildContext context) =>
      PlaceFormBody(onClose: () => context.router.maybePop());
}

/// What the screen shows for the state of [PlaceFormBloc]: loading, the form,
/// "Not available for your role", "This place no longer exists", or the
/// error with a retry. The form widget is kept while the state does not
/// change, so what was typed stays.
class PlaceFormBody extends StatelessWidget {
  const PlaceFormBody({required this.onClose, super.key});

  final VoidCallback onClose;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final state = context.watch<PlaceFormBloc>().state;
    final failure = state.failure;
    final data = state.data;
    if (data != null) return PlaceFormView(data: data, onClose: onClose);
    if (failure != null) {
      if (failure.isForbidden) {
        return const Center(child: AdminNotAvailableState());
      }
      final missing = failure.placeFormErrorCode == 'PLACE_NOT_FOUND';
      final offline = failure is NoConnectionFailure;
      return Center(
        child: KezinStateView(
          illustration: StatusIllustration.empty,
          title: missing
              ? l10n.placesErrorNotFound
              : offline
              ? l10n.placesOfflineTitle
              : l10n.placeFormLoadErrorTitle,
          description: missing
              ? l10n.placeFormMissingDescription
              : offline
              ? l10n.placesOfflineDescription
              : l10n.placesErrorDescription,
          actionLabel: missing ? l10n.placeFormBack : l10n.placesRetry,
          onAction: missing
              ? onClose
              : () => context.read<PlaceFormBloc>().add(
                  const PlaceFormRetriedEvent(),
                ),
        ),
      );
    }
    return Center(
      child: KezinProgress(
        type: KezinProgressType.circular,
        semanticLabel: l10n.placeFormLoading,
      ),
    );
  }
}
