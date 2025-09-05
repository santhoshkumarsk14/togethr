import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import '../../domain/entities/message.dart';

abstract class MessageRemoteDataSource {
  Stream<List<Message>> getMessagesStream(String coupleId);
  Future<Message> sendMessage(Message message);
  Future<void> markMessageAsRead(String messageId);
  Future<void> markSnapAsViewed(String messageId);
  Future<void> deleteMessage(String messageId);
  Future<void> cleanupExpiredSnaps();
  Stream<int> getUnreadMessageCount(String userId, String coupleId);
}

class MessageRemoteDataSourceImpl implements MessageRemoteDataSource {
  final FirebaseFirestore _firestore;

  MessageRemoteDataSourceImpl({
    required FirebaseAuth firebaseAuth,
    required FirebaseFirestore firestore,
  }) : _firestore = firestore;

  @override
  Stream<List<Message>> getMessagesStream(String coupleId) {
    return _firestore
        .collection('messages')
        .where('coupleId', isEqualTo: coupleId)
        .orderBy('timestamp', descending: true)
        .snapshots()
        .map((snapshot) => snapshot.docs
            .map((doc) => _messageFromDocument(doc))
            .toList());
  }

  @override
  Future<Message> sendMessage(Message message) async {
    await _firestore.collection('messages').add({
      'id': message.id,
      'senderId': message.senderId,
      'receiverId': message.receiverId,
      'content': message.content,
      'type': message.type.name,
      'timestamp': Timestamp.fromDate(message.timestamp),
      'mediaUrl': message.mediaUrl,
      'thumbnailUrl': message.thumbnailUrl,
      'mediaDuration': message.mediaDuration,
      'isViewOnce': message.isViewOnce,
      'expiresAt': message.expiresAt != null ? Timestamp.fromDate(message.expiresAt!) : null,
      'status': message.status.name,
      'readAt': message.readAt != null ? Timestamp.fromDate(message.readAt!) : null,
      'viewedAt': message.viewedAt != null ? Timestamp.fromDate(message.viewedAt!) : null,
      'metadata': message.metadata,
      'coupleId': _getCoupleId(message.senderId, message.receiverId),
    });

    return message;
  }

  @override
  Future<void> markMessageAsRead(String messageId) async {
    await _firestore.collection('messages').doc(messageId).update({
      'status': MessageStatus.read.name,
      'readAt': Timestamp.now(),
    });
  }

  @override
  Future<void> markSnapAsViewed(String messageId) async {
    await _firestore.collection('messages').doc(messageId).update({
      'status': MessageStatus.viewed.name,
      'viewedAt': Timestamp.now(),
    });
  }

  @override
  Future<void> deleteMessage(String messageId) async {
    await _firestore.collection('messages').doc(messageId).delete();
  }

  @override
  Future<void> cleanupExpiredSnaps() async {
    final now = Timestamp.now();
    final expiredSnaps = await _firestore
        .collection('messages')
        .where('isViewOnce', isEqualTo: true)
        .where('expiresAt', isLessThan: now)
        .get();

    for (final doc in expiredSnaps.docs) {
      await doc.reference.delete();
    }
  }

  @override
  Stream<int> getUnreadMessageCount(String userId, String coupleId) {
    return _firestore
        .collection('messages')
        .where('coupleId', isEqualTo: coupleId)
        .where('receiverId', isEqualTo: userId)
        .where('status', isEqualTo: MessageStatus.sent.name)
        .snapshots()
        .map((snapshot) => snapshot.docs.length);
  }

  Message _messageFromDocument(DocumentSnapshot doc) {
    final data = doc.data() as Map<String, dynamic>;
    return Message(
      id: doc.id,
      senderId: data['senderId'] ?? '',
      receiverId: data['receiverId'] ?? '',
      content: data['content'] ?? '',
      type: MessageType.values.firstWhere(
        (e) => e.name == data['type'],
        orElse: () => MessageType.text,
      ),
      timestamp: (data['timestamp'] as Timestamp).toDate(),
      mediaUrl: data['mediaUrl'],
      thumbnailUrl: data['thumbnailUrl'],
      mediaDuration: data['mediaDuration']?.toDouble(),
      isViewOnce: data['isViewOnce'] ?? false,
      expiresAt: data['expiresAt'] != null ? (data['expiresAt'] as Timestamp).toDate() : null,
      status: MessageStatus.values.firstWhere(
        (e) => e.name == data['status'],
        orElse: () => MessageStatus.sent,
      ),
      readAt: data['readAt'] != null ? (data['readAt'] as Timestamp).toDate() : null,
      viewedAt: data['viewedAt'] != null ? (data['viewedAt'] as Timestamp).toDate() : null,
      metadata: Map<String, dynamic>.from(data['metadata'] ?? {}),
    );
  }

  String _getCoupleId(String userId1, String userId2) {
    return userId1.compareTo(userId2) < 0 ? '$userId1-$userId2' : '$userId2-$userId1';
  }
}