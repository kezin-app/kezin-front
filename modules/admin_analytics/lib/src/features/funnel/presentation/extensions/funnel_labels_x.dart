import 'package:admin_analytics/gen/l10n/admin_analytics_localizations.dart';
import 'package:admin_analytics/src/features/funnel/domain/entities/funnel.dart';

extension CounterNameLabelX on CounterName {
  String label(AdminAnalyticsLocalizations l10n) => switch (this) {
    CounterName.screenView => l10n.counterScreenView,
    CounterName.eventView => l10n.counterEventView,
    CounterName.join => l10n.counterJoin,
    CounterName.confirm => l10n.counterConfirm,
    CounterName.attend => l10n.counterAttend,
    CounterName.create => l10n.counterCreate,
    CounterName.publish => l10n.counterPublish,
    CounterName.report => l10n.counterReport,
    CounterName.shareOpened => l10n.counterShareOpened,
  };
}
