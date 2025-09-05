import 'package:cloud_firestore/cloud_firestore.dart';

class DateIdeaModel {
  final String id;
  final String title;
  final String description;
  final String? imageUrl;
  final DateTime createdAt;

  DateIdeaModel({
    required this.id,
    required this.title,
    required this.description,
    this.imageUrl,
    required this.createdAt,
  });

  factory DateIdeaModel.fromFirestore(DocumentSnapshot doc) {
    final data = doc.data() as Map<String, dynamic>;
    return DateIdeaModel(
      id: doc.id,
      title: data['title'] ?? '',
      description: data['description'] ?? '',
      imageUrl: data['imageUrl'],
      createdAt: (data['createdAt'] as Timestamp).toDate(),
    );
  }

  Map<String, dynamic> toFirestore() => {
    'title': title,
    'description': description,
    'imageUrl': imageUrl,
    'createdAt': Timestamp.fromDate(createdAt),
  };
} 