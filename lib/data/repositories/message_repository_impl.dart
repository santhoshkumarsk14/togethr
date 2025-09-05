import 'dart:io';

import 'package:firebase_storage/firebase_storage.dart';

import '../../domain/entities/message.dart';
import '../../domain/repositories/message_repository.dart';
import '../datasources/message_remote_datasource.dart';

class MessageRepositoryImpl implements MessageRepository {
  final MessageRemoteDataSource messageRemoteDataSource;

  MessageRepositoryImpl({
    required this.messageRemoteDataSource,
  });

  @override
  Stream<List<Message>> getMessagesStream(String coupleId) {
    return messageRemoteDataSource.getMessagesStream(coupleId);
  }

  @override
  Future<Message> sendTextMessage({
    required String senderId,
    required String receiverId,
    required String content,
    required String coupleId,
  }) async {
    final message = Message(
      id: DateTime.now().millisecondsSinceEpoch.toString(),
      senderId: senderId,
      receiverId: receiverId,
      content: content,
      type: MessageType.text,
      timestamp: DateTime.now(),
    );

    return await messageRemoteDataSource.sendMessage(message);
  }

  @override
  Future<Message> sendImageMessage({
    required String senderId,
    required String receiverId,
    required String imagePath,
    required String coupleId,
    bool isViewOnce = false,
  }) async {
    // Upload image to Firebase Storage
    final file = File(imagePath);
    final fileName = '${DateTime.now().millisecondsSinceEpoch}_${senderId}_image.jpg';
    final storageRef = FirebaseStorage.instance.ref().child('messages/$coupleId/$fileName');

    final uploadTask = storageRef.putFile(file);
    final snapshot = await uploadTask.whenComplete(() => {});
    final downloadUrl = await snapshot.ref.getDownloadURL();

    final message = Message(
      id: DateTime.now().millisecondsSinceEpoch.toString(),
      senderId: senderId,
      receiverId: receiverId,
      content: 'Image',
      type: MessageType.image,
      timestamp: DateTime.now(),
      mediaUrl: downloadUrl,
      isViewOnce: isViewOnce,
    );

    return await messageRemoteDataSource.sendMessage(message);
  }

  @override
  Future<Message> sendVideoMessage({
    required String senderId,
    required String receiverId,
    required String videoPath,
    required String coupleId,
    bool isViewOnce = false,
  }) async {
    // Upload video to Firebase Storage
    final file = File(videoPath);
    final fileName = '${DateTime.now().millisecondsSinceEpoch}_${senderId}_video.mp4';
    final storageRef = FirebaseStorage.instance.ref().child('messages/$coupleId/$fileName');

    final uploadTask = storageRef.putFile(file);
    final snapshot = await uploadTask.whenComplete(() => {});
    final downloadUrl = await snapshot.ref.getDownloadURL();

    final message = Message(
      id: DateTime.now().millisecondsSinceEpoch.toString(),
      senderId: senderId,
      receiverId: receiverId,
      content: 'Video',
      type: MessageType.video,
      timestamp: DateTime.now(),
      mediaUrl: downloadUrl,
      isViewOnce: isViewOnce,
    );

    return await messageRemoteDataSource.sendMessage(message);
  }

  @override
  Future<Message> sendMoodMessage({
    required String senderId,
    required String receiverId,
    required String mood,
    required String coupleId,
  }) async {
    final message = Message(
      id: DateTime.now().millisecondsSinceEpoch.toString(),
      senderId: senderId,
      receiverId: receiverId,
      content: mood,
      type: MessageType.mood,
      timestamp: DateTime.now(),
    );

    return await messageRemoteDataSource.sendMessage(message);
  }

  @override
  Future<void> markMessageAsRead(String messageId) async {
    await messageRemoteDataSource.markMessageAsRead(messageId);
  }

  @override
  Future<void> markSnapAsViewed(String messageId) async {
    await messageRemoteDataSource.markSnapAsViewed(messageId);
  }

  @override
  Future<void> deleteMessage(String messageId) async {
    await messageRemoteDataSource.deleteMessage(messageId);
  }

  @override
  Stream<int> getUnreadMessageCount(String userId, String coupleId) {
    return messageRemoteDataSource.getUnreadMessageCount(userId, coupleId);
  }

  @override
  Stream<List<Message>> getRecentMessages(String coupleId, {int limit = 10}) {
    return messageRemoteDataSource.getMessagesStream(coupleId);
  }

  @override
  Future<void> cleanupExpiredSnaps() async {
    await messageRemoteDataSource.cleanupExpiredSnaps();
  }
}