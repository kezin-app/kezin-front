/// Makes the browser ask on reload, close and leaving the page while there
/// is unsaved input (BRQ-13 R16).
library;

export 'leave_warning_stub.dart'
    if (dart.library.js_interop) 'leave_warning_web.dart';
