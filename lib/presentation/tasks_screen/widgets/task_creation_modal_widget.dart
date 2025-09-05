import 'package:flutter/material.dart';
import 'package:sizer/sizer.dart';

import '../../../core/app_export.dart';

class TaskCreationModalWidget extends StatefulWidget {
  final Function(Map<String, dynamic>) onTaskCreated;
  final Map<String, dynamic>? editingTask;

  const TaskCreationModalWidget({
    super.key,
    required this.onTaskCreated,
    this.editingTask,
  });

  @override
  State<TaskCreationModalWidget> createState() =>
      _TaskCreationModalWidgetState();
}

class _TaskCreationModalWidgetState extends State<TaskCreationModalWidget> {
  final TextEditingController _titleController = TextEditingController();
  final TextEditingController _descriptionController = TextEditingController();
  DateTime? _selectedDueDate;
  String _selectedPriority = 'medium';
  List<String> _selectedAssignees = [];

  final List<Map<String, dynamic>> _availableAssignees = [
    {
      'id': 'user1',
      'name': 'You',
      'avatar':
          'https://cdn.pixabay.com/photo/2015/03/04/22/35/avatar-659652_640.png',
    },
    {
      'id': 'user2',
      'name': 'Partner',
      'avatar':
          'https://cdn.pixabay.com/photo/2015/03/04/22/35/avatar-659652_640.png',
    },
  ];

  @override
  void initState() {
    super.initState();
    if (widget.editingTask != null) {
      _initializeEditingData();
    } else {
      _selectedAssignees = ['user1']; // Default to current user
    }
  }

  void _initializeEditingData() {
    final task = widget.editingTask!;
    _titleController.text = task['title'] as String? ?? '';
    _descriptionController.text = task['description'] as String? ?? '';
    _selectedDueDate = task['dueDate'] as DateTime?;
    _selectedPriority = task['priority'] as String? ?? 'medium';

    final List<dynamic> assignees = task['assignees'] as List<dynamic>? ?? [];
    _selectedAssignees = assignees
        .map((assignee) => (assignee as Map<String, dynamic>)['id'] as String)
        .toList();
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      height: 85.h,
      decoration: BoxDecoration(
        color: AppTheme.lightTheme.colorScheme.surface,
        borderRadius: const BorderRadius.only(
          topLeft: Radius.circular(24),
          topRight: Radius.circular(24),
        ),
      ),
      child: Column(
        children: [
          _buildHeader(),
          Expanded(
            child: SingleChildScrollView(
              padding: EdgeInsets.all(6.w),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  _buildTitleField(),
                  SizedBox(height: 4.h),
                  _buildDescriptionField(),
                  SizedBox(height: 4.h),
                  _buildDueDateSection(),
                  SizedBox(height: 4.h),
                  _buildPrioritySection(),
                  SizedBox(height: 4.h),
                  _buildAssigneeSection(),
                  SizedBox(height: 6.h),
                  _buildActionButtons(),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildHeader() {
    return Container(
      padding: EdgeInsets.all(6.w),
      decoration: BoxDecoration(
        color: AppTheme.lightTheme.colorScheme.surface,
        borderRadius: const BorderRadius.only(
          topLeft: Radius.circular(24),
          topRight: Radius.circular(24),
        ),
        boxShadow: [
          BoxShadow(
            color: AppTheme.shadowLight,
            blurRadius: 4,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Row(
        children: [
          GestureDetector(
            onTap: () => Navigator.pop(context),
            child: CustomIconWidget(
              iconName: 'close',
              size: 6.w,
              color: AppTheme.lightTheme.colorScheme.onSurface,
            ),
          ),
          SizedBox(width: 4.w),
          Expanded(
            child: Text(
              widget.editingTask != null ? 'Edit Task' : 'Create New Task',
              style: AppTheme.lightTheme.textTheme.titleLarge?.copyWith(
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildTitleField() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Task Title *',
          style: AppTheme.lightTheme.textTheme.titleSmall?.copyWith(
            fontWeight: FontWeight.w600,
          ),
        ),
        SizedBox(height: 1.h),
        TextFormField(
          controller: _titleController,
          decoration: const InputDecoration(
            hintText: 'Enter task title',
          ),
          maxLines: 1,
        ),
      ],
    );
  }

  Widget _buildDescriptionField() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Description',
          style: AppTheme.lightTheme.textTheme.titleSmall?.copyWith(
            fontWeight: FontWeight.w600,
          ),
        ),
        SizedBox(height: 1.h),
        TextFormField(
          controller: _descriptionController,
          decoration: const InputDecoration(
            hintText: 'Add task description (optional)',
          ),
          maxLines: 3,
        ),
      ],
    );
  }

  Widget _buildDueDateSection() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Due Date',
          style: AppTheme.lightTheme.textTheme.titleSmall?.copyWith(
            fontWeight: FontWeight.w600,
          ),
        ),
        SizedBox(height: 1.h),
        GestureDetector(
          onTap: _selectDueDate,
          child: Container(
            padding: EdgeInsets.all(4.w),
            decoration: BoxDecoration(
              color: AppTheme.lightTheme.inputDecorationTheme.fillColor,
              borderRadius: BorderRadius.circular(8),
              border: Border.all(
                color: AppTheme.lightTheme.colorScheme.outline
                    .withValues(alpha: 0.3),
              ),
            ),
            child: Row(
              children: [
                CustomIconWidget(
                  iconName: 'calendar_today',
                  size: 5.w,
                  color: AppTheme.lightTheme.colorScheme.onSurfaceVariant,
                ),
                SizedBox(width: 3.w),
                Expanded(
                  child: Text(
                    _selectedDueDate != null
                        ? '${_selectedDueDate!.day}/${_selectedDueDate!.month}/${_selectedDueDate!.year}'
                        : 'Select due date',
                    style: AppTheme.lightTheme.textTheme.bodyMedium?.copyWith(
                      color: _selectedDueDate != null
                          ? AppTheme.lightTheme.colorScheme.onSurface
                          : AppTheme.lightTheme.colorScheme.onSurfaceVariant,
                    ),
                  ),
                ),
                if (_selectedDueDate != null)
                  GestureDetector(
                    onTap: () => setState(() => _selectedDueDate = null),
                    child: CustomIconWidget(
                      iconName: 'clear',
                      size: 5.w,
                      color: AppTheme.lightTheme.colorScheme.onSurfaceVariant,
                    ),
                  ),
              ],
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildPrioritySection() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Priority',
          style: AppTheme.lightTheme.textTheme.titleSmall?.copyWith(
            fontWeight: FontWeight.w600,
          ),
        ),
        SizedBox(height: 1.h),
        Row(
          children: ['low', 'medium', 'high'].map((priority) {
            final bool isSelected = _selectedPriority == priority;
            Color priorityColor;
            switch (priority) {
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
                priorityColor =
                    AppTheme.lightTheme.colorScheme.onSurfaceVariant;
            }

            return Expanded(
              child: GestureDetector(
                onTap: () => setState(() => _selectedPriority = priority),
                child: Container(
                  margin: EdgeInsets.only(right: priority != 'high' ? 2.w : 0),
                  padding: EdgeInsets.symmetric(vertical: 2.h),
                  decoration: BoxDecoration(
                    color: isSelected
                        ? priorityColor.withValues(alpha: 0.1)
                        : Colors.transparent,
                    borderRadius: BorderRadius.circular(8),
                    border: Border.all(
                      color: isSelected
                          ? priorityColor
                          : AppTheme.lightTheme.colorScheme.outline
                              .withValues(alpha: 0.3),
                      width: isSelected ? 2 : 1,
                    ),
                  ),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Container(
                        width: 3.w,
                        height: 3.w,
                        decoration: BoxDecoration(
                          color: priorityColor,
                          shape: BoxShape.circle,
                        ),
                      ),
                      SizedBox(width: 2.w),
                      Text(
                        priority.toUpperCase(),
                        style:
                            AppTheme.lightTheme.textTheme.bodySmall?.copyWith(
                          fontWeight: FontWeight.w600,
                          color: isSelected
                              ? priorityColor
                              : AppTheme
                                  .lightTheme.colorScheme.onSurfaceVariant,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            );
          }).toList(),
        ),
      ],
    );
  }

  Widget _buildAssigneeSection() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Assign To',
          style: AppTheme.lightTheme.textTheme.titleSmall?.copyWith(
            fontWeight: FontWeight.w600,
          ),
        ),
        SizedBox(height: 1.h),
        Column(
          children: _availableAssignees.map((assignee) {
            final bool isSelected = _selectedAssignees.contains(assignee['id']);
            return GestureDetector(
              onTap: () => _toggleAssignee(assignee['id'] as String),
              child: Container(
                margin: EdgeInsets.only(bottom: 2.h),
                padding: EdgeInsets.all(3.w),
                decoration: BoxDecoration(
                  color: isSelected
                      ? AppTheme.lightTheme.colorScheme.primaryContainer
                          .withValues(alpha: 0.3)
                      : Colors.transparent,
                  borderRadius: BorderRadius.circular(8),
                  border: Border.all(
                    color: isSelected
                        ? AppTheme.lightTheme.colorScheme.primary
                        : AppTheme.lightTheme.colorScheme.outline
                            .withValues(alpha: 0.3),
                    width: isSelected ? 2 : 1,
                  ),
                ),
                child: Row(
                  children: [
                    CircleAvatar(
                      radius: 4.w,
                      backgroundColor:
                          AppTheme.lightTheme.colorScheme.primaryContainer,
                      child: ClipOval(
                        child: CustomImageWidget(
                          imageUrl: assignee['avatar'] as String,
                          width: 8.w,
                          height: 8.w,
                          fit: BoxFit.cover,
                        ),
                      ),
                    ),
                    SizedBox(width: 3.w),
                    Expanded(
                      child: Text(
                        assignee['name'] as String,
                        style:
                            AppTheme.lightTheme.textTheme.bodyMedium?.copyWith(
                          fontWeight:
                              isSelected ? FontWeight.w600 : FontWeight.w400,
                          color: isSelected
                              ? AppTheme.lightTheme.colorScheme.primary
                              : AppTheme.lightTheme.colorScheme.onSurface,
                        ),
                      ),
                    ),
                    if (isSelected)
                      CustomIconWidget(
                        iconName: 'check_circle',
                        size: 5.w,
                        color: AppTheme.lightTheme.colorScheme.primary,
                      ),
                  ],
                ),
              ),
            );
          }).toList(),
        ),
      ],
    );
  }

  Widget _buildActionButtons() {
    return Row(
      children: [
        Expanded(
          child: OutlinedButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Cancel'),
          ),
        ),
        SizedBox(width: 4.w),
        Expanded(
          child: ElevatedButton(
            onPressed: _canCreateTask() ? _createTask : null,
            child: Text(
                widget.editingTask != null ? 'Update Task' : 'Create Task'),
          ),
        ),
      ],
    );
  }

  bool _canCreateTask() {
    return _titleController.text.trim().isNotEmpty &&
        _selectedAssignees.isNotEmpty;
  }

  void _toggleAssignee(String assigneeId) {
    setState(() {
      if (_selectedAssignees.contains(assigneeId)) {
        _selectedAssignees.remove(assigneeId);
      } else {
        _selectedAssignees.add(assigneeId);
      }
    });
  }

  Future<void> _selectDueDate() async {
    final DateTime? picked = await showDatePicker(
      context: context,
      initialDate:
          _selectedDueDate ?? DateTime.now().add(const Duration(days: 1)),
      firstDate: DateTime.now(),
      lastDate: DateTime.now().add(const Duration(days: 365)),
    );

    if (picked != null) {
      setState(() => _selectedDueDate = picked);
    }
  }

  void _createTask() {
    final List<Map<String, dynamic>> assignees = _selectedAssignees
        .map((id) =>
            _availableAssignees.firstWhere((assignee) => assignee['id'] == id))
        .toList();

    final Map<String, dynamic> taskData = {
      'id': widget.editingTask?['id'] ??
          DateTime.now().millisecondsSinceEpoch.toString(),
      'title': _titleController.text.trim(),
      'description': _descriptionController.text.trim(),
      'dueDate': _selectedDueDate,
      'priority': _selectedPriority,
      'assignees': assignees,
      'status': widget.editingTask?['status'] ?? 'todo',
      'createdAt': widget.editingTask?['createdAt'] ?? DateTime.now(),
      'updatedAt': DateTime.now(),
    };

    widget.onTaskCreated(taskData);
    Navigator.pop(context);
  }

  @override
  void dispose() {
    _titleController.dispose();
    _descriptionController.dispose();
    super.dispose();
  }
}
