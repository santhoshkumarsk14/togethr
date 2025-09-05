import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:sizer/sizer.dart';

import '../../core/app_export.dart';
import './widgets/kanban_column_widget.dart';
import './widgets/task_context_menu_widget.dart';
import './widgets/task_creation_modal_widget.dart';
import './widgets/task_filter_widget.dart';
import './widgets/task_search_widget.dart';

class TasksScreen extends StatefulWidget {
  const TasksScreen({super.key});

  @override
  State<TasksScreen> createState() => _TasksScreenState();
}

class _TasksScreenState extends State<TasksScreen>
    with TickerProviderStateMixin {
  int _currentIndex = 2; // Tasks tab active
  String _selectedFilter = 'all';
  bool _isSearching = false;
  String _searchQuery = '';
  Map<String, dynamic>? _selectedTask;
  bool _showContextMenu = false;
  late AnimationController _celebrationController;

  // Mock task data
  final List<Map<String, dynamic>> _allTasks = [
    {
      'id': '1',
      'title': 'Plan Anniversary Dinner',
      'description':
          'Research restaurants and make reservations for our 2-year anniversary celebration',
      'dueDate': DateTime.now().add(const Duration(days: 3)),
      'priority': 'high',
      'status': 'todo',
      'assignees': [
        {
          'id': 'user1',
          'name': 'You',
          'avatar':
              'https://cdn.pixabay.com/photo/2015/03/04/22/35/avatar-659652_640.png',
        }
      ],
      'createdAt': DateTime.now().subtract(const Duration(days: 2)),
      'updatedAt': DateTime.now().subtract(const Duration(days: 1)),
    },
    {
      'id': '2',
      'title': 'Book Weekend Getaway',
      'description':
          'Find and book a cozy cabin for our weekend retreat next month',
      'dueDate': DateTime.now().add(const Duration(days: 7)),
      'priority': 'medium',
      'status': 'inprogress',
      'assignees': [
        {
          'id': 'user2',
          'name': 'Partner',
          'avatar':
              'https://cdn.pixabay.com/photo/2015/03/04/22/35/avatar-659652_640.png',
        }
      ],
      'createdAt': DateTime.now().subtract(const Duration(days: 5)),
      'updatedAt': DateTime.now().subtract(const Duration(hours: 6)),
    },
    {
      'id': '3',
      'title': 'Create Photo Album',
      'description':
          'Organize and print photos from our recent vacation for a physical album',
      'dueDate': DateTime.now().subtract(const Duration(days: 1)),
      'priority': 'low',
      'status': 'todo',
      'assignees': [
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
        }
      ],
      'createdAt': DateTime.now().subtract(const Duration(days: 10)),
      'updatedAt': DateTime.now().subtract(const Duration(days: 3)),
    },
    {
      'id': '4',
      'title': 'Learn Cooking Together',
      'description':
          'Take online cooking classes and practice new recipes every weekend',
      'dueDate': DateTime.now().add(const Duration(days: 14)),
      'priority': 'medium',
      'status': 'done',
      'assignees': [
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
        }
      ],
      'createdAt': DateTime.now().subtract(const Duration(days: 30)),
      'updatedAt': DateTime.now().subtract(const Duration(days: 1)),
    },
    {
      'id': '5',
      'title': 'Plan Movie Marathon',
      'description':
          'Create a list of romantic movies for our monthly movie night tradition',
      'dueDate': DateTime.now().add(const Duration(days: 5)),
      'priority': 'low',
      'status': 'inprogress',
      'assignees': [
        {
          'id': 'user2',
          'name': 'Partner',
          'avatar':
              'https://cdn.pixabay.com/photo/2015/03/04/22/35/avatar-659652_640.png',
        }
      ],
      'createdAt': DateTime.now().subtract(const Duration(days: 7)),
      'updatedAt': DateTime.now().subtract(const Duration(hours: 12)),
    },
  ];

  @override
  void initState() {
    super.initState();
    _celebrationController = AnimationController(
      duration: const Duration(milliseconds: 1500),
      vsync: this,
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppTheme.lightTheme.scaffoldBackgroundColor,
      appBar: _buildAppBar(),
      body: _showContextMenu && _selectedTask != null
          ? Stack(
              children: [
                Column(
                  children: [
                    _isSearching
                        ? TaskSearchWidget(
                            onSearchChanged: (query) =>
                                setState(() => _searchQuery = query),
                            onClose: () => setState(() {
                              _isSearching = false;
                              _searchQuery = '';
                            }),
                          )
                        : TaskFilterWidget(
                            selectedFilter: _selectedFilter,
                            onFilterChanged: (filter) =>
                                setState(() => _selectedFilter = filter),
                            onSearchTap: () =>
                                setState(() => _isSearching = true),
                          ),
                    Expanded(
                      child: _buildKanbanBoard(),
                    ),
                  ],
                ),
                TaskContextMenuWidget(
                  task: _selectedTask!,
                  onEdit: () => _editTask(_selectedTask!),
                  onDelete: () => _deleteTask(_selectedTask!),
                  onDuplicate: () => _duplicateTask(_selectedTask!),
                  onChangeAssignee: () => _changeAssignee(_selectedTask!),
                  onClose: () => setState(() {
                    _showContextMenu = false;
                    _selectedTask = null;
                  }),
                ),
              ],
            )
          : Column(
              children: [
                _isSearching
                    ? TaskSearchWidget(
                        onSearchChanged: (query) =>
                            setState(() => _searchQuery = query),
                        onClose: () => setState(() {
                          _isSearching = false;
                          _searchQuery = '';
                        }),
                      )
                    : TaskFilterWidget(
                        selectedFilter: _selectedFilter,
                        onFilterChanged: (filter) =>
                            setState(() => _selectedFilter = filter),
                        onSearchTap: () => setState(() => _isSearching = true),
                      ),
                Expanded(
                  child: _buildKanbanBoard(),
                ),
              ],
            ),
      floatingActionButton: _buildFloatingActionButton(),
      bottomNavigationBar: _buildBottomNavigationBar(),
    );
  }

  PreferredSizeWidget _buildAppBar() {
    return AppBar(
      title: Text(
        'Tasks',
        style: AppTheme.lightTheme.textTheme.titleLarge?.copyWith(
          fontWeight: FontWeight.w600,
        ),
      ),
      actions: [
        IconButton(
          onPressed: _refreshTasks,
          icon: CustomIconWidget(
            iconName: 'refresh',
            size: 6.w,
            color: AppTheme.lightTheme.colorScheme.onSurface,
          ),
        ),
      ],
    );
  }

  Widget _buildKanbanBoard() {
    final filteredTasks = _getFilteredTasks();
    final todoTasks =
        filteredTasks.where((task) => task['status'] == 'todo').toList();
    final inProgressTasks =
        filteredTasks.where((task) => task['status'] == 'inprogress').toList();
    final doneTasks =
        filteredTasks.where((task) => task['status'] == 'done').toList();

    return RefreshIndicator(
      onRefresh: _refreshTasks,
      child: SingleChildScrollView(
        scrollDirection: Axis.horizontal,
        padding: EdgeInsets.all(4.w),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            KanbanColumnWidget(
              title: 'To Do',
              tasks: todoTasks,
              headerColor: AppTheme.lightTheme.colorScheme.primary,
              columnId: 'todo',
              onTaskTap: _viewTask,
              onTaskLongPress: _showTaskContextMenu,
              onTaskMoved: _moveTask,
            ),
            KanbanColumnWidget(
              title: 'In Progress',
              tasks: inProgressTasks,
              headerColor: AppTheme.warning,
              columnId: 'inprogress',
              onTaskTap: _viewTask,
              onTaskLongPress: _showTaskContextMenu,
              onTaskMoved: _moveTask,
            ),
            KanbanColumnWidget(
              title: 'Done',
              tasks: doneTasks,
              headerColor: AppTheme.success,
              columnId: 'done',
              onTaskTap: _viewTask,
              onTaskLongPress: _showTaskContextMenu,
              onTaskMoved: _moveTask,
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildFloatingActionButton() {
    return FloatingActionButton(
      onPressed: _createNewTask,
      child: CustomIconWidget(
        iconName: 'add',
        size: 6.w,
        color: Colors.white,
      ),
    );
  }

  Widget _buildBottomNavigationBar() {
    return BottomNavigationBar(
      currentIndex: _currentIndex,
      onTap: _onBottomNavTap,
      type: BottomNavigationBarType.fixed,
      items: [
        BottomNavigationBarItem(
          icon: CustomIconWidget(
            iconName: 'home',
            size: 6.w,
            color: _currentIndex == 0
                ? AppTheme.lightTheme.colorScheme.primary
                : AppTheme.lightTheme.colorScheme.onSurfaceVariant,
          ),
          label: 'Home',
        ),
        BottomNavigationBarItem(
          icon: CustomIconWidget(
            iconName: 'chat',
            size: 6.w,
            color: _currentIndex == 1
                ? AppTheme.lightTheme.colorScheme.primary
                : AppTheme.lightTheme.colorScheme.onSurfaceVariant,
          ),
          label: 'Chat',
        ),
        BottomNavigationBarItem(
          icon: CustomIconWidget(
            iconName: 'task_alt',
            size: 6.w,
            color: _currentIndex == 2
                ? AppTheme.lightTheme.colorScheme.primary
                : AppTheme.lightTheme.colorScheme.onSurfaceVariant,
          ),
          label: 'Tasks',
        ),
        BottomNavigationBarItem(
          icon: CustomIconWidget(
            iconName: 'calendar_today',
            size: 6.w,
            color: _currentIndex == 3
                ? AppTheme.lightTheme.colorScheme.primary
                : AppTheme.lightTheme.colorScheme.onSurfaceVariant,
          ),
          label: 'Calendar',
        ),
        BottomNavigationBarItem(
          icon: CustomIconWidget(
            iconName: 'photo_library',
            size: 6.w,
            color: _currentIndex == 4
                ? AppTheme.lightTheme.colorScheme.primary
                : AppTheme.lightTheme.colorScheme.onSurfaceVariant,
          ),
          label: 'Vault',
        ),
      ],
    );
  }

  List<Map<String, dynamic>> _getFilteredTasks() {
    List<Map<String, dynamic>> filtered = List.from(_allTasks);

    // Apply search filter
    if (_searchQuery.isNotEmpty) {
      filtered = filtered.where((task) {
        final title = (task['title'] as String? ?? '').toLowerCase();
        final description =
            (task['description'] as String? ?? '').toLowerCase();
        final query = _searchQuery.toLowerCase();
        return title.contains(query) || description.contains(query);
      }).toList();
    }

    // Apply category filter
    switch (_selectedFilter) {
      case 'my':
        filtered = filtered.where((task) {
          final List<dynamic> assignees =
              task['assignees'] as List<dynamic>? ?? [];
          return assignees.any((assignee) =>
              (assignee as Map<String, dynamic>)['id'] == 'user1');
        }).toList();
        break;
      case 'partner':
        filtered = filtered.where((task) {
          final List<dynamic> assignees =
              task['assignees'] as List<dynamic>? ?? [];
          return assignees.any((assignee) =>
              (assignee as Map<String, dynamic>)['id'] == 'user2');
        }).toList();
        break;
      case 'overdue':
        filtered = filtered.where((task) {
          if (task['dueDate'] == null || task['status'] == 'done') return false;
          final DateTime dueDate = task['dueDate'] as DateTime;
          return DateTime.now().isAfter(dueDate);
        }).toList();
        break;
    }

    return filtered;
  }

  void _onBottomNavTap(int index) {
    if (index == _currentIndex) return;

    setState(() => _currentIndex = index);

    switch (index) {
      case 0:
        Navigator.pushReplacementNamed(context, '/home-dashboard');
        break;
      case 1:
        Navigator.pushReplacementNamed(context, '/chat-screen');
        break;
      case 2:
        // Already on tasks screen
        break;
      case 3:
        Navigator.pushReplacementNamed(context, '/calendar-screen');
        break;
      case 4:
        Navigator.pushReplacementNamed(context, '/vault-screen');
        break;
    }
  }

  void _createNewTask() {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (context) => TaskCreationModalWidget(
        onTaskCreated: _addTask,
      ),
    );
  }

  void _addTask(Map<String, dynamic> taskData) {
    setState(() {
      _allTasks.add(taskData);
    });

    // Show success feedback
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text('Task "${taskData['title']}" created successfully'),
        backgroundColor: AppTheme.success,
      ),
    );
  }

  void _viewTask(Map<String, dynamic> task) {
    // For now, just show task details in a dialog
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(task['title'] as String? ?? 'Task Details'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            if (task['description'] != null &&
                (task['description'] as String).isNotEmpty) ...[
              Text(
                'Description:',
                style: AppTheme.lightTheme.textTheme.titleSmall?.copyWith(
                  fontWeight: FontWeight.w600,
                ),
              ),
              SizedBox(height: 1.h),
              Text(task['description'] as String),
              SizedBox(height: 2.h),
            ],
            if (task['dueDate'] != null) ...[
              Text(
                'Due Date:',
                style: AppTheme.lightTheme.textTheme.titleSmall?.copyWith(
                  fontWeight: FontWeight.w600,
                ),
              ),
              SizedBox(height: 1.h),
              Text(_formatDate(task['dueDate'] as DateTime)),
              SizedBox(height: 2.h),
            ],
            Text(
              'Priority:',
              style: AppTheme.lightTheme.textTheme.titleSmall?.copyWith(
                fontWeight: FontWeight.w600,
              ),
            ),
            SizedBox(height: 1.h),
            Text((task['priority'] as String? ?? 'medium').toUpperCase()),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Close'),
          ),
        ],
      ),
    );
  }

  void _showTaskContextMenu(Map<String, dynamic> task) {
    HapticFeedback.mediumImpact();
    setState(() {
      _selectedTask = task;
      _showContextMenu = true;
    });
  }

  void _editTask(Map<String, dynamic> task) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (context) => TaskCreationModalWidget(
        editingTask: task,
        onTaskCreated: _updateTask,
      ),
    );
  }

  void _updateTask(Map<String, dynamic> updatedTask) {
    setState(() {
      final index =
          _allTasks.indexWhere((task) => task['id'] == updatedTask['id']);
      if (index != -1) {
        _allTasks[index] = updatedTask;
      }
    });

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text('Task "${updatedTask['title']}" updated successfully'),
        backgroundColor: AppTheme.success,
      ),
    );
  }

  void _deleteTask(Map<String, dynamic> task) {
    setState(() {
      _allTasks.removeWhere((t) => t['id'] == task['id']);
    });

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text('Task "${task['title']}" deleted'),
        backgroundColor: Colors.red.shade600,
        action: SnackBarAction(
          label: 'Undo',
          textColor: Colors.white,
          onPressed: () {
            setState(() {
              _allTasks.add(task);
            });
          },
        ),
      ),
    );
  }

  void _duplicateTask(Map<String, dynamic> task) {
    final duplicatedTask = Map<String, dynamic>.from(task);
    duplicatedTask['id'] = DateTime.now().millisecondsSinceEpoch.toString();
    duplicatedTask['title'] = '${task['title']} (Copy)';
    duplicatedTask['status'] = 'todo';
    duplicatedTask['createdAt'] = DateTime.now();
    duplicatedTask['updatedAt'] = DateTime.now();

    setState(() {
      _allTasks.add(duplicatedTask);
    });

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text('Task duplicated successfully'),
        backgroundColor: AppTheme.success,
      ),
    );
  }

  void _changeAssignee(Map<String, dynamic> task) {
    // Simple implementation - toggle between user1 and user2
    final List<dynamic> currentAssignees =
        task['assignees'] as List<dynamic>? ?? [];
    final bool hasUser1 = currentAssignees
        .any((assignee) => (assignee as Map<String, dynamic>)['id'] == 'user1');
    final bool hasUser2 = currentAssignees
        .any((assignee) => (assignee as Map<String, dynamic>)['id'] == 'user2');

    List<Map<String, dynamic>> newAssignees = [];

    if (hasUser1 && hasUser2) {
      // Both assigned, switch to just partner
      newAssignees = [
        {
          'id': 'user2',
          'name': 'Partner',
          'avatar':
              'https://cdn.pixabay.com/photo/2015/03/04/22/35/avatar-659652_640.png',
        }
      ];
    } else if (hasUser1) {
      // Just user1, switch to both
      newAssignees = [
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
        }
      ];
    } else {
      // Just partner or empty, switch to user1
      newAssignees = [
        {
          'id': 'user1',
          'name': 'You',
          'avatar':
              'https://cdn.pixabay.com/photo/2015/03/04/22/35/avatar-659652_640.png',
        }
      ];
    }

    setState(() {
      final index = _allTasks.indexWhere((t) => t['id'] == task['id']);
      if (index != -1) {
        _allTasks[index]['assignees'] = newAssignees;
        _allTasks[index]['updatedAt'] = DateTime.now();
      }
    });

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: const Text('Task assignee updated'),
        backgroundColor: AppTheme.success,
      ),
    );
  }

  void _moveTask(Map<String, dynamic> task, String newStatus) {
    HapticFeedback.lightImpact();

    setState(() {
      final index = _allTasks.indexWhere((t) => t['id'] == task['id']);
      if (index != -1) {
        _allTasks[index]['status'] = newStatus;
        _allTasks[index]['updatedAt'] = DateTime.now();
      }
    });

    // Show celebration animation if task completed
    if (newStatus == 'done') {
      _celebrationController.forward().then((_) {
        _celebrationController.reset();
      });

      HapticFeedback.heavyImpact();
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('🎉 Task "${task['title']}" completed!'),
          backgroundColor: AppTheme.success,
        ),
      );
    }
  }

  Future<void> _refreshTasks() async {
    // Simulate network refresh
    await Future.delayed(const Duration(seconds: 1));

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: const Text('Tasks refreshed'),
        backgroundColor: AppTheme.success,
        duration: const Duration(seconds: 1),
      ),
    );
  }

  String _formatDate(DateTime date) {
    return '${date.day}/${date.month}/${date.year}';
  }

  @override
  void dispose() {
    _celebrationController.dispose();
    super.dispose();
  }
}