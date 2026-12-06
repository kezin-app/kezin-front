import 'dart:async';

import 'package:flutter/widgets.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

/// Opens an absolute admin path (`/home/…`, from the path classes of
/// `shared`) inside the mounted shell: only the content changes, the sidebar
/// stays, the section's tab is shown and the screen is pushed on that
/// section's own stack.
///
/// `apps/admin_app` provides one, backed by its router; modules reach it
/// only through `BuildContext.openAdminPath`.
class AdminPathOpener {
  const AdminPathOpener(this._open);

  final FutureOr<void> Function(String path) _open;

  void open(String path) => unawaited(Future.sync(() => _open(path)));
}

extension AdminPathContextX on BuildContext {
  /// Opens [path] through the [AdminPathOpener] provided above.
  void openAdminPath(String path) =>
      RepositoryProvider.of<AdminPathOpener>(this).open(path);
}
