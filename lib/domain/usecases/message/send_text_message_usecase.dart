import '../../entities/message.dart';
import '../../repositories/message_repository.dart';

class SendTextMessageUseCase {
  final MessageRepository messageRepository;

  SendTextMessageUseCase(this.messageRepository);

  Future<Message> execute({
    required String senderId,
    required String receiverId,
    required String content,
    required String coupleId,
  }) async {
    return await messageRepository.sendTextMessage(
      senderId: senderId,
      receiverId: receiverId,
      content: content,
      coupleId: coupleId,
    );
  }
}