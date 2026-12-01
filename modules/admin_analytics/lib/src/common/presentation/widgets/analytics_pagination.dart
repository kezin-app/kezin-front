import 'package:admin_analytics/src/common/presentation/extensions/admin_analytics_context_x.dart';
import 'package:design_system/ui_desktop.dart';
import 'package:flutter/widgets.dart';

/// The pagination under a table of one page at a time; hidden for a single
/// page.
class AnalyticsPagination extends StatelessWidget {
  const AnalyticsPagination({
    required this.page,
    required this.totalPages,
    required this.onChanged,
    super.key,
  });

  /// 1-based.
  final int page;
  final int totalPages;

  /// Called with the 1-based page.
  final ValueChanged<int> onChanged;

  @override
  Widget build(BuildContext context) => KezinDesktopPagination(
    currentIndex: (page - 1).clamp(0, totalPages - 1),
    pageCount: totalPages,
    rangeLabel: context.l10n.analyticsPagination(page, totalPages),
    onChanged: (index) => onChanged(index + 1),
  );
}
