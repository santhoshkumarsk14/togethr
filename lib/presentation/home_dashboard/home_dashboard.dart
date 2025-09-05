import 'package:flutter/material.dart';
import 'package:sizer/sizer.dart';

import '../../core/app_export.dart';
import './widgets/active_tasks_widget.dart';
import './widgets/emotional_actions_widget.dart';
import './widgets/greeting_header_widget.dart';
import './widgets/mood_checkin_widget.dart';
import './widgets/on_this_day_widget.dart';
import './widgets/quick_stats_widget.dart';
import './widgets/recent_messages_widget.dart';
import './widgets/recent_photos_widget.dart';
import './widgets/upcoming_events_widget.dart';

class HomeDashboard extends StatefulWidget {
  const HomeDashboard({super.key});

  @override
  State<HomeDashboard> createState() => _HomeDashboardState();
}

class _HomeDashboardState extends State<HomeDashboard>
    with TickerProviderStateMixin {
  int _currentIndex = 0;
  bool _hasCheckedMoodToday = false;

  // Mock data for dashboard
  final List<Map<String, dynamic>> _recentMessages = [
    {
      "id": 1,
      "sender": "Sarah",
      "avatar":
          "https://images.unsplash.com/photo-1494790108755-2616b612b786?w=150&h=150&fit=crop&crop=face",
      "content":
          "Can't wait to see you tonight! I made dinner reservations at that new Italian place we talked about.",
      "timestamp": DateTime.now().subtract(const Duration(hours: 2)),
    },
    {
      "id": 2,
      "sender": "Alex",
      "avatar":
          "https://images.unsplash.com/photo-1507003211169-0a1dd7228f2d?w=150&h=150&fit=crop&crop=face",
      "content":
          "Just finished the presentation! Thanks for helping me practice last night. Love you! ❤️",
      "timestamp": DateTime.now().subtract(const Duration(hours: 5)),
    },
    {
      "id": 3,
      "sender": "Sarah",
      "avatar":
          "https://images.unsplash.com/photo-1494790108755-2616b612b786?w=150&h=150&fit=crop&crop=face",
      "content":
          "Good morning sunshine! Hope you have an amazing day at work today 🌞",
      "timestamp": DateTime.now().subtract(const Duration(hours: 8)),
    },
  ];

  final List<Map<String, dynamic>> _upcomingEvents = [
    {
      "id": 1,
      "title": "Date Night at Bella Vista",
      "date": DateTime.now().add(const Duration(hours: 6)),
      "type": "date",
      "color": "red",
    },
    {
      "id": 2,
      "title": "Sarah's Birthday",
      "date": DateTime.now().add(const Duration(days: 3)),
      "type": "birthday",
      "color": "purple",
    },
    {
      "id": 3,
      "title": "Weekend Trip to Mountains",
      "date": DateTime.now().add(const Duration(days: 5)),
      "type": "trip",
      "color": "green",
    },
  ];

  final List<Map<String, dynamic>> _activeTasks = [
    {
      "id": 1,
      "title": "Plan anniversary dinner",
      "status": "In Progress",
      "assignedTo": "Both",
      "dueDate": DateTime.now().add(const Duration(days: 2)),
    },
    {
      "id": 2,
      "title": "Book weekend getaway",
      "status": "To Do",
      "assignedTo": "Alex",
      "dueDate": DateTime.now().add(const Duration(days: 7)),
    },
    {
      "id": 3,
      "title": "Create photo album",
      "status": "Done",
      "assignedTo": "Sarah",
      "dueDate": DateTime.now().subtract(const Duration(days: 1)),
    },
    {
      "id": 4,
      "title": "Buy birthday gift",
      "status": "To Do",
      "assignedTo": "Alex",
      "dueDate": DateTime.now().add(const Duration(days: 1)),
    },
  ];

  final List<Map<String, dynamic>> _recentPhotos = [
    {
      "id": 1,
      "imageUrl":
          "https://images.unsplash.com/photo-1516589178581-6cd7833ae3b2?w=400&h=400&fit=crop",
      "note": "Beautiful sunset at the beach",
      "uploadDate": DateTime.now().subtract(const Duration(days: 1)),
    },
    {
      "id": 2,
      "imageUrl":
          "https://images.unsplash.com/photo-1551218808-94e220e084d2?w=400&h=400&fit=crop",
      "note": "Dinner at our favorite restaurant",
      "uploadDate": DateTime.now().subtract(const Duration(days: 3)),
    },
    {
      "id": 3,
      "imageUrl":
          "https://images.unsplash.com/photo-1469474968028-56623f02e42e?w=400&h=400&fit=crop",
      "note": "Hiking adventure together",
      "uploadDate": DateTime.now().subtract(const Duration(days: 5)),
    },
    {
      "id": 4,
      "imageUrl":
          "https://images.unsplash.com/photo-1506905925346-21bda4d32df4?w=400&h=400&fit=crop",
      "note": "Cozy movie night at home",
      "uploadDate": DateTime.now().subtract(const Duration(days: 7)),
    },
  ];

  final Map<String, dynamic>? _onThisDayMemory = {
    "type": "photo",
    "imageUrl":
        "https://images.unsplash.com/photo-1518568814500-bf0f8d125f46?w=400&h=400&fit=crop",
    "caption": "Our first date at the coffee shop downtown ☕️",
    "date": DateTime.now().subtract(const Duration(days: 365)),
  };

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppTheme.lightTheme.scaffoldBackgroundColor,
      body: SafeArea(
        child: RefreshIndicator(
          onRefresh: _refreshDashboard,
          child: SingleChildScrollView(
            physics: const AlwaysScrollableScrollPhysics(),
            padding: EdgeInsets.symmetric(horizontal: 4.w, vertical: 2.h),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Greeting Header
                GreetingHeaderWidget(
                  userName: "Alex",
                  partnerName: "Sarah",
                  daysTogetherCount: 847,
                ),
                SizedBox(height: 2.h),

                // On This Day Memory (if available)
                OnThisDayWidget(memory: _onThisDayMemory),
                if (_onThisDayMemory != null) SizedBox(height: 2.h),

                // Mood Check-in
                MoodCheckinWidget(
                  hasCheckedInToday: _hasCheckedMoodToday,
                  onMoodSubmit: _handleMoodSubmit,
                ),
                SizedBox(height: 2.h),

                // Emotional Actions
                EmotionalActionsWidget(
                  onSendHug: _handleSendHug,
                  onMissYou: _handleMissYou,
                  onSurpriseMe: _handleSurpriseMe,
                ),
                SizedBox(height: 2.h),

                // Recent Messages
                RecentMessagesWidget(
                  recentMessages: _recentMessages,
                  onSendMessage: _navigateToChat,
                ),
                SizedBox(height: 2.h),

                // Upcoming Events
                UpcomingEventsWidget(
                  upcomingEvents: _upcomingEvents,
                  onAddEvent: _navigateToCalendar,
                ),
                SizedBox(height: 2.h),

                // Active Tasks
                ActiveTasksWidget(
                  activeTasks: _activeTasks,
                  onCreateTask: _navigateToTasks,
                ),
                SizedBox(height: 2.h),

                // Recent Photos
                RecentPhotosWidget(
                  recentPhotos: _recentPhotos,
                  onUploadPhoto: _navigateToVault,
                ),
                SizedBox(height: 2.h),

                // Quick Stats
                QuickStatsWidget(
                  daysTogether: 847,
                  messagesSent: 12543,
                  sharedMemories: 1247,
                ),
                SizedBox(height: 10.h), // Extra space for bottom navigation
              ],
            ),
          ),
        ),
      ),
      bottomNavigationBar: BottomNavigationBar(
        currentIndex: _currentIndex,
        onTap: _onBottomNavTap,
        type: BottomNavigationBarType.fixed,
        backgroundColor: AppTheme.lightTheme.colorScheme.surface,
        selectedItemColor: AppTheme.primary,
        unselectedItemColor: AppTheme.lightTheme.colorScheme.onSurfaceVariant,
        elevation: 8,
        items: [
          BottomNavigationBarItem(
            icon: CustomIconWidget(
              iconName: 'home',
              color: _currentIndex == 0
                  ? AppTheme.primary
                  : AppTheme.lightTheme.colorScheme.onSurfaceVariant,
              size: 24,
            ),
            label: 'Home',
          ),
          BottomNavigationBarItem(
            icon: CustomIconWidget(
              iconName: 'chat',
              color: _currentIndex == 1
                  ? AppTheme.primary
                  : AppTheme.lightTheme.colorScheme.onSurfaceVariant,
              size: 24,
            ),
            label: 'Chat',
          ),
          BottomNavigationBarItem(
            icon: CustomIconWidget(
              iconName: 'calendar_today',
              color: _currentIndex == 2
                  ? AppTheme.primary
                  : AppTheme.lightTheme.colorScheme.onSurfaceVariant,
              size: 24,
            ),
            label: 'Calendar',
          ),
          BottomNavigationBarItem(
            icon: CustomIconWidget(
              iconName: 'task_alt',
              color: _currentIndex == 3
                  ? AppTheme.primary
                  : AppTheme.lightTheme.colorScheme.onSurfaceVariant,
              size: 24,
            ),
            label: 'Tasks',
          ),
          BottomNavigationBarItem(
            icon: CustomIconWidget(
              iconName: 'photo_library',
              color: _currentIndex == 4
                  ? AppTheme.primary
                  : AppTheme.lightTheme.colorScheme.onSurfaceVariant,
              size: 24,
            ),
            label: 'Vault',
          ),
        ],
      ),
    );
  }

  Future<void> _refreshDashboard() async {
    // Simulate refresh delay
    await Future.delayed(const Duration(seconds: 1));

    // In a real app, this would refresh data from the server
    setState(() {
      // Refresh logic would go here
    });
  }

  void _handleMoodSubmit(String mood, String? note) {
    setState(() {
      _hasCheckedMoodToday = true;
    });

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text('Mood "$mood" saved successfully!'),
        backgroundColor: AppTheme.success,
      ),
    );
  }

  void _handleSendHug() {
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text('🤗 Hug sent to Sarah!'),
        duration: Duration(seconds: 2),
      ),
    );
  }

  void _handleMissYou() {
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text('💕 "Miss you" message sent to Sarah!'),
        duration: Duration(seconds: 2),
      ),
    );
  }

  void _handleSurpriseMe() {
    final surprises = [
      'Here\'s a random memory: Your first date was 847 days ago!',
      'Fun fact: You\'ve sent 12,543 messages together!',
      'Surprise: Sarah\'s birthday is in 3 days!',
      'Memory: You have 1,247 shared photos!',
    ];

    final randomSurprise =
        surprises[DateTime.now().millisecond % surprises.length];

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text('✨ $randomSurprise'),
        duration: const Duration(seconds: 3),
      ),
    );
  }

  void _onBottomNavTap(int index) {
    setState(() {
      _currentIndex = index;
    });

    switch (index) {
      case 0:
        // Already on Home
        break;
      case 1:
        _navigateToChat();
        break;
      case 2:
        _navigateToCalendar();
        break;
      case 3:
        _navigateToTasks();
        break;
      case 4:
        _navigateToVault();
        break;
    }
  }

  void _navigateToChat() {
    Navigator.pushNamed(context, '/chat-screen');
  }

  void _navigateToCalendar() {
    Navigator.pushNamed(context, '/calendar-screen');
  }

  void _navigateToTasks() {
    Navigator.pushNamed(context, '/tasks-screen');
  }

  void _navigateToVault() {
    Navigator.pushNamed(context, '/vault-screen');
  }
}
