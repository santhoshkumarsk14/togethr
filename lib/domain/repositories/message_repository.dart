import '../entities/message.dart';

abstract class MessageRepository {
  Stream<List<Message>> getMessagesStream(String coupleId);

  Future<Message> sendTextMessage({
    required String senderId,
    required String receiverId,
    required String content,
    required String coupleId,
  });

  Future<Message> sendImageMessage({
    required String senderId,
    required String receiverId,
    required String imagePath,
    required String coupleId,
    bool isViewOnce = false,
  });

  Future<Message> sendVideoMessage({
    required String senderId,
    required String receiverId,
    required String videoPath,
    required String coupleId,
    bool isViewOnce = false,
  });

  Future<Message> sendMoodMessage({
    required String senderId,
    required String receiverId,
    required String mood,
    required String coupleId,
  });

  Future<void> markMessageAsRead(String messageId);

  Future<void> markSnapAsViewed(String messageId);

  Future<void> deleteMessage(String messageId);

  Stream<int> getUnreadMessageCount(String userId, String coupleId);

  Stream<List<Message>> getRecentMessages(String coupleId, {int limit = 10});

  Future<void> cleanupExpiredSnaps();
}