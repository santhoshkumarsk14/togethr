import 'package:flutter/material.dart';
import 'package:sizer/sizer.dart';

import '../../../core/app_export.dart';

class MoodCheckinWidget extends StatefulWidget {
  final bool hasCheckedInToday;
  final Function(String mood, String? note) onMoodSubmit;

  const MoodCheckinWidget({
    super.key,
    required this.hasCheckedInToday,
    required this.onMoodSubmit,
  });

  @override
  State<MoodCheckinWidget> createState() => _MoodCheckinWidgetState();
}

class _MoodCheckinWidgetState extends State<MoodCheckinWidget> {
  String? selectedMood;
  final TextEditingController _noteController = TextEditingController();
  bool showNoteField = false;

  final List<Map<String, String>> moods = [
    {'emoji': '😍', 'label': 'Amazing'},
    {'emoji': '😊', 'label': 'Happy'},
    {'emoji': '😌', 'label': 'Content'},
    {'emoji': '😐', 'label': 'Neutral'},
    {'emoji': '😔', 'label': 'Sad'},
    {'emoji': '😢', 'label': 'Upset'},
  ];

  @override
  void dispose() {
    _noteController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    if (widget.hasCheckedInToday) {
      return _buildCompletedState();
    }

    return Container(
      width: double.infinity,
      padding: EdgeInsets.all(4.w),
      decoration: BoxDecoration(
        color: AppTheme.primary.withValues(alpha: 0.05),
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
              CustomIconWidget(
                iconName: 'mood',
                color: AppTheme.primary,
                size: 24,
              ),
              SizedBox(width: 2.w),
              Text(
                'How are you feeling today?',
                style: AppTheme.lightTheme.textTheme.titleMedium?.copyWith(
                  fontWeight: FontWeight.w600,
                  color: AppTheme.lightTheme.colorScheme.onSurface,
                ),
              ),
            ],
          ),
          SizedBox(height: 2.h),
          Wrap(
            spacing: 3.w,
            runSpacing: 1.h,
            children: moods.map((mood) => _buildMoodOption(mood)).toList(),
          ),
          if (showNoteField) ...[
            SizedBox(height: 2.h),
            TextField(
              controller: _noteController,
              maxLength: 200,
              maxLines: 3,
              decoration: InputDecoration(
                hintText: 'Add a note about your mood (optional)',
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(8),
                ),
                contentPadding: EdgeInsets.all(3.w),
              ),
              style: AppTheme.lightTheme.textTheme.bodyMedium,
            ),
          ],
          if (selectedMood != null) ...[
            SizedBox(height: 2.h),
            Row(
              children: [
                if (!showNoteField)
                  TextButton(
                    onPressed: () {
                      setState(() {
                        showNoteField = true;
                      });
                    },
                    child: Text(
                      'Add Note',
                      style:
                          AppTheme.lightTheme.textTheme.labelMedium?.copyWith(
                        color: AppTheme.primary,
                      ),
                    ),
                  ),
                const Spacer(),
                ElevatedButton(
                  onPressed: _submitMood,
                  child: Text('Submit'),
                ),
              ],
            ),
          ],
        ],
      ),
    );
  }

  Widget _buildCompletedState() {
    return Container(
      width: double.infinity,
      padding: EdgeInsets.all(4.w),
      decoration: BoxDecoration(
        color: AppTheme.success.withValues(alpha: 0.1),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(
          color: AppTheme.success.withValues(alpha: 0.3),
        ),
      ),
      child: Row(
        children: [
          CustomIconWidget(
            iconName: 'check_circle',
            color: AppTheme.success,
            size: 24,
          ),
          SizedBox(width: 3.w),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Mood checked in for today',
                  style: AppTheme.lightTheme.textTheme.titleSmall?.copyWith(
                    fontWeight: FontWeight.w600,
                    color: AppTheme.lightTheme.colorScheme.onSurface,
                  ),
                ),
                Text(
                  'Thanks for sharing how you\'re feeling!',
                  style: AppTheme.lightTheme.textTheme.bodySmall?.copyWith(
                    color: AppTheme.lightTheme.colorScheme.onSurfaceVariant,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildMoodOption(Map<String, String> mood) {
    final isSelected = selectedMood == mood['label'];

    return GestureDetector(
      onTap: () {
        setState(() {
          selectedMood = mood['label'];
        });
      },
      child: Container(
        padding: EdgeInsets.symmetric(horizontal: 3.w, vertical: 1.h),
        decoration: BoxDecoration(
          color: isSelected
              ? AppTheme.primary.withValues(alpha: 0.2)
              : AppTheme.lightTheme.colorScheme.surface,
          borderRadius: BorderRadius.circular(20),
          border: Border.all(
            color: isSelected
                ? AppTheme.primary
                : AppTheme.lightTheme.colorScheme.outline
                    .withValues(alpha: 0.3),
            width: isSelected ? 2 : 1,
          ),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              mood['emoji']!,
              style: const TextStyle(fontSize: 20),
            ),
            SizedBox(width: 1.w),
            Text(
              mood['label']!,
              style: AppTheme.lightTheme.textTheme.labelMedium?.copyWith(
                color: isSelected
                    ? AppTheme.primary
                    : AppTheme.lightTheme.colorScheme.onSurface,
                fontWeight: isSelected ? FontWeight.w600 : FontWeight.w400,
              ),
            ),
          ],
        ),
      ),
    );
  }

  void _submitMood() {
    if (selectedMood != null) {
      widget.onMoodSubmit(
        selectedMood!,
        _noteController.text.trim().isEmpty
            ? null
            : _noteController.text.trim(),
      );
    }
  }
}
