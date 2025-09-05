import 'package:flutter/material.dart';
import 'package:sizer/sizer.dart';

import '../../../core/app_export.dart';
import './task_card_widget.dart';

class KanbanColumnWidget extends StatelessWidget {
  final String title;
  final List<Map<String, dynamic>> tasks;
  final Color headerColor;
  final Function(Map<String, dynamic>) onTaskTap;
  final Function(Map<String, dynamic>) onTaskLongPress;
  final Function(Map<String, dynamic>, String) onTaskMoved;
  final String columnId;

  const KanbanColumnWidget({
    super.key,
    required this.title,
    required this.tasks,
    required this.headerColor,
    required this.onTaskTap,
    required this.onTaskLongPress,
    required this.onTaskMoved,
    required this.columnId,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 75.w,
      margin: EdgeInsets.only(right: 4.w),
      decoration: BoxDecoration(
        color: AppTheme.lightTheme.colorScheme.surface,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(
          color: AppTheme.lightTheme.colorScheme.outline.withValues(alpha: 0.1),
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _buildHeader(),
          Expanded(
            child: DragTarget<Map<String, dynamic>>(
              onAcceptWithDetails: (details) {
                onTaskMoved(details.data, columnId);
              },
              builder: (context, candidateData, rejectedData) {
                return Container(
                  padding: EdgeInsets.symmetric(horizontal: 3.w),
                  decoration: BoxDecoration(
                    color: candidateData.isNotEmpty
                        ? headerColor.withValues(alpha: 0.1)
                        : Colors.transparent,
                    borderRadius: const BorderRadius.only(
                      bottomLeft: Radius.circular(16),
                      bottomRight: Radius.circular(16),
                    ),
                  ),
                  child: tasks.isEmpty
                      ? _buildEmptyState()
                      : ListView.builder(
                          padding: EdgeInsets.only(top: 2.h, bottom: 2.h),
                          itemCount: tasks.length,
                          itemBuilder: (context, index) {
                            final task = tasks[index];
                            return Draggable<Map<String, dynamic>>(
                              data: task,
                              feedback: Material(
                                elevation: 8,
                                borderRadius: BorderRadius.circular(12),
                                child: Container(
                                  width: 70.w,
                                  child: TaskCardWidget(
                                    task: task,
                                  ),
                                ),
                              ),
                              childWhenDragging: Opacity(
                                opacity: 0.5,
                                child: TaskCardWidget(
                                  task: task,
                                  onTap: () => onTaskTap(task),
                                  onLongPress: () => onTaskLongPress(task),
                                ),
                              ),
                              child: TaskCardWidget(
                                task: task,
                                onTap: () => onTaskTap(task),
                                onLongPress: () => onTaskLongPress(task),
                              ),
                            );
                          },
                        ),
                );
              },
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildHeader() {
    return Container(
      padding: EdgeInsets.all(4.w),
      decoration: BoxDecoration(
        color: headerColor.withValues(alpha: 0.1),
        borderRadius: const BorderRadius.only(
          topLeft: Radius.circular(16),
          topRight: Radius.circular(16),
        ),
      ),
      child: Row(
        children: [
          Container(
            width: 1.w,
            height: 4.h,
            decoration: BoxDecoration(
              color: headerColor,
              borderRadius: BorderRadius.circular(2),
            ),
          ),
          SizedBox(width: 3.w),
          Expanded(
            child: Text(
              title,
              style: AppTheme.lightTheme.textTheme.titleMedium?.copyWith(
                fontWeight: FontWeight.w600,
                color: AppTheme.lightTheme.colorScheme.onSurface,
              ),
            ),
          ),
          Container(
            padding: EdgeInsets.symmetric(horizontal: 2.w, vertical: 0.5.h),
            decoration: BoxDecoration(
              color: headerColor,
              borderRadius: BorderRadius.circular(12),
            ),
            child: Text(
              '${tasks.length}',
              style: AppTheme.lightTheme.textTheme.bodySmall?.copyWith(
                color: Colors.white,
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildEmptyState() {
    return Center(
      child: Padding(
        padding: EdgeInsets.all(6.w),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            CustomIconWidget(
              iconName: 'add_task',
              size: 12.w,
              color: AppTheme.lightTheme.colorScheme.onSurfaceVariant
                  .withValues(alpha: 0.5),
            ),
            SizedBox(height: 2.h),
            Text(
              columnId == 'todo'
                  ? 'No tasks yet\nDrag tasks here or create new ones'
                  : columnId == 'inprogress'
                      ? 'No tasks in progress\nDrag tasks from To Do'
                      : 'No completed tasks\nDrag finished tasks here',
              textAlign: TextAlign.center,
              style: AppTheme.lightTheme.textTheme.bodySmall?.copyWith(
                color: AppTheme.lightTheme.colorScheme.onSurfaceVariant
                    .withValues(alpha: 0.7),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
