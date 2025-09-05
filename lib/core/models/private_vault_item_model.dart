import 'package:cloud_firestore/cloud_firestore.dart';

enum PrivateVaultItemType {
  note,
  password,
  media,
}

class PrivateVaultItemModel {
  final String id;
  final String userId;
  final PrivateVaultItemType type;
  final String title;
  final String encryptedContent;
  final String? storagePath;
  final List<String> tags;
  final String? sharedWith; // userId of recipient
  final String? sharedEncryptedContent; // encrypted for recipient
  final DateTime createdAt;
  final DateTime updatedAt;

  PrivateVaultItemModel({
    required this.id,
    required this.userId,
    required this.type,
    required this.title,
    required this.encryptedContent,
    this.storagePath,
    this.tags = const [],
    this.sharedWith,
    this.sharedEncryptedContent,
    required this.createdAt,
    required this.updatedAt,
  });

  factory PrivateVaultItemModel.fromFirestore(DocumentSnapshot doc) {
    final data = doc.data() as Map<String, dynamic>;
    return PrivateVaultItemModel(
      id: doc.id,
      userId: data['userId'] ?? '',
      type: PrivateVaultItemType.values.firstWhere(
        (e) => e.toString() == 'PrivateVaultItemType.${data['type']}',
        orElse: () => PrivateVaultItemType.note,
      ),
      title: data['title'] ?? '',
      encryptedContent: data['encryptedContent'] ?? '',
      storagePath: data['storagePath'],
      tags: List<String>.from(data['tags'] ?? []),
      sharedWith: data['sharedWith'],
      sharedEncryptedContent: data['sharedEncryptedContent'],
      createdAt: (data['createdAt'] as Timestamp).toDate(),
      updatedAt: (data['updatedAt'] as Timestamp).toDate(),
    );
  }

  Map<String, dynamic> toFirestore() => {
    'userId': userId,
    'type': type.toString().split('.').last,
    'title': title,
    'encryptedContent': encryptedContent,
    'storagePath': storagePath,
    'tags': tags,
    'sharedWith': sharedWith,
    'sharedEncryptedContent': sharedEncryptedContent,
    'createdAt': Timestamp.fromDate(createdAt),
    'updatedAt': Timestamp.fromDate(updatedAt),
  };
} 