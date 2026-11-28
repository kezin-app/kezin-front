import 'package:design_system/src/common/pickers/internal/kezin_calendar_day.dart';
import 'package:design_system/src/foundation/tokens/kezin_size.dart';
import 'package:design_system/src/foundation/tokens/kezin_spacing.dart';
import 'package:material_ui/material_ui.dart';

/// The years of a date picker, [firstYear]…[lastYear], as a scrollable grid
/// of three columns of `.Shared/Internal/CalendarDay` pills. The
/// [selectedYear] is Selected and scrolled into view when the grid appears;
/// [currentYear] has the Today dot. A tap reports the year to [onYear].
class KezinYearGrid extends StatefulWidget {
  const KezinYearGrid({
    required this.firstYear,
    required this.lastYear,
    required this.selectedYear,
    required this.currentYear,
    required this.onYear,
    super.key,
  });

  final int firstYear;
  final int lastYear;
  final int selectedYear;
  final int currentYear;
  final ValueChanged<int> onYear;

  /// Years per row.
  static const int columns = 3;

  /// Rows that fit without scrolling.
  static const int visibleRows = 5;

  @override
  State<KezinYearGrid> createState() => _KezinYearGridState();
}

class _KezinYearGridState extends State<KezinYearGrid> {
  static const double _rowHeight =
      KezinSize.calendarDayHeight + KezinSpacing.spacing12;

  late final ScrollController _controller;

  int get _count => widget.lastYear - widget.firstYear + 1;

  @override
  void initState() {
    super.initState();
    final row =
        (widget.selectedYear - widget.firstYear) ~/ KezinYearGrid.columns;
    // Puts the selected row in the middle of the window.
    final offset = (row - KezinYearGrid.visibleRows ~/ 2) * _rowHeight;
    _controller = ScrollController(
      initialScrollOffset: offset < 0 ? 0 : offset,
    );
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: KezinYearGrid.visibleRows * _rowHeight - KezinSpacing.spacing12,
      child: GridView.builder(
        controller: _controller,
        padding: EdgeInsets.zero,
        itemCount: _count,
        gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
          crossAxisCount: KezinYearGrid.columns,
          mainAxisExtent: KezinSize.calendarDayHeight,
          mainAxisSpacing: KezinSpacing.spacing12,
        ),
        itemBuilder: (context, index) {
          final year = widget.firstYear + index;
          return KezinCalendarDay(
            label: '$year',
            semanticLabel: '$year',
            selected: year == widget.selectedYear,
            today: year == widget.currentYear,
            onTap: () => widget.onYear(year),
          );
        },
      ),
    );
  }
}
