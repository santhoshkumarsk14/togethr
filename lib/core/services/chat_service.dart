import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_storage/firebase_storage.dart';
import 'dart:io';
import '../models/message_model.dart';
import '../firebase_config.dart';

class ChatService {
  static final ChatService _instance = ChatService._internal();
  factory ChatService() => _instance;
  ChatService._internal();

  final FirebaseFirestore _firestore = FirebaseConfig.firestore;
  final FirebaseStorage _storage = FirebaseConfig.storage;

  // Get real-time messages stream for a couple
  Stream<List<MessageModel>> getMessagesStream(String coupleId) {
    return _firestore
        .collection('messages')
        .where('coupleId', isEqualTo: coupleId)
        .orderBy('timestamp', descending: true)
        .limit(50)
        .snapshots()
        .map((snapshot) => snapshot.docs
            .map((doc) => MessageModel.fromFirestore(doc))
            .toList());
  }

  // Send text message
  Future<MessageModel> sendTextMessage({
    required String senderId,
    required String receiverId,
    required String content,
    required String coupleId,
  }) async {
    try {
      final message = MessageModel(
        id: '', // Will be set by Firestore
        senderId: senderId,
        receiverId: receiverId,
        content: content,
        type: MessageType.text,
        timestamp: DateTime.now(),
        metadata: {'coupleId': coupleId},
      );

      final docRef = await _firestore.collection('messages').add(message.toFirestore());
      
      // Update with the actual ID
      final updatedMessage = message.copyWith(id: docRef.id);
      await docRef.update({'id': docRef.id});

      return updatedMessage;
    } catch (e) {
      throw Exception('Failed to send message: $e');
    }
  }

  // Send image message
  Future<MessageModel> sendImageMessage({
    required String senderId,
    required String receiverId,
    required File imageFile,
    required String coupleId,
    bool isViewOnce = false,
  }) async {
    try {
      // Upload image to Firebase Storage
      final String fileName = 'images/${DateTime.now().millisecondsSinceEpoch}_${imageFile.path.split('/').last}';
      final Reference storageRef = _storage.ref().child(fileName);
      
      final UploadTask uploadTask = storageRef.putFile(imageFile);
      final TaskSnapshot snapshot = await uploadTask;
      final String downloadUrl = await snapshot.ref.getDownloadURL();

      // Generate thumbnail for view-once content
      String? thumbnailUrl;
      if (isViewOnce) {
        // In a real app, you'd generate a thumbnail here
        thumbnailUrl = downloadUrl;
      }

      final message = MessageModel(
        id: '',
        senderId: senderId,
        receiverId: receiverId,
        content: '📸 Image',
        type: isViewOnce ? MessageType.snap : MessageType.image,
        timestamp: DateTime.now(),
        mediaUrl: downloadUrl,
        thumbnailUrl: thumbnailUrl,
        isViewOnce: isViewOnce,
        expiresAt: isViewOnce ? DateTime.now().add(const Duration(hours: 24)) : null,
        metadata: {'coupleId': coupleId},
      );

      final docRef = await _firestore.collection('messages').add(message.toFirestore());
      final updatedMessage = message.copyWith(id: docRef.id);
      await docRef.update({'id': docRef.id});

      return updatedMessage;
    } catch (e) {
      throw Exception('Failed to send image: $e');
    }
  }

  // Send video message
  Future<MessageModel> sendVideoMessage({
    required String senderId,
    required String receiverId,
    required File videoFile,
    required String coupleId,
    bool isViewOnce = false,
  }) async {
    try {
      // Upload video to Firebase Storage
      final String fileName = 'videos/${DateTime.now().millisecondsSinceEpoch}_${videoFile.path.split('/').last}';
      final Reference storageRef = _storage.ref().child(fileName);
      
      final UploadTask uploadTask = storageRef.putFile(videoFile);
      final TaskSnapshot snapshot = await uploadTask;
      final String downloadUrl = await snapshot.ref.getDownloadURL();

      final message = MessageModel(
        id: '',
        senderId: senderId,
        receiverId: receiverId,
        content: '🎥 Video',
        type: isViewOnce ? MessageType.snap : MessageType.video,
        timestamp: DateTime.now(),
        mediaUrl: downloadUrl,
        mediaDuration: 0, // You'd extract this from the video file
        isViewOnce: isViewOnce,
        expiresAt: isViewOnce ? DateTime.now().add(const Duration(hours: 24)) : null,
        metadata: {'coupleId': coupleId},
      );

      final docRef = await _firestore.collection('messages').add(message.toFirestore());
      final updatedMessage = message.copyWith(id: docRef.id);
      await docRef.update({'id': docRef.id});

      return updatedMessage;
    } catch (e) {
      throw Exception('Failed to send video: $e');
    }
  }

  // Send mood message
  Future<MessageModel> sendMoodMessage({
    required String senderId,
    required String receiverId,
    required String mood,
    required String coupleId,
  }) async {
    try {
      final message = MessageModel(
        id: '',
        senderId: senderId,
        receiverId: receiverId,
        content: mood,
        type: MessageType.mood,
        timestamp: DateTime.now(),
        metadata: {'coupleId': coupleId},
      );

      final docRef = await _firestore.collection('messages').add(message.toFirestore());
      final updatedMessage = message.copyWith(id: docRef.id);
      await docRef.update({'id': docRef.id});

      return updatedMessage;
    } catch (e) {
      throw Exception('Failed to send mood: $e');
    }
  }

  // Mark message as read
  Future<void> markMessageAsRead(String messageId) async {
    try {
      await _firestore.collection('messages').doc(messageId).update({
        'status': MessageStatus.read.toString().split('.').last,
        'readAt': Timestamp.now(),
      });
    } catch (e) {
      throw Exception('Failed to mark message as read: $e');
    }
  }

  // Mark snap message as viewed (for view-once content)
  Future<void> markSnapAsViewed(String messageId) async {
    try {
      await _firestore.collection('messages').doc(messageId).update({
        'status': MessageStatus.viewed.toString().split('.').last,
        'viewedAt': Timestamp.now(),
      });
    } catch (e) {
      throw Exception('Failed to mark snap as viewed: $e');
    }
  }

  // Delete message
  Future<void> deleteMessage(String messageId) async {
    try {
      await _firestore.collection('messages').doc(messageId).delete();
    } catch (e) {
      throw Exception('Failed to delete message: $e');
    }
  }

  // Get unread message count
  Stream<int> getUnreadMessageCount(String userId, String coupleId) {
    return _firestore
        .collection('messages')
        .where('receiverId', isEqualTo: userId)
        .where('coupleId', isEqualTo: coupleId)
        .where('status', isEqualTo: MessageStatus.sent.toString().split('.').last)
        .snapshots()
        .map((snapshot) => snapshot.docs.length);
  }

  // Get recent messages for preview
  Stream<List<MessageModel>> getRecentMessages(String coupleId, {int limit = 10}) {
    return _firestore
        .collection('messages')
        .where('coupleId', isEqualTo: coupleId)
        .orderBy('timestamp', descending: true)
        .limit(limit)
        .snapshots()
        .map((snapshot) => snapshot.docs
            .map((doc) => MessageModel.fromFirestore(doc))
            .toList());
  }

  // Clean up expired snap messages
  Future<void> cleanupExpiredSnaps() async {
    try {
      final now = DateTime.now();
      final expiredSnaps = await _firestore
          .collection('messages')
          .where('isViewOnce', isEqualTo: true)
          .where('expiresAt', isLessThan: Timestamp.fromDate(now))
          .get();

      for (final doc in expiredSnaps.docs) {
        final message = MessageModel.fromFirestore(doc);
        if (message.mediaUrl != null) {
          // Delete from Firebase Storage
          try {
            await _storage.refFromURL(message.mediaUrl!).delete();
          } catch (e) {
            // Ignore storage deletion errors
          }
        }
        // Delete from Firestore
        await doc.reference.delete();
      }
    } catch (e) {
      // Log error but don't throw
      print('Error cleaning up expired snaps: $e');
    }
  }
} 