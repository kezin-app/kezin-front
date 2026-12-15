import 'package:admin_auth/admin_auth.dart';
import 'package:design_system/design_system.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';

/// Puts sign-in over the whole app while an ended session keeps its shell
/// (BRQ-13 A16, NFR-08). The navigator under it stays mounted, hidden and
/// without focus, so its screens and open dialogs keep their unsaved input.
///
/// A dialog belongs to the staff member who opened it: when the shell passes
/// to somebody else, or is dropped, the dialogs close.
class SessionEndedGate extends StatelessWidget {
  const SessionEndedGate({
    required this.navigatorKey,
    required this.child,
    super.key,
  });

  /// The key of the root navigator, the one dialogs open on.
  final GlobalKey<NavigatorState> navigatorKey;

  /// The navigator of the app.
  final Widget child;

  @override
  Widget build(BuildContext context) =>
      BlocConsumer<StaffSessionBloc, StaffSessionState>(
        listenWhen: (previous, current) =>
            previous.shellUserId != null &&
            previous.shellUserId != current.shellUserId,
        listener: (context, state) =>
            navigatorKey.currentState?.popUntil((route) => route.isFirst),
        buildWhen: (previous, current) =>
            previous.keepsShell != current.keepsShell,
        builder: (context, state) => Stack(
          fit: StackFit.expand,
          children: [
            Offstage(
              offstage: state.keepsShell,
              // The hidden screens count as not shown, so they neither name
              // the browser tab nor are asked about.
              child: TickerMode(
                enabled: !state.keepsShell,
                child: ExcludeFocus(excluding: state.keepsShell, child: child),
              ),
            ),
            if (state.keepsShell)
              const KezinDesktopTheme(child: AdminSessionEndedSignIn()),
          ],
        ),
      );
}
