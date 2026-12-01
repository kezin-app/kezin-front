import 'package:admin_analytics/src/common/presentation/extensions/admin_analytics_context_x.dart';
import 'package:admin_analytics/src/common/presentation/extensions/analytics_failure_x.dart';
import 'package:core/core.dart';
import 'package:design_system/design_system.dart';
import 'package:flutter/widgets.dart';

/// Why the figures did not load, with the retry action. The texts follow the
/// server's stable error code (for example `ANALYTICS_RANGE_INVALID`), never
/// its message.
class AnalyticsFailureBanner extends StatelessWidget {
  const AnalyticsFailureBanner({
    required this.failure,
    required this.onRetry,
    super.key,
  });

  final Failure failure;
  final VoidCallback onRetry;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return KezinBanner(
      tone: failure.isOffline ? KezinBannerTone.offline : KezinBannerTone.error,
      title: failure.title(l10n),
      message: failure.message(l10n),
      primaryActionLabel: l10n.analyticsRetry,
      onPrimaryAction: onRetry,
    );
  }
}
