import 'package:admin_auth/src/features/sign_in/presentation/blocs/sign_in/sign_in_bloc.dart';
import 'package:auto_route/auto_route.dart';
import 'package:core/core.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:shared/shared.dart';

@RoutePage()
class AdminAuthWrapperScreen extends StatelessWidget
    implements AutoRouteWrapper {
  const AdminAuthWrapperScreen({super.key});

  @override
  Widget wrappedRoute(BuildContext context) => BlocProvider(
    create: (context) =>
        context.di<SignInBloc>()..add(const SignInEvent.started()),
    child: this,
  );

  @override
  Widget build(BuildContext context) => BlocListener<SignInBloc, SignInState>(
    listenWhen: (previous, current) =>
        !previous.status.isSuccess && current.status.isSuccess,
    listener: (context, state) {
      context.router.markUrlStateForReplace();
      context.read<CoreNavigationBloc>().add(
        const CoreNavigationEvent.authenticated(),
      );
    },
    child: const AutoRouter(),
  );
}
