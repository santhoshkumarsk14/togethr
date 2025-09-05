import 'package:cloud_firestore/cloud_firestore.dart';

class TodoModel {
  final String id;
  final String coupleId;
  final String title;
  final String description;
  final bool isCompleted;
  final String createdBy;
  final DateTime createdAt;
  final DateTime updatedAt;

  TodoModel({
    required this.id,
    required this.coupleId,
    required this.title,
    required this.description,
    required this.isCompleted,
    required this.createdBy,
    required this.createdAt,
    required this.updatedAt,
  });

  factory TodoModel.fromFirestore(DocumentSnapshot doc) {
    final data = doc.data() as Map<String, dynamic>;
    return TodoModel(
      id: doc.id,
      coupleId: data['coupleId'] ?? '',
      title: data['title'] ?? '',
      description: data['description'] ?? '',
      isCompleted: data['isCompleted'] ?? false,
      createdBy: data['createdBy'] ?? '',
      createdAt: (data['createdAt'] as Timestamp).toDate(),
      updatedAt: (data['updatedAt'] as Timestamp).toDate(),
    );
  }

  Map<String, dynamic> toFirestore() => {
    'coupleId': coupleId,
    'title': title,
    'description': description,
    'isCompleted': isCompleted,
    'createdBy': createdBy,
    'createdAt': Timestamp.fromDate(createdAt),
    'updatedAt': Timestamp.fromDate(updatedAt),
  };
} 