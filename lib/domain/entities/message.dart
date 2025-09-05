enum MessageType {
  text,
  image,
  video,
  mood,
  snap,
}

enum MessageStatus {
  sent,
  delivered,
  read,
  viewed,
}

class Message {
  final String id;
  final String senderId;
  final String receiverId;
  final String content;
  final MessageType type;
  final DateTime timestamp;
  final String? mediaUrl;
  final String? thumbnailUrl;
  final double? mediaDuration;
  final bool isViewOnce;
  final DateTime? expiresAt;
  final MessageStatus status;
  final DateTime? readAt;
  final DateTime? viewedAt;
  final Map<String, dynamic> metadata;

  const Message({
    required this.id,
    required this.senderId,
    required this.receiverId,
    required this.content,
    required this.type,
    required this.timestamp,
    this.mediaUrl,
    this.thumbnailUrl,
    this.mediaDuration,
    this.isViewOnce = false,
    this.expiresAt,
    this.status = MessageStatus.sent,
    this.readAt,
    this.viewedAt,
    this.metadata = const {},
  });

  Message copyWith({
    String? id,
    String? senderId,
    String? receiverId,
    String? content,
    MessageType? type,
    DateTime? timestamp,
    String? mediaUrl,
    String? thumbnailUrl,
    double? mediaDuration,
    bool? isViewOnce,
    DateTime? expiresAt,
    MessageStatus? status,
    DateTime? readAt,
    DateTime? viewedAt,
    Map<String, dynamic>? metadata,
  }) {
    return Message(
      id: id ?? this.id,
      senderId: senderId ?? this.senderId,
      receiverId: receiverId ?? this.receiverId,
      content: content ?? this.content,
      type: type ?? this.type,
      timestamp: timestamp ?? this.timestamp,
      mediaUrl: mediaUrl ?? this.mediaUrl,
      thumbnailUrl: thumbnailUrl ?? this.thumbnailUrl,
      mediaDuration: mediaDuration ?? this.mediaDuration,
      isViewOnce: isViewOnce ?? this.isViewOnce,
      expiresAt: expiresAt ?? this.expiresAt,
      status: status ?? this.status,
      readAt: readAt ?? this.readAt,
      viewedAt: viewedAt ?? this.viewedAt,
      metadata: metadata ?? this.metadata,
    );
  }

  bool get isExpired => expiresAt != null && DateTime.now().isAfter(expiresAt!);

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is Message &&
          runtimeType == other.runtimeType &&
          id == other.id;

  @override
  int get hashCode => id.hashCode;
}