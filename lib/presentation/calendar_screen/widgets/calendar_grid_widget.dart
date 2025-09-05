import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:sizer/sizer.dart';

import '../../../core/app_export.dart';
import '../../../theme/app_theme.dart';

class CalendarGridWidget extends StatelessWidget {
  final DateTime currentDate;
  final List<Map<String, dynamic>> events;
  final Function(DateTime) onDateTap;
  final bool isWeekView;

  const CalendarGridWidget({
    super.key,
    required this.currentDate,
    required this.events,
    required this.onDateTap,
    required this.isWeekView,
  });

  List<DateTime> _getDaysInMonth() {
    final firstDay = DateTime(currentDate.year, currentDate.month, 1);
    final startDate = firstDay.subtract(Duration(days: firstDay.weekday % 7));

    List<DateTime> days = [];
    for (int i = 0; i < 42; i++) {
      days.add(startDate.add(Duration(days: i)));
    }
    return days;
  }

  List<DateTime> _getDaysInWeek() {
    final startOfWeek =
        currentDate.subtract(Duration(days: currentDate.weekday % 7));
    List<DateTime> days = [];
    for (int i = 0; i < 7; i++) {
      days.add(startOfWeek.add(Duration(days: i)));
    }
    return days;
  }

  List<Map<String, dynamic>> _getEventsForDate(DateTime date) {
    return events.where((event) {
      final eventDate = event['date'] as DateTime;
      return eventDate.year == date.year &&
          eventDate.month == date.month &&
          eventDate.day == date.day;
    }).toList();
  }

  Color _getEventColor(String type) {
    switch (type) {
      case 'personal':
        return AppTheme.lightTheme.colorScheme.primary;
      case 'partner':
        return const Color(0xFF8B5CF6);
      case 'shared':
        return AppTheme.lightTheme.colorScheme.tertiary;
      case 'birthday':
        return const Color(0xFFEC4899);
      case 'anniversary':
        return const Color(0xFFF59E0B);
      default:
        return AppTheme.lightTheme.colorScheme.primary;
    }
  }

  Widget _buildEventDots(List<Map<String, dynamic>> dayEvents) {
    if (dayEvents.isEmpty) return const SizedBox.shrink();

    if (dayEvents.length == 1) {
      return Container(
        width: 6,
        height: 6,
        decoration: BoxDecoration(
          color: _getEventColor(dayEvents.first['type'] as String),
          shape: BoxShape.circle,
        ),
      );
    }

    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Container(
          width: 5,
          height: 5,
          decoration: BoxDecoration(
            color: _getEventColor(dayEvents.first['type'] as String),
            shape: BoxShape.circle,
          ),
        ),
        SizedBox(width: 1),
        Container(
          padding: EdgeInsets.symmetric(horizontal: 4, vertical: 1),
          decoration: BoxDecoration(
            color: AppTheme.lightTheme.colorScheme.primary,
            borderRadius: BorderRadius.circular(8),
          ),
          child: Text(
            '${dayEvents.length}',
            style: TextStyle(
              color: Colors.white,
              fontSize: 8,
              fontWeight: FontWeight.w500,
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildDayCell(DateTime date) {
    final dayEvents = _getEventsForDate(date);
    final isCurrentMonth = date.month == currentDate.month;
    final isToday = DateTime.now().year == date.year &&
        DateTime.now().month == date.month &&
        DateTime.now().day == date.day;
    final isSelected = currentDate.year == date.year &&
        currentDate.month == date.month &&
        currentDate.day == date.day;

    return GestureDetector(
      onTap: () {
        HapticFeedback.lightImpact();
        onDateTap(date);
      },
      child: Container(
        decoration: BoxDecoration(
          color: isSelected
              ? AppTheme.lightTheme.colorScheme.primary.withValues(alpha: 0.1)
              : Colors.transparent,
          borderRadius: BorderRadius.circular(8),
          border: isToday
              ? Border.all(
                  color: AppTheme.lightTheme.colorScheme.primary,
                  width: 2,
                )
              : null,
        ),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Text(
              '${date.day}',
              style: AppTheme.lightTheme.textTheme.bodyMedium?.copyWith(
                color: isCurrentMonth
                    ? (isToday
                        ? AppTheme.lightTheme.colorScheme.primary
                        : AppTheme.lightTheme.colorScheme.onSurface)
                    : AppTheme.lightTheme.colorScheme.onSurface
                        .withValues(alpha: 0.4),
                fontWeight: isToday ? FontWeight.w600 : FontWeight.w400,
              ),
            ),
            SizedBox(height: 2),
            _buildEventDots(dayEvents),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final days = isWeekView ? _getDaysInWeek() : _getDaysInMonth();
    final weekdays = ['Sun', 'Mon', 'Tue', 'Wed', 'Thu', 'Fri', 'Sat'];

    return Container(
      padding: EdgeInsets.symmetric(horizontal: 4.w),
      child: Column(
        children: [
          // Weekday headers
          Container(
            height: 6.h,
            child: Row(
              children: weekdays
                  .map((weekday) => Expanded(
                        child: Center(
                          child: Text(
                            weekday,
                            style: AppTheme.lightTheme.textTheme.labelMedium
                                ?.copyWith(
                              color: AppTheme.lightTheme.colorScheme.onSurface
                                  .withValues(alpha: 0.6),
                              fontWeight: FontWeight.w500,
                            ),
                          ),
                        ),
                      ))
                  .toList(),
            ),
          ),

          // Calendar grid
          Container(
            height: isWeekView ? 8.h : 48.h,
            child: GridView.builder(
              physics: const NeverScrollableScrollPhysics(),
              gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                crossAxisCount: 7,
                childAspectRatio: 1.0,
              ),
              itemCount: days.length,
              itemBuilder: (context, index) => _buildDayCell(days[index]),
            ),
          ),
        ],
      ),
    );
  }
}
