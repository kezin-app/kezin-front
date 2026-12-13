import 'package:admin_auth/src/features/sign_in/presentation/blocs/sign_in/sign_in_bloc.dart';
import 'package:admin_auth/src/features/sign_in/presentation/screens/admin_sign_in_screen.dart';
import 'package:core/core.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:shared/shared.dart';

/// Sign-in for a session the server ended. It stands outside the router, so
/// the app can draw it over everything the router shows, open dialogs
/// included, and leave them as they were (BRQ-13 A16, NFR-08).
class AdminSessionEndedSignIn extends StatelessWidget {
  const AdminSessionEndedSignIn({super.key});

  @override
  Widget build(BuildContext context) => BlocProvider(
    create: (context) =>
        context.di<SignInBloc>()..add(const SignInEvent.started()),
    child: BlocListener<SignInBloc, SignInState>(
      listenWhen: (previous, current) =>
          !previous.status.isSuccess && current.status.isSuccess,
      listener: (context, state) => context.read<CoreNavigationBloc>().add(
        const CoreNavigationEvent.authenticated(),
      ),
      // The text fields need an overlay, and there is no navigator here.
      child: Overlay.wrap(child: const AdminSignInScreen()),
    ),
  );
}
