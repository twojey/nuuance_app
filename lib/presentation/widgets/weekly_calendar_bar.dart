import 'package:flutter/material.dart';
import 'package:nuuance/core/theme/theme.dart';

/// Widget calendrier hebdomadaire custom Nuuance
class WeeklyCalendarBar extends StatefulWidget {
  final DateTime selectedDate;
  final ValueChanged<DateTime> onDateSelected;
  final Color accentColor;

  const WeeklyCalendarBar({
    Key? key,
    required this.selectedDate,
    required this.onDateSelected,
    this.accentColor = AppColors.indigo,
  }) : super(key: key);

  @override
  State<WeeklyCalendarBar> createState() => _WeeklyCalendarBarState();
}

class _WeeklyCalendarBarState extends State<WeeklyCalendarBar> {
  late DateTime _weekStart;

  @override
  void initState() {
    super.initState();
    _weekStart = _getStartOfWeek(widget.selectedDate);
  }

  @override
  void didUpdateWidget(covariant WeeklyCalendarBar oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (!_isSameWeek(widget.selectedDate, _weekStart)) {
      _weekStart = _getStartOfWeek(widget.selectedDate);
    }
  }

  DateTime _getStartOfWeek(DateTime date) {
    // Lundi = 1, Dimanche = 7
    int diff = date.weekday - DateTime.monday;
    return DateTime(date.year, date.month, date.day).subtract(Duration(days: diff));
  }

  bool _isSameWeek(DateTime d1, DateTime weekStart) {
    final start = _getStartOfWeek(d1);
    return start.year == weekStart.year && start.month == weekStart.month && start.day == weekStart.day;
  }

  void _goToPreviousWeek() {
    setState(() {
      _weekStart = _weekStart.subtract(const Duration(days: 7));
    });
  }

  void _goToNextWeek() {
    setState(() {
      _weekStart = _weekStart.add(const Duration(days: 7));
    });
  }

  @override
  Widget build(BuildContext context) {
    final days = List.generate(7, (i) => _weekStart.add(Duration(days: i)));
    return Row(
      children: [
        IconButton(
          icon: const Icon(Icons.chevron_left),
          splashRadius: 22,
          onPressed: _goToPreviousWeek,
          color: AppColors.textSecondary,
        ),
        Expanded(
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: days.map((date) {
              final isSelected = date.year == widget.selectedDate.year && date.month == widget.selectedDate.month && date.day == widget.selectedDate.day;
              return Expanded(
                flex: isSelected ? 2 : 1,
                child: GestureDetector(
                  onTap: () => widget.onDateSelected(date),
                  child: AnimatedContainer(
                    duration: const Duration(milliseconds: 200),
                    curve: Curves.easeInOut,
                    padding: EdgeInsets.symmetric(vertical: 6, horizontal: isSelected ? 12 : 8),
                    decoration: BoxDecoration(
                      color: isSelected ? AppColors.completionBlue : Colors.transparent,
                      borderRadius: BorderRadius.circular(18),
                    ),
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Text(
                          isSelected ? _dayShortName(date.weekday) : _dayVeryShortName(date.weekday),
                          textAlign: TextAlign.center,
                          style: (isSelected
                                  ? AppTypography.bodyLarge(color: AppColors.textPrimary)
                                  : AppTypography.labelSmall(color: AppColors.textSecondary).copyWith(fontSize: 10))
                              .copyWith(fontWeight: FontWeight.bold),
                        ),
                        Text(
                          '${date.day}',
                          textAlign: TextAlign.center,
                          style: (isSelected
                                  ? AppTypography.bodyLarge(color: AppColors.textPrimary)
                                  : AppTypography.labelSmall(color: AppColors.textSecondary).copyWith(fontSize: 10))
                              .copyWith(fontWeight: FontWeight.bold),
                        ),
                      ],
                    ),
                  ),
                ),
              );
            }).toList(),
          ),
        ),
        IconButton(
          icon: const Icon(Icons.chevron_right),
          splashRadius: 22,
          onPressed: _goToNextWeek,
          color: AppColors.textSecondary,
        ),
      ],
    );
  }

  String _dayShortName(int weekday) {
    switch (weekday) {
      case DateTime.monday:
        return 'Lun';
      case DateTime.tuesday:
        return 'Mar';
      case DateTime.wednesday:
        return 'Mer';
      case DateTime.thursday:
        return 'Jeu';
      case DateTime.friday:
        return 'Ven';
      case DateTime.saturday:
        return 'Sam';
      case DateTime.sunday:
        return 'Dim';
      default:
        return '';
    }
  }

  String _dayVeryShortName(int weekday) {
    switch (weekday) {
      case DateTime.monday:
        return 'L';
      case DateTime.tuesday:
        return 'M';
      case DateTime.wednesday:
        return 'M';
      case DateTime.thursday:
        return 'J';
      case DateTime.friday:
        return 'V';
      case DateTime.saturday:
        return 'S';
      case DateTime.sunday:
        return 'D';
      default:
        return '';
    }
  }
}
