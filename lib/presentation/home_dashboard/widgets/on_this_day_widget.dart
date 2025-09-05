import 'package:flutter/material.dart';
import 'package:sizer/sizer.dart';

import '../../../core/app_export.dart';

class OnThisDayWidget extends StatelessWidget {
  final Map<String, dynamic>? memory;

  const OnThisDayWidget({
    super.key,
    this.memory,
  });

  @override
  Widget build(BuildContext context) {
    if (memory == null) {
      return const SizedBox.shrink();
    }

    return Container(
      width: double.infinity,
      padding: EdgeInsets.all(4.w),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [
            AppTheme.primary.withValues(alpha: 0.1),
            AppTheme.primary.withValues(alpha: 0.05),
          ],
        ),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(
          color: AppTheme.primary.withValues(alpha: 0.2),
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                padding: EdgeInsets.all(2.w),
                decoration: BoxDecoration(
                  color: AppTheme.primary.withValues(alpha: 0.2),
                  borderRadius: BorderRadius.circular(8),
                ),
                child: CustomIconWidget(
                  iconName: 'history',
                  color: AppTheme.primary,
                  size: 20,
                ),
              ),
              SizedBox(width: 3.w),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'On This Day',
                      style:
                          AppTheme.lightTheme.textTheme.titleMedium?.copyWith(
                        fontWeight: FontWeight.w600,
                        color: AppTheme.primary,
                      ),
                    ),
                    Text(
                      _getYearsAgo(),
                      style: AppTheme.lightTheme.textTheme.bodySmall?.copyWith(
                        color: AppTheme.lightTheme.colorScheme.onSurfaceVariant,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
          SizedBox(height: 2.h),
          if (memory!['type'] == 'photo') ...[
            _buildPhotoMemory(),
          ] else if (memory!['type'] == 'milestone') ...[
            _buildMilestoneMemory(),
          ] else if (memory!['type'] == 'message') ...[
            _buildMessageMemory(),
          ],
        ],
      ),
    );
  }

  Widget _buildPhotoMemory() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        if (memory!['imageUrl'] != null)
          Container(
            width: double.infinity,
            height: 25.h,
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(8),
              color: AppTheme.lightTheme.colorScheme.surfaceContainerHighest,
            ),
            child: ClipRRect(
              borderRadius: BorderRadius.circular(8),
              child: CustomImageWidget(
                imageUrl: memory!['imageUrl'] as String,
                width: double.infinity,
                height: double.infinity,
                fit: BoxFit.cover,
              ),
            ),
          ),
        SizedBox(height: 1.h),
        if (memory!['caption'] != null)
          Text(
            memory!['caption'] as String,
            style: AppTheme.lightTheme.textTheme.bodyMedium?.copyWith(
              color: AppTheme.lightTheme.colorScheme.onSurface,
            ),
          ),
      ],
    );
  }

  Widget _buildMilestoneMemory() {
    return Container(
      width: double.infinity,
      padding: EdgeInsets.all(3.w),
      decoration: BoxDecoration(
        color: AppTheme.lightTheme.colorScheme.surface.withValues(alpha: 0.8),
        borderRadius: BorderRadius.circular(8),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              CustomIconWidget(
                iconName: _getMilestoneIcon(),
                color: AppTheme.primary,
                size: 24,
              ),
              SizedBox(width: 2.w),
              Expanded(
                child: Text(
                  memory!['title'] as String? ?? 'Milestone',
                  style: AppTheme.lightTheme.textTheme.titleSmall?.copyWith(
                    fontWeight: FontWeight.w600,
                    color: AppTheme.lightTheme.colorScheme.onSurface,
                  ),
                ),
              ),
            ],
          ),
          if (memory!['description'] != null) ...[
            SizedBox(height: 1.h),
            Text(
              memory!['description'] as String,
              style: AppTheme.lightTheme.textTheme.bodyMedium?.copyWith(
                color: AppTheme.lightTheme.colorScheme.onSurfaceVariant,
              ),
            ),
          ],
        ],
      ),
    );
  }

  Widget _buildMessageMemory() {
    return Container(
      width: double.infinity,
      padding: EdgeInsets.all(3.w),
      decoration: BoxDecoration(
        color: AppTheme.lightTheme.colorScheme.surface.withValues(alpha: 0.8),
        borderRadius: BorderRadius.circular(8),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              CircleAvatar(
                radius: 16,
                backgroundColor:
                    AppTheme.lightTheme.colorScheme.primaryContainer,
                child: CustomIconWidget(
                  iconName: 'person',
                  color: AppTheme.primary,
                  size: 16,
                ),
              ),
              SizedBox(width: 2.w),
              Expanded(
                child: Text(
                  memory!['sender'] as String? ?? 'Unknown',
                  style: AppTheme.lightTheme.textTheme.labelMedium?.copyWith(
                    fontWeight: FontWeight.w500,
                    color: AppTheme.lightTheme.colorScheme.onSurface,
                  ),
                ),
              ),
            ],
          ),
          SizedBox(height: 1.h),
          Container(
            width: double.infinity,
            padding: EdgeInsets.all(3.w),
            decoration: BoxDecoration(
              color: AppTheme.primary.withValues(alpha: 0.1),
              borderRadius: BorderRadius.circular(8),
            ),
            child: Text(
              memory!['content'] as String? ?? '',
              style: AppTheme.lightTheme.textTheme.bodyMedium?.copyWith(
                color: AppTheme.lightTheme.colorScheme.onSurface,
                fontStyle: FontStyle.italic,
              ),
            ),
          ),
        ],
      ),
    );
  }

  String _getYearsAgo() {
    if (memory!['date'] == null) return '';

    try {
      DateTime memoryDate;
      if (memory!['date'] is DateTime) {
        memoryDate = memory!['date'] as DateTime;
      } else if (memory!['date'] is String) {
        memoryDate = DateTime.parse(memory!['date'] as String);
      } else {
        return '';
      }

      final now = DateTime.now();
      final years = now.year - memoryDate.year;

      if (years == 1) {
        return '1 year ago';
      } else if (years > 1) {
        return '$years years ago';
      } else {
        return 'This year';
      }
    } catch (e) {
      return '';
    }
  }

  String _getMilestoneIcon() {
    final milestoneType = memory!['milestoneType'] as String?;
    switch (milestoneType?.toLowerCase()) {
      case 'first_date':
        return 'favorite';
      case 'first_message':
        return 'chat';
      case 'anniversary':
        return 'cake';
      case 'first_photo':
        return 'photo_camera';
      default:
        return 'star';
    }
  }
}
