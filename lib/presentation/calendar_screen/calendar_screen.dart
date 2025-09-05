import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../../core/services/calendar_service.dart';
import '../../core/services/auth_service.dart';
import '../../core/models/event_model.dart';
import './widgets/add_event_modal_widget.dart';

class CalendarScreen extends StatefulWidget {
  const CalendarScreen({super.key});

  @override
  State<CalendarScreen> createState() => _CalendarScreenState();
}

class _CalendarScreenState extends State<CalendarScreen> {
  int _currentIndex = 2;
  DateTime _selectedDate = DateTime.now();
  bool _isWeekView = false;
  String? _errorMessage;
  String? _coupleId;

  @override
  void initState() {
    super.initState();
    _initializeCoupleId();
  }

  Future<void> _initializeCoupleId() async {
    final currentUser = AuthService().currentUser;
    if (currentUser != null) {
      // Get couple ID from stored user preferences
      _coupleId = await AuthService().getCoupleId(currentUser.id);
      if (_coupleId == null) {
        // If no couple ID stored, try to generate from partner relationship
        final partnerId = await _getPartnerId(currentUser.id);
        if (partnerId != null) {
          _coupleId = _generateCoupleId(currentUser.id, partnerId);
          // Store the generated couple ID for future use
          await AuthService().setCoupleId(currentUser.id, _coupleId!);
          setState(() {});
        }
      } else {
        setState(() {});
      }
    }
  }

  Future<String?> _getPartnerId(String userId) async {
    return await AuthService().getPartnerId(userId);
  }

  String _generateCoupleId(String userId1, String userId2) {
    final ids = [userId1, userId2]..sort();
    return '${ids[0]}_${ids[1]}';
  }

  void _navigateToTab(int index) {
    setState(() { _currentIndex = index; });
    switch (index) {
      case 0:
        Navigator.pushReplacementNamed(context, '/couple-pairing-screen');
        break;
      case 1:
        Navigator.pushReplacementNamed(context, '/home-dashboard');
        break;
      case 2:
        break;
      case 3:
        Navigator.pushReplacementNamed(context, '/tasks-screen');
        break;
      case 4:
        Navigator.pushReplacementNamed(context, '/vault-screen');
        break;
    }
  }

  void _goToToday() {
    HapticFeedback.lightImpact();
    setState(() {
      _selectedDate = DateTime.now();
    });
  }

  void _toggleView() {
    HapticFeedback.lightImpact();
    setState(() { _isWeekView = !_isWeekView; });
  }

  void _showAddEventModal({EventModel? eventToEdit}) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (context) => AddEventModalWidget(
        selectedDate: _selectedDate,
        eventToEdit: eventToEdit?.toFirestore(),
        onEventAdd: (eventMap) => _addOrUpdateEvent(EventModel.fromMap(eventMap), eventToEdit != null),
      ),
    );
  }

  Future<void> _addOrUpdateEvent(EventModel event, bool isEdit) async {
    try {
      if (_coupleId == null) throw Exception('Couple not found');
      if (isEdit) {
        await CalendarService().updateEvent(
          eventId: event.id,
          title: event.title,
          description: event.description,
          startTime: event.startTime,
          endTime: event.endTime,
          type: event.type,
          location: event.location,
          color: event.color,
          isAllDay: event.isAllDay,
          isRecurring: event.isRecurring,
          recurrenceRule: event.recurrenceRule,
          priority: event.priority,
          attendees: event.attendees,
        );
      } else {
        await CalendarService().createEvent(
          title: event.title,
          description: event.description,
          startTime: event.startTime,
          endTime: event.endTime,
          type: event.type,
          createdBy: event.createdBy,
          coupleId: _coupleId!,
          location: event.location,
          color: event.color,
          isAllDay: event.isAllDay,
          isRecurring: event.isRecurring,
          recurrenceRule: event.recurrenceRule,
          priority: event.priority,
        );
      }
      Navigator.pop(context);
    } catch (e) {
      setState(() { _errorMessage = e.toString(); });
    }
  }

  Future<void> _deleteEvent(EventModel event) async {
    try {
      await CalendarService().deleteEvent(event.id);
    } catch (e) {
      setState(() { _errorMessage = e.toString(); });
    }
  }

  @override
  Widget build(BuildContext context) {
    if (_coupleId == null) {
      return const Scaffold(
        body: Center(child: Text('Couple not found.')),
      );
    }
    return Scaffold(
      appBar: AppBar(
        title: const Text('Calendar'),
        actions: [
          IconButton(
            icon: const Icon(Icons.today),
            onPressed: _goToToday,
            tooltip: 'Go to Today',
          ),
          IconButton(
            icon: Icon(_isWeekView ? Icons.calendar_view_month : Icons.calendar_view_week),
            onPressed: _toggleView,
            tooltip: _isWeekView ? 'Month View' : 'Week View',
          ),
        ],
      ),
      body: Column(
        children: [
          // Calendar header and grid can be implemented here or as widgets
          // ...
          Expanded(
            child: StreamBuilder<List<EventModel>>(
              stream: CalendarService().getEventsStream(_coupleId!),
              builder: (context, snapshot) {
                if (snapshot.connectionState == ConnectionState.waiting) {
                  return const Center(child: CircularProgressIndicator());
                }
                if (snapshot.hasError) {
                  return Center(child: Text('Error: ${snapshot.error}'));
                }
                final events = snapshot.data ?? [];
                if (events.isEmpty) {
                  return const Center(child: Text('No events found.'));
                }
                // List events for the selected date
                final dayEvents = events.where((e) =>
                  e.startTime.year == _selectedDate.year &&
                  e.startTime.month == _selectedDate.month &&
                  e.startTime.day == _selectedDate.day
                ).toList();
                return ListView.builder(
                  itemCount: dayEvents.length,
                  itemBuilder: (context, i) {
                    final event = dayEvents[i];
                    return ListTile(
                      title: Text(event.title),
                      subtitle: Text(event.description),
                      trailing: IconButton(
                        icon: const Icon(Icons.delete),
                        onPressed: () => _deleteEvent(event),
                      ),
                      onTap: () => _showAddEventModal(eventToEdit: event),
                    );
                  },
                );
              },
            ),
          ),
          if (_errorMessage != null)
            Padding(
              padding: const EdgeInsets.all(8),
              child: Text(_errorMessage!, style: const TextStyle(color: Colors.red)),
            ),
          Padding(
            padding: const EdgeInsets.all(8),
            child: ElevatedButton(
              onPressed: () => _showAddEventModal(),
              child: const Text('Add Event'),
            ),
          ),
        ],
      ),
      bottomNavigationBar: BottomNavigationBar(
        currentIndex: _currentIndex,
        onTap: _navigateToTab,
        type: BottomNavigationBarType.fixed,
        items: const [
          BottomNavigationBarItem(icon: Icon(Icons.link), label: 'Pair'),
          BottomNavigationBarItem(icon: Icon(Icons.home), label: 'Home'),
          BottomNavigationBarItem(icon: Icon(Icons.calendar_today), label: 'Calendar'),
          BottomNavigationBarItem(icon: Icon(Icons.task), label: 'Tasks'),
          BottomNavigationBarItem(icon: Icon(Icons.photo_library), label: 'Vault'),
        ],
      ),
    );
  }
}
