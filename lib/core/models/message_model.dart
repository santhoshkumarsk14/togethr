import 'package:cloud_firestore/cloud_firestore.dart';

enum MessageType {
  text,
  image,
  video,
  snap, // View-once content
  mood,
  location,
}

enum MessageStatus {
  sent,
  delivered,
  read,
  viewed, // For snap messages
}

class MessageModel {
  final String id;
  final String senderId;
  final String receiverId;
  final String content;
  final MessageType type;
  final MessageStatus status;
  final DateTime timestamp;
  final DateTime? readAt;
  final DateTime? viewedAt;
  final Map<String, dynamic> metadata;
  final String? mediaUrl;
  final String? thumbnailUrl;
  final int? mediaDuration; // For videos
  final bool isViewOnce;
  final DateTime? expiresAt; // For view-once content

  MessageModel({
    required this.id,
    required this.senderId,
    required this.receiverId,
    required this.content,
    required this.type,
    this.status = MessageStatus.sent,
    required this.timestamp,
    this.readAt,
    this.viewedAt,
    this.metadata = const {},
    this.mediaUrl,
    this.thumbnailUrl,
    this.mediaDuration,
    this.isViewOnce = false,
    this.expiresAt,
  });

  factory MessageModel.fromFirestore(DocumentSnapshot doc) {
    final data = doc.data() as Map<String, dynamic>;
    return MessageModel(
      id: doc.id,
      senderId: data['senderId'] ?? '',
      receiverId: data['receiverId'] ?? '',
      content: data['content'] ?? '',
      type: MessageType.values.firstWhere(
        (e) => e.toString() == 'MessageType.${data['type']}',
        orElse: () => MessageType.text,
      ),
      status: MessageStatus.values.firstWhere(
        (e) => e.toString() == 'MessageStatus.${data['status']}',
        orElse: () => MessageStatus.sent,
      ),
      timestamp: (data['timestamp'] as Timestamp).toDate(),
      readAt: data['readAt'] != null ? (data['readAt'] as Timestamp).toDate() : null,
      viewedAt: data['viewedAt'] != null ? (data['viewedAt'] as Timestamp).toDate() : null,
      metadata: data['metadata'] ?? {},
      mediaUrl: data['mediaUrl'],
      thumbnailUrl: data['thumbnailUrl'],
      mediaDuration: data['mediaDuration'],
      isViewOnce: data['isViewOnce'] ?? false,
      expiresAt: data['expiresAt'] != null ? (data['expiresAt'] as Timestamp).toDate() : null,
    );
  }

  Map<String, dynamic> toFirestore() {
    return {
      'senderId': senderId,
      'receiverId': receiverId,
      'content': content,
      'type': type.toString().split('.').last,
      'status': status.toString().split('.').last,
      'timestamp': Timestamp.fromDate(timestamp),
      'readAt': readAt != null ? Timestamp.fromDate(readAt!) : null,
      'viewedAt': viewedAt != null ? Timestamp.fromDate(viewedAt!) : null,
      'metadata': metadata,
      'mediaUrl': mediaUrl,
      'thumbnailUrl': thumbnailUrl,
      'mediaDuration': mediaDuration,
      'isViewOnce': isViewOnce,
      'expiresAt': expiresAt != null ? Timestamp.fromDate(expiresAt!) : null,
    };
  }

  MessageModel copyWith({
    String? id,
    String? senderId,
    String? receiverId,
    String? content,
    MessageType? type,
    MessageStatus? status,
    DateTime? timestamp,
    DateTime? readAt,
    DateTime? viewedAt,
    Map<String, dynamic>? metadata,
    String? mediaUrl,
    String? thumbnailUrl,
    int? mediaDuration,
    bool? isViewOnce,
    DateTime? expiresAt,
  }) {
    return MessageModel(
      id: id ?? this.id,
      senderId: senderId ?? this.senderId,
      receiverId: receiverId ?? this.receiverId,
      content: content ?? this.content,
      type: type ?? this.type,
      status: status ?? this.status,
      timestamp: timestamp ?? this.timestamp,
      readAt: readAt ?? this.readAt,
      viewedAt: viewedAt ?? this.viewedAt,
      metadata: metadata ?? this.metadata,
      mediaUrl: mediaUrl ?? this.mediaUrl,
      thumbnailUrl: thumbnailUrl ?? this.thumbnailUrl,
      mediaDuration: mediaDuration ?? this.mediaDuration,
      isViewOnce: isViewOnce ?? this.isViewOnce,
      expiresAt: expiresAt ?? this.expiresAt,
    );
  }

  bool get isSnap => type == MessageType.snap || isViewOnce;
  bool get isExpired => expiresAt != null && DateTime.now().isAfter(expiresAt!);
  bool get canBeViewed => isSnap && !isExpired && status != MessageStatus.viewed;
} 