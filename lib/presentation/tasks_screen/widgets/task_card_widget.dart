import 'package:flutter/material.dart';
import 'package:sizer/sizer.dart';

import '../../../core/app_export.dart';

class TaskCardWidget extends StatelessWidget {
  final Map<String, dynamic> task;
  final VoidCallback? onTap;
  final VoidCallback? onLongPress;

  const TaskCardWidget({
    super.key,
    required this.task,
    this.onTap,
    this.onLongPress,
  });

  @override
  Widget build(BuildContext context) {
    final bool isOverdue = _isOverdue();
    final String priority = (task['priority'] as String?) ?? 'medium';

    return GestureDetector(
      onTap: onTap,
      onLongPress: onLongPress,
      child: Container(
        margin: EdgeInsets.only(bottom: 2.h),
        padding: EdgeInsets.all(3.w),
        decoration: BoxDecoration(
          color: AppTheme.lightTheme.colorScheme.surface,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(
            color: isOverdue
                ? Colors.red.shade300
                : AppTheme.lightTheme.colorScheme.outline
                    .withValues(alpha: 0.2),
            width: isOverdue ? 2 : 1,
          ),
          boxShadow: [
            BoxShadow(
              color: AppTheme.shadowLight,
              blurRadius: 4,
              offset: const Offset(0, 2),
            ),
          ],
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Expanded(
                  child: Text(
                    task['title'] as String? ?? 'Untitled Task',
                    style: AppTheme.lightTheme.textTheme.titleMedium?.copyWith(
                      color: isOverdue
                          ? Colors.red.shade700
                          : AppTheme.lightTheme.colorScheme.onSurface,
                      fontWeight: FontWeight.w600,
                    ),
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
                _buildPriorityIndicator(priority),
              ],
            ),
            if (task['description'] != null &&
                (task['description'] as String).isNotEmpty) ...[
              SizedBox(height: 1.h),
              Text(
                task['description'] as String,
                style: AppTheme.lightTheme.textTheme.bodySmall?.copyWith(
                  color: AppTheme.lightTheme.colorScheme.onSurfaceVariant,
                ),
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
              ),
            ],
            SizedBox(height: 2.h),
            Row(
              children: [
                if (task['dueDate'] != null) ...[
                  CustomIconWidget(
                    iconName: 'schedule',
                    size: 16,
                    color: isOverdue
                        ? Colors.red.shade600
                        : AppTheme.lightTheme.colorScheme.onSurfaceVariant,
                  ),
                  SizedBox(width: 1.w),
                  Text(
                    _formatDueDate(task['dueDate'] as DateTime),
                    style: AppTheme.lightTheme.textTheme.bodySmall?.copyWith(
                      color: isOverdue
                          ? Colors.red.shade600
                          : AppTheme.lightTheme.colorScheme.onSurfaceVariant,
                      fontWeight: isOverdue ? FontWeight.w600 : FontWeight.w400,
                    ),
                  ),
                ],
                const Spacer(),
                _buildAssigneeAvatars(),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildPriorityIndicator(String priority) {
    Color priorityColor;
    switch (priority.toLowerCase()) {
      case 'high':
        priorityColor = Colors.red.shade500;
        break;
      case 'medium':
        priorityColor = AppTheme.warning;
        break;
      case 'low':
        priorityColor = AppTheme.success;
        break;
      default:
        priorityColor = AppTheme.lightTheme.colorScheme.onSurfaceVariant;
    }

    return Container(
      width: 3.w,
      height: 3.w,
      decoration: BoxDecoration(
        color: priorityColor,
        shape: BoxShape.circle,
      ),
    );
  }

  Widget _buildAssigneeAvatars() {
    final List<dynamic> assignees = (task['assignees'] as List<dynamic>?) ?? [];

    if (assignees.isEmpty) return const SizedBox.shrink();

    return Row(
      mainAxisSize: MainAxisSize.min,
      children: assignees.take(2).map<Widget>((assignee) {
        final Map<String, dynamic> assigneeData =
            assignee as Map<String, dynamic>;
        return Container(
          margin: EdgeInsets.only(left: 1.w),
          child: CircleAvatar(
            radius: 2.5.w,
            backgroundColor: AppTheme.lightTheme.colorScheme.primaryContainer,
            child: assigneeData['avatar'] != null
                ? ClipOval(
                    child: CustomImageWidget(
                      imageUrl: assigneeData['avatar'] as String,
                      width: 5.w,
                      height: 5.w,
                      fit: BoxFit.cover,
                    ),
                  )
                : Text(
                    (assigneeData['name'] as String? ?? 'U')[0].toUpperCase(),
                    style: AppTheme.lightTheme.textTheme.bodySmall?.copyWith(
                      color: AppTheme.lightTheme.colorScheme.onPrimaryContainer,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
          ),
        );
      }).toList(),
    );
  }

  bool _isOverdue() {
    if (task['dueDate'] == null) return false;
    final DateTime dueDate = task['dueDate'] as DateTime;
    return DateTime.now().isAfter(dueDate) && task['status'] != 'done';
  }

  String _formatDueDate(DateTime dueDate) {
    final DateTime now = DateTime.now();
    final Duration difference = dueDate.difference(now);

    if (difference.inDays == 0) {
      return 'Today';
    } else if (difference.inDays == 1) {
      return 'Tomorrow';
    } else if (difference.inDays == -1) {
      return 'Yesterday';
    } else if (difference.inDays > 1) {
      return '${difference.inDays} days';
    } else {
      return '${difference.inDays.abs()} days ago';
    }
  }
}
