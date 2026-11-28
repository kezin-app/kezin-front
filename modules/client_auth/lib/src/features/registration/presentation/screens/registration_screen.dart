import 'package:auto_route/auto_route.dart';
import 'package:client_auth/src/features/registration/presentation/blocs/registration/registration_bloc.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared/shared.dart';

/// The root of the registration (BRQ-01 S5), stacked over the guest shell
/// by `RegistrationRouteContract`: consents, date of birth, then name,
/// interests and city, sharing one [RegistrationBloc]. The documents and
/// catalogs load in the interface language when it opens.
@RoutePage()
class RegistrationScreen extends StatelessWidget implements AutoRouteWrapper {
  const RegistrationScreen({super.key});

  @override
  Widget wrappedRoute(BuildContext context) {
    final languageCode = Localizations.localeOf(context).languageCode;
    return BlocProvider(
      create: (context) =>
          context.di<RegistrationBloc>()
            ..add(RegistrationEvent.started(languageCode: languageCode)),
      child: this,
    );
  }

  @override
  Widget build(BuildContext context) => const AutoRouter();
}
