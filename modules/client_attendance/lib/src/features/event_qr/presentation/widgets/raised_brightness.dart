import 'dart:async';

import 'package:flutter/widgets.dart';
import 'package:screen_brightness/screen_brightness.dart';

/// Raises the screen brightness to the maximum while it is shown and gives
/// it back when it goes (BRQ-06 S1 step 1: the code is read from another
/// phone). A brightness the platform refuses to change is ignored; the code
/// is still shown.
class RaisedBrightness extends StatefulWidget {
  const RaisedBrightness({required this.child, super.key});

  final Widget child;

  @override
  State<RaisedBrightness> createState() => _RaisedBrightnessState();
}

class _RaisedBrightnessState extends State<RaisedBrightness> {
  @override
  void initState() {
    super.initState();
    unawaited(
      _set(() => ScreenBrightness.instance.setApplicationScreenBrightness(1)),
    );
  }

  @override
  void dispose() {
    unawaited(
      _set(() => ScreenBrightness.instance.resetApplicationScreenBrightness()),
    );
    super.dispose();
  }

  Future<void> _set(Future<void> Function() change) async {
    try {
      await change();
    } on Object {
      // No plugin (tests, desktop) or a refusal: keep the screen as it is.
    }
  }

  @override
  Widget build(BuildContext context) => widget.child;
}
