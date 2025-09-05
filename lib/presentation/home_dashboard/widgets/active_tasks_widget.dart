import 'package:flutter/material.dart';
import 'package:sizer/sizer.dart';

import '../../../core/app_export.dart';

class ActiveTasksWidget extends StatelessWidget {
  final List<Map<String, dynamic>> activeTasks;
  final VoidCallback onCreateTask;

  const ActiveTasksWidget({
    super.key,
    required this.activeTasks,
    required this.onCreateTask,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: EdgeInsets.all(4.w),
      decoration: BoxDecoration(
        color: AppTheme.lightTheme.colorScheme.surface,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(
          color: AppTheme.lightTheme.colorScheme.outline.withValues(alpha: 0.1),
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                'Active Tasks',
                style: AppTheme.lightTheme.textTheme.titleMedium?.copyWith(
                  fontWeight: FontWeight.w600,
                  color: AppTheme.lightTheme.colorScheme.onSurface,
                ),
              ),
              TextButton(
                onPressed: onCreateTask,
                child: Text(
                  'Create Task',
                  style: AppTheme.lightTheme.textTheme.labelMedium?.copyWith(
                    color: AppTheme.primary,
                    fontWeight: FontWeight.w500,
                  ),
                ),
              ),
            ],
          ),
          SizedBox(height: 2.h),
          activeTasks.isEmpty
              ? _buildEmptyState()
              : Column(
                  children: [
                    _buildProgressOverview(),
                    SizedBox(height: 2.h),
                    ...activeTasks
                        .take(3)
                        .map((task) => _buildTaskItem(task))
                        .toList(),
                  ],
                ),
        ],
      ),
    );
  }

  Widget _buildEmptyState() {
    return Container(
      width: double.infinity,
      padding: EdgeInsets.symmetric(vertical: 3.h),
      child: Column(
        children: [
          CustomIconWidget(
            iconName: 'task_alt',
            color: AppTheme.lightTheme.colorScheme.onSurfaceVariant,
            size: 32,
          ),
          SizedBox(height: 1.h),
          Text(
            'No active tasks',
            style: AppTheme.lightTheme.textTheme.bodyMedium?.copyWith(
              color: AppTheme.lightTheme.colorScheme.onSurfaceVariant,
            ),
          ),
          Text(
            'Create your first task together',
            style: AppTheme.lightTheme.textTheme.bodySmall?.copyWith(
              color: AppTheme.lightTheme.colorScheme.onSurfaceVariant,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildProgressOverview() {
    final completedTasks =
        activeTasks.where((task) => task['status'] == 'Done').length;
    final inProgressTasks =
        activeTasks.where((task) => task['status'] == 'In Progress').length;
    final todoTasks =
        activeTasks.where((task) => task['status'] == 'To Do').length;

    return Container(
      padding: EdgeInsets.all(3.w),
      decoration: BoxDecoration(
        color: AppTheme.lightTheme.colorScheme.primaryContainer
            .withValues(alpha: 0.1),
        borderRadius: BorderRadius.circular(8),
      ),
      child: Row(
        children: [
          Expanded(
            child: _buildProgressItem('To Do', todoTasks, Colors.grey),
          ),
          Expanded(
            child: _buildProgressItem(
                'In Progress', inProgressTasks, Colors.orange),
          ),
          Expanded(
            child: _buildProgressItem('Done', completedTasks, AppTheme.success),
          ),
        ],
      ),
    );
  }

  Widget _buildProgressItem(String label, int count, Color color) {
    return Column(
      children: [
        Container(
          width: 8.w,
          height: 8.w,
          decoration: BoxDecoration(
            color: color,
            shape: BoxShape.circle,
          ),
          child: Center(
            child: Text(
              count.toString(),
              style: AppTheme.lightTheme.textTheme.labelSmall?.copyWith(
                color: Colors.white,
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
        ),
        SizedBox(height: 0.5.h),
        Text(
          label,
          style: AppTheme.lightTheme.textTheme.labelSmall?.copyWith(
            color: AppTheme.lightTheme.colorScheme.onSurfaceVariant,
          ),
          textAlign: TextAlign.center,
        ),
      ],
    );
  }

  Widget _buildTaskItem(Map<String, dynamic> task) {
    final dueDate = _parseTaskDate(task['dueDate']);
    final isOverdue = dueDate != null && dueDate.isBefore(DateTime.now());
    final isDueSoon = dueDate != null &&
        dueDate.isAfter(DateTime.now()) &&
        dueDate.isBefore(DateTime.now().add(const Duration(days: 2)));

    return Container(
      margin: EdgeInsets.only(bottom: 1.h),
      padding: EdgeInsets.all(3.w),
      decoration: BoxDecoration(
        color: isOverdue
            ? Colors.red.withValues(alpha: 0.1)
            : isDueSoon
                ? Colors.orange.withValues(alpha: 0.1)
                : AppTheme.lightTheme.colorScheme.surface,
        borderRadius: BorderRadius.circular(8),
        border: Border.all(
          color: isOverdue
              ? Colors.red.withValues(alpha: 0.3)
              : isDueSoon
                  ? Colors.orange.withValues(alpha: 0.3)
                  : AppTheme.lightTheme.colorScheme.outline
                      .withValues(alpha: 0.1),
        ),
      ),
      child: Row(
        children: [
          Container(
            width: 3.w,
            height: 6.h,
            decoration: BoxDecoration(
              color: _getStatusColor(task['status']),
              borderRadius: BorderRadius.circular(2),
            ),
          ),
          SizedBox(width: 3.w),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  task['title'] as String? ?? 'Untitled Task',
                  style: AppTheme.lightTheme.textTheme.labelMedium?.copyWith(
                    fontWeight: FontWeight.w500,
                    color: AppTheme.lightTheme.colorScheme.onSurface,
                  ),
                ),
                SizedBox(height: 0.5.h),
                Row(
                  children: [
                    Container(
                      padding: EdgeInsets.symmetric(
                          horizontal: 2.w, vertical: 0.5.h),
                      decoration: BoxDecoration(
                        color: _getStatusColor(task['status'])
                            .withValues(alpha: 0.2),
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: Text(
                        task['status'] as String? ?? 'Unknown',
                        style:
                            AppTheme.lightTheme.textTheme.labelSmall?.copyWith(
                          color: _getStatusColor(task['status']),
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                    ),
                    SizedBox(width: 2.w),
                    if (task['assignedTo'] != null)
                      Text(
                        '• ${task['assignedTo']}',
                        style:
                            AppTheme.lightTheme.textTheme.bodySmall?.copyWith(
                          color:
                              AppTheme.lightTheme.colorScheme.onSurfaceVariant,
                        ),
                      ),
                  ],
                ),
                if (dueDate != null) ...[
                  SizedBox(height: 0.5.h),
                  Text(
                    'Due: ${_formatTaskDate(dueDate)}',
                    style: AppTheme.lightTheme.textTheme.bodySmall?.copyWith(
                      color: isOverdue
                          ? Colors.red
                          : isDueSoon
                              ? Colors.orange
                              : AppTheme
                                  .lightTheme.colorScheme.onSurfaceVariant,
                    ),
                  ),
                ],
              ],
            ),
          ),
          if (isOverdue)
            CustomIconWidget(
              iconName: 'warning',
              color: Colors.red,
              size: 20,
            )
          else if (isDueSoon)
            CustomIconWidget(
              iconName: 'schedule',
              color: Colors.orange,
              size: 20,
            ),
        ],
      ),
    );
  }

  DateTime? _parseTaskDate(dynamic date) {
    if (date == null) return null;

    try {
      if (date is DateTime) {
        return date;
      } else if (date is String) {
        return DateTime.parse(date);
      }
    } catch (e) {
      // Handle parsing error
    }
    return null;
  }

  String _formatTaskDate(DateTime date) {
    final now = DateTime.now();
    final difference = date.difference(now).inDays;

    if (difference == 0) return 'Today';
    if (difference == 1) return 'Tomorrow';
    if (difference == -1) return 'Yesterday';
    if (difference < 0) return '${-difference} days ago';

    return '${date.month}/${date.day}/${date.year}';
  }

  Color _getStatusColor(dynamic status) {
    if (status is String) {
      switch (status) {
        case 'To Do':
          return Colors.grey;
        case 'In Progress':
          return Colors.orange;
        case 'Done':
          return AppTheme.success;
        default:
          return Colors.grey;
      }
    }
    return Colors.grey;
  }
}
