import 'package:admin_app/src/common/presentation/widgets/admin_desktop_gate_page.dart';
import 'package:material_ui/material_ui.dart';

/// Shows the admin only in a desktop-wide window (BRQ-13 A15, AC12).
///
/// Below [minWidth] it shows [AdminDesktopGatePage]. The [child] (the app
/// content) is not built until the window has been at least [minWidth]
/// wide once, so a narrow first open sends no request. After that the
/// child stays mounted: narrowing hides it offstage and turns off its
/// animations (tickers) and focus — timers, streams and other work it
/// started keep running — and widening shows the same state again without
/// re-initialising.
class AdminDesktopGate extends StatefulWidget {
  const AdminDesktopGate({required this.child, super.key});

  /// The narrowest window the admin works in (product rule, inclusive).
  static const double minWidth = 1024;

  final Widget child;

  @override
  State<AdminDesktopGate> createState() => _AdminDesktopGateState();
}

class _AdminDesktopGateState extends State<AdminDesktopGate> {
  bool _contentBuilt = false;

  @override
  Widget build(BuildContext context) {
    final wide = MediaQuery.sizeOf(context).width >= AdminDesktopGate.minWidth;
    if (wide) _contentBuilt = true;
    if (!_contentBuilt) return const AdminDesktopGatePage();

    return Stack(
      fit: StackFit.expand,
      children: [
        Offstage(
          offstage: !wide,
          child: TickerMode(
            enabled: wide,
            child: ExcludeFocus(excluding: !wide, child: widget.child),
          ),
        ),
        if (!wide) const AdminDesktopGatePage(),
      ],
    );
  }
}
