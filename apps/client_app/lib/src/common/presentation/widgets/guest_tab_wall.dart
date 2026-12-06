import 'dart:math' as math;

import 'package:client_app/src/common/client_app_localization_x.dart';
import 'package:design_system/design_system.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared/shared.dart';

/// The "Register first" state a guest sees on a protected main tab
/// (BRQ-01 R17, R18, S11, AC21): `KezinRegistrationWall` with the tab's
/// copy, no data of the tab. The main navigation stays visible.
///
/// «Зарегистрироваться» and «Уже есть аккаунт? Войти» both open the sign-in
/// flow over the shell (AC22) through `context.startSignIn`; the primitive
/// mode goes in the sign-in path until Stories 101.2 / 101.3 split the flows,
/// and the tab to resume after sign-in is written as the pending intent
/// (BRQ-01 S2, R4; Story 101.7, D3).
class GuestTabWall extends StatefulWidget {
  const GuestTabWall({
    required this.tab,
    required this.title,
    required this.description,
    required this.benefits,
    super.key,
  });

  /// The tab this wall stands in for: resumed after sign-in (Story 101.7).
  final ClientMainTab tab;
  final String title;
  final String description;
  final List<String> benefits;

  @override
  State<GuestTabWall> createState() => _GuestTabWallState();
}

class _GuestTabWallState extends State<GuestTabWall> {
  final ScrollController _scrollController = ScrollController();

  @override
  void dispose() {
    _scrollController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    // The viewport runs under the floating main navigation (the shell sets
    // `Scaffold.extendBody`), so the content scrolls behind the bar instead
    // of being cut at its edge; the padding keeps it clear of the status
    // bar and lets its end scroll above the bar.
    final padding =
        MediaQuery.paddingOf(context) +
        const EdgeInsets.all(KezinSpacing.spacing24);
    return Scaffold(
      body: MainTabScrollToTop(
        controller: _scrollController,
        child: LayoutBuilder(
          builder: (context, constraints) => SingleChildScrollView(
            controller: _scrollController,
            padding: padding,
            child: ConstrainedBox(
              constraints: BoxConstraints(
                minHeight: math.max(
                  0,
                  constraints.maxHeight - padding.vertical,
                ),
              ),
              child: Center(
                child: KezinRegistrationWall(
                  title: widget.title,
                  description: widget.description,
                  benefits: widget.benefits,
                  registerLabel: l10n.registrationWallRegister,
                  onRegister: () => context.startSignIn(
                    intent: PendingDestination.tab(widget.tab),
                    mode: SignInMode.register,
                  ),
                  signInLabel: l10n.registrationWallSignIn,
                  onSignIn: () => context.startSignIn(
                    intent: PendingDestination.tab(widget.tab),
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
