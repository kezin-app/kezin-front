import 'dart:js_interop';

import 'package:web/web.dart' as web;

/// Shows the prompt of the browser on reload or close while [hasUnsaved]
/// answers true; the browser words it. Returns what removes the warning.
void Function() warnBeforeLeaving(bool Function() hasUnsaved) {
  final listener = (web.BeforeUnloadEvent event) {
    if (!hasUnsaved()) return;
    event
      ..preventDefault()
      // Older browsers ask only with a value set.
      ..returnValue = 'unsaved';
  }.toJS;
  web.window.addEventListener('beforeunload', listener);
  return () => web.window.removeEventListener('beforeunload', listener);
}
