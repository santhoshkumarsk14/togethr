import 'package:cloud_firestore/cloud_firestore.dart';

enum EventType {
  date,
  birthday,
  anniversary,
  trip,
  dinner,
  movie,
  shopping,
  other,
}

enum EventPriority {
  low,
  medium,
  high,
  urgent,
}

class EventModel {
  final String id;
  final String title;
  final String description;
  final DateTime startTime;
  final DateTime endTime;
  final EventType type;
  final EventPriority priority;
  final String createdBy;
  final String coupleId;
  final String? location;
  final String? color;
  final bool isAllDay;
  final bool isRecurring;
  final String? recurrenceRule; // RRULE format
  final List<String> attendees;
  final Map<String, dynamic> metadata;
  final DateTime createdAt;
  final DateTime updatedAt;
  final bool isDeleted;

  EventModel({
    required this.id,
    required this.title,
    required this.description,
    required this.startTime,
    required this.endTime,
    required this.type,
    this.priority = EventPriority.medium,
    required this.createdBy,
    required this.coupleId,
    this.location,
    this.color,
    this.isAllDay = false,
    this.isRecurring = false,
    this.recurrenceRule,
    this.attendees = const [],
    this.metadata = const {},
    required this.createdAt,
    required this.updatedAt,
    this.isDeleted = false,
  });

  factory EventModel.fromFirestore(DocumentSnapshot doc) {
    final data = doc.data() as Map<String, dynamic>;
    return EventModel(
      id: doc.id,
      title: data['title'] ?? '',
      description: data['description'] ?? '',
      startTime: (data['startTime'] as Timestamp).toDate(),
      endTime: (data['endTime'] as Timestamp).toDate(),
      type: EventType.values.firstWhere(
        (e) => e.toString() == 'EventType.${data['type']}',
        orElse: () => EventType.other,
      ),
      priority: EventPriority.values.firstWhere(
        (e) => e.toString() == 'EventPriority.${data['priority']}',
        orElse: () => EventPriority.medium,
      ),
      createdBy: data['createdBy'] ?? '',
      coupleId: data['coupleId'] ?? '',
      location: data['location'],
      color: data['color'],
      isAllDay: data['isAllDay'] ?? false,
      isRecurring: data['isRecurring'] ?? false,
      recurrenceRule: data['recurrenceRule'],
      attendees: List<String>.from(data['attendees'] ?? []),
      metadata: data['metadata'] ?? {},
      createdAt: (data['createdAt'] as Timestamp).toDate(),
      updatedAt: (data['updatedAt'] as Timestamp).toDate(),
      isDeleted: data['isDeleted'] ?? false,
    );
  }

  Map<String, dynamic> toFirestore() {
    return {
      'title': title,
      'description': description,
      'startTime': Timestamp.fromDate(startTime),
      'endTime': Timestamp.fromDate(endTime),
      'type': type.toString().split('.').last,
      'priority': priority.toString().split('.').last,
      'createdBy': createdBy,
      'coupleId': coupleId,
      'location': location,
      'color': color,
      'isAllDay': isAllDay,
      'isRecurring': isRecurring,
      'recurrenceRule': recurrenceRule,
      'attendees': attendees,
      'metadata': metadata,
      'createdAt': Timestamp.fromDate(createdAt),
      'updatedAt': Timestamp.fromDate(updatedAt),
      'isDeleted': isDeleted,
    };
  }

  EventModel copyWith({
    String? id,
    String? title,
    String? description,
    DateTime? startTime,
    DateTime? endTime,
    EventType? type,
    EventPriority? priority,
    String? createdBy,
    String? coupleId,
    String? location,
    String? color,
    bool? isAllDay,
    bool? isRecurring,
    String? recurrenceRule,
    List<String>? attendees,
    Map<String, dynamic>? metadata,
    DateTime? createdAt,
    DateTime? updatedAt,
    bool? isDeleted,
  }) {
    return EventModel(
      id: id ?? this.id,
      title: title ?? this.title,
      description: description ?? this.description,
      startTime: startTime ?? this.startTime,
      endTime: endTime ?? this.endTime,
      type: type ?? this.type,
      priority: priority ?? this.priority,
      createdBy: createdBy ?? this.createdBy,
      coupleId: coupleId ?? this.coupleId,
      location: location ?? this.location,
      color: color ?? this.color,
      isAllDay: isAllDay ?? this.isAllDay,
      isRecurring: isRecurring ?? this.isRecurring,
      recurrenceRule: recurrenceRule ?? this.recurrenceRule,
      attendees: attendees ?? this.attendees,
      metadata: metadata ?? this.metadata,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
      isDeleted: isDeleted ?? this.isDeleted,
    );
  }

  Duration get duration => endTime.difference(startTime);
  bool get isToday => DateTime.now().isAfter(startTime) && DateTime.now().isBefore(endTime);
  bool get isUpcoming => DateTime.now().isBefore(startTime);
  bool get isPast => DateTime.now().isAfter(endTime);

  static EventModel fromMap(Map<String, dynamic> data) {
    return EventModel(
      id: data['id'] ?? '',
      title: data['title'] ?? '',
      description: data['description'] ?? '',
      startTime: data['startTime'] is DateTime ? data['startTime'] : DateTime.tryParse(data['startTime'].toString()) ?? DateTime.now(),
      endTime: data['endTime'] is DateTime ? data['endTime'] : DateTime.tryParse(data['endTime'].toString()) ?? DateTime.now(),
      type: data['type'] is EventType ? data['type'] : EventType.values.firstWhere(
        (e) => e.toString() == 'EventType.${data['type']}',
        orElse: () => EventType.other,
      ),
      priority: data['priority'] is EventPriority ? data['priority'] : EventPriority.values.firstWhere(
        (e) => e.toString() == 'EventPriority.${data['priority']}',
        orElse: () => EventPriority.medium,
      ),
      createdBy: data['createdBy'] ?? '',
      coupleId: data['coupleId'] ?? '',
      location: data['location'],
      color: data['color'],
      isAllDay: data['isAllDay'] ?? false,
      isRecurring: data['isRecurring'] ?? false,
      recurrenceRule: data['recurrenceRule'],
      attendees: List<String>.from(data['attendees'] ?? []),
      metadata: data['metadata'] ?? {},
      createdAt: data['createdAt'] is DateTime ? data['createdAt'] : DateTime.tryParse(data['createdAt'].toString()) ?? DateTime.now(),
      updatedAt: data['updatedAt'] is DateTime ? data['updatedAt'] : DateTime.tryParse(data['updatedAt'].toString()) ?? DateTime.now(),
      isDeleted: data['isDeleted'] ?? false,
    );
  }
} 