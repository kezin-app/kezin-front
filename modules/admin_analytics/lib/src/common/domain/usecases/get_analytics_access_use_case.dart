import 'package:admin_analytics/src/common/domain/entities/analytics_access.dart';
import 'package:admin_analytics/src/common/domain/services/analytics_access_guard.dart';
import 'package:injectable/injectable.dart';

/// Tells what the signed-in role may do in the metrics section (BRQ-13 4.2,
/// R11), read only when the role has no access. The server stays the
/// authority.
///
/// Reads the session held in memory, so a screen knows its section
/// navigation before its figures load.
@lazySingleton
class GetAnalyticsAccessUseCase {
  GetAnalyticsAccessUseCase(this._guard);

  final AnalyticsAccessGuard _guard;

  AnalyticsAccess call() => _guard
      .check('$runtimeType.call')
      .getOrElse(() => const AnalyticsAccess.readOnly());
}
