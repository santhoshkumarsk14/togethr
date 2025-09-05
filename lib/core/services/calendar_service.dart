import 'package:cloud_firestore/cloud_firestore.dart';
import '../models/event_model.dart';
import '../firebase_config.dart';

class CalendarService {
  static final CalendarService _instance = CalendarService._internal();
  factory CalendarService() => _instance;
  CalendarService._internal();

  final FirebaseFirestore _firestore = FirebaseConfig.firestore;

  // Get real-time events stream for a couple
  Stream<List<EventModel>> getEventsStream(String coupleId) {
    return _firestore
        .collection('events')
        .where('coupleId', isEqualTo: coupleId)
        .where('isDeleted', isEqualTo: false)
        .orderBy('startTime')
        .snapshots()
        .map((snapshot) => snapshot.docs
            .map((doc) => EventModel.fromFirestore(doc))
            .toList());
  }

  // Get events for a specific date range
  Stream<List<EventModel>> getEventsForDateRange(
    String coupleId,
    DateTime startDate,
    DateTime endDate,
  ) {
    return _firestore
        .collection('events')
        .where('coupleId', isEqualTo: coupleId)
        .where('isDeleted', isEqualTo: false)
        .where('startTime', isGreaterThanOrEqualTo: Timestamp.fromDate(startDate))
        .where('startTime', isLessThanOrEqualTo: Timestamp.fromDate(endDate))
        .orderBy('startTime')
        .snapshots()
        .map((snapshot) => snapshot.docs
            .map((doc) => EventModel.fromFirestore(doc))
            .toList());
  }

  // Create new event
  Future<EventModel> createEvent({
    required String title,
    required String description,
    required DateTime startTime,
    required DateTime endTime,
    required EventType type,
    required String createdBy,
    required String coupleId,
    String? location,
    String? color,
    bool isAllDay = false,
    bool isRecurring = false,
    String? recurrenceRule,
    EventPriority priority = EventPriority.medium,
  }) async {
    try {
      final event = EventModel(
        id: '',
        title: title,
        description: description,
        startTime: startTime,
        endTime: endTime,
        type: type,
        priority: priority,
        createdBy: createdBy,
        coupleId: coupleId,
        location: location,
        color: color,
        isAllDay: isAllDay,
        isRecurring: isRecurring,
        recurrenceRule: recurrenceRule,
        attendees: [createdBy], // Creator is automatically an attendee
        createdAt: DateTime.now(),
        updatedAt: DateTime.now(),
      );

      final docRef = await _firestore.collection('events').add(event.toFirestore());
      final updatedEvent = event.copyWith(id: docRef.id);
      await docRef.update({'id': docRef.id});

      return updatedEvent;
    } catch (e) {
      throw Exception('Failed to create event: $e');
    }
  }

  // Update event
  Future<EventModel> updateEvent({
    required String eventId,
    String? title,
    String? description,
    DateTime? startTime,
    DateTime? endTime,
    EventType? type,
    String? location,
    String? color,
    bool? isAllDay,
    bool? isRecurring,
    String? recurrenceRule,
    EventPriority? priority,
    List<String>? attendees,
  }) async {
    try {
      final docRef = _firestore.collection('events').doc(eventId);
      final doc = await docRef.get();
      
      if (!doc.exists) {
        throw Exception('Event not found');
      }

      final currentEvent = EventModel.fromFirestore(doc);
      
      final updatedEvent = currentEvent.copyWith(
        title: title ?? currentEvent.title,
        description: description ?? currentEvent.description,
        startTime: startTime ?? currentEvent.startTime,
        endTime: endTime ?? currentEvent.endTime,
        type: type ?? currentEvent.type,
        location: location ?? currentEvent.location,
        color: color ?? currentEvent.color,
        isAllDay: isAllDay ?? currentEvent.isAllDay,
        isRecurring: isRecurring ?? currentEvent.isRecurring,
        recurrenceRule: recurrenceRule ?? currentEvent.recurrenceRule,
        priority: priority ?? currentEvent.priority,
        attendees: attendees ?? currentEvent.attendees,
        updatedAt: DateTime.now(),
      );

      await docRef.update(updatedEvent.toFirestore());
      return updatedEvent;
    } catch (e) {
      throw Exception('Failed to update event: $e');
    }
  }

  // Delete event (soft delete)
  Future<void> deleteEvent(String eventId) async {
    try {
      await _firestore.collection('events').doc(eventId).update({
        'isDeleted': true,
        'updatedAt': Timestamp.now(),
      });
    } catch (e) {
      throw Exception('Failed to delete event: $e');
    }
  }

  // Get upcoming events
  Stream<List<EventModel>> getUpcomingEvents(String coupleId, {int limit = 10}) {
    final now = DateTime.now();
    return _firestore
        .collection('events')
        .where('coupleId', isEqualTo: coupleId)
        .where('isDeleted', isEqualTo: false)
        .where('startTime', isGreaterThan: Timestamp.fromDate(now))
        .orderBy('startTime')
        .limit(limit)
        .snapshots()
        .map((snapshot) => snapshot.docs
            .map((doc) => EventModel.fromFirestore(doc))
            .toList());
  }

  // Get today's events
  Stream<List<EventModel>> getTodayEvents(String coupleId) {
    final today = DateTime.now();
    final startOfDay = DateTime(today.year, today.month, today.day);
    final endOfDay = startOfDay.add(const Duration(days: 1));

    return _firestore
        .collection('events')
        .where('coupleId', isEqualTo: coupleId)
        .where('isDeleted', isEqualTo: false)
        .where('startTime', isGreaterThanOrEqualTo: Timestamp.fromDate(startOfDay))
        .where('startTime', isLessThan: Timestamp.fromDate(endOfDay))
        .orderBy('startTime')
        .snapshots()
        .map((snapshot) => snapshot.docs
            .map((doc) => EventModel.fromFirestore(doc))
            .toList());
  }

  // Get events by type
  Stream<List<EventModel>> getEventsByType(String coupleId, EventType type) {
    return _firestore
        .collection('events')
        .where('coupleId', isEqualTo: coupleId)
        .where('isDeleted', isEqualTo: false)
        .where('type', isEqualTo: type.toString().split('.').last)
        .orderBy('startTime', descending: true)
        .snapshots()
        .map((snapshot) => snapshot.docs
            .map((doc) => EventModel.fromFirestore(doc))
            .toList());
  }

  // Add attendee to event
  Future<void> addAttendee(String eventId, String userId) async {
    try {
      final docRef = _firestore.collection('events').doc(eventId);
      final doc = await docRef.get();
      
      if (!doc.exists) {
        throw Exception('Event not found');
      }

      final event = EventModel.fromFirestore(doc);
      final attendees = List<String>.from(event.attendees);
      
      if (!attendees.contains(userId)) {
        attendees.add(userId);
        await docRef.update({
          'attendees': attendees,
          'updatedAt': Timestamp.now(),
        });
      }
    } catch (e) {
      throw Exception('Failed to add attendee: $e');
    }
  }

  // Remove attendee from event
  Future<void> removeAttendee(String eventId, String userId) async {
    try {
      final docRef = _firestore.collection('events').doc(eventId);
      final doc = await docRef.get();
      
      if (!doc.exists) {
        throw Exception('Event not found');
      }

      final event = EventModel.fromFirestore(doc);
      final attendees = List<String>.from(event.attendees);
      
      if (attendees.contains(userId)) {
        attendees.remove(userId);
        await docRef.update({
          'attendees': attendees,
          'updatedAt': Timestamp.now(),
        });
      }
    } catch (e) {
      throw Exception('Failed to remove attendee: $e');
    }
  }

  // Get event statistics
  Future<Map<String, dynamic>> getEventStats(String coupleId) async {
    try {
      final now = DateTime.now();
      final startOfMonth = DateTime(now.year, now.month, 1);
      final endOfMonth = DateTime(now.year, now.month + 1, 0);

      final events = await _firestore
          .collection('events')
          .where('coupleId', isEqualTo: coupleId)
          .where('isDeleted', isEqualTo: false)
          .where('startTime', isGreaterThanOrEqualTo: Timestamp.fromDate(startOfMonth))
          .where('startTime', isLessThanOrEqualTo: Timestamp.fromDate(endOfMonth))
          .get();

      final eventList = events.docs.map((doc) => EventModel.fromFirestore(doc)).toList();
      
      final stats = <String, dynamic>{
        'totalEvents': eventList.length,
        'upcomingEvents': eventList.where((e) => e.isUpcoming).length,
        'todayEvents': eventList.where((e) => e.isToday).length,
        'eventsByType': <String, int>{},
      };

      // Count events by type
      for (final event in eventList) {
        final typeName = event.type.toString().split('.').last;
        stats['eventsByType'][typeName] = (stats['eventsByType'][typeName] ?? 0) + 1;
      }

      return stats;
    } catch (e) {
      throw Exception('Failed to get event statistics: $e');
    }
  }
} 