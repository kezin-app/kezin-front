import 'package:admin_places/src/common/config/router/admin_places_router.dart';
import 'package:admin_places/src/features/places/presentation/blocs/place_state_change/place_state_change_bloc.dart';
import 'package:admin_places/src/features/places/presentation/blocs/places/places_bloc.dart';
import 'package:admin_places/src/features/places/presentation/widgets/places_view.dart';
import 'package:auto_route/auto_route.dart';
import 'package:core/core.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';

/// The place catalog (BRQ-13 S6), at `/home/places`: every place with the
/// date its information was last confirmed and the 90-day flag.
@RoutePage()
class AdminPlacesScreen extends StatelessWidget implements AutoRouteWrapper {
  const AdminPlacesScreen({super.key});

  @override
  Widget wrappedRoute(BuildContext context) => MultiBlocProvider(
    providers: [
      BlocProvider(
        create: (context) => sl<PlacesBloc>()..add(const PlacesStartedEvent()),
      ),
      BlocProvider(create: (context) => sl<PlaceStateChangeBloc>()),
    ],
    child: this,
  );

  @override
  Widget build(BuildContext context) => PlacesView(
    onOpenForm: (placeId) => context.router.push(
      AdminPlaceFormRoute(
        placeId: placeId ?? AdminPlacesPaths.newSegment,
      ),
    ),
  );
}
