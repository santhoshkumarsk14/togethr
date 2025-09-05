import 'dart:io';
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import '../../core/services/chat_service.dart';
import '../../core/services/auth_service.dart';
import '../../core/models/message_model.dart';

class ChatScreen extends StatefulWidget {
  const ChatScreen({super.key});

  @override
  State<ChatScreen> createState() => _ChatScreenState();
}

class _ChatScreenState extends State<ChatScreen> {
  final _messageController = TextEditingController();
  final _scrollController = ScrollController();
  bool _isSending = false;
  String? _errorMessage;

  String? get _currentUserId => AuthService().currentUser?.id;
  String? _partnerId;
  String? _coupleId;

  @override
  void initState() {
    super.initState();
    _initializeChatIds();
  }

  Future<void> _initializeChatIds() async {
    final currentUser = AuthService().currentUser;
    if (currentUser != null) {
      _partnerId = await _getPartnerId(currentUser.id);
      if (_partnerId != null) {
        _coupleId = _generateCoupleId(currentUser.id, _partnerId!);
        setState(() {});
      }
    }
  }

  Future<String?> _getPartnerId(String userId) async {
    return await AuthService().getPartnerId(userId);
  }

  String _generateCoupleId(String userId1, String userId2) {
    final ids = [userId1, userId2]..sort();
    return '${ids[0]}_${ids[1]}';
  }

  @override
  void dispose() {
    _messageController.dispose();
    _scrollController.dispose();
    super.dispose();
  }

  void _sendTextMessage() async {
    if (_messageController.text.trim().isEmpty || _isSending) return;
    setState(() { _isSending = true; _errorMessage = null; });
    try {
      await ChatService().sendTextMessage(
        senderId: _currentUserId!,
        receiverId: _partnerId!,
        content: _messageController.text.trim(),
        coupleId: _coupleId!,
      );
      _messageController.clear();
      _scrollToBottom();
    } catch (e) {
      setState(() { _errorMessage = e.toString(); });
    } finally {
      setState(() { _isSending = false; });
    }
  }

  void _sendImageMessage({bool isSnap = false}) async {
    if (_isSending) return;
    final picker = ImagePicker();
    final picked = await picker.pickImage(source: ImageSource.gallery);
    if (picked == null) return;
    setState(() { _isSending = true; _errorMessage = null; });
    try {
      await ChatService().sendImageMessage(
        senderId: _currentUserId!,
        receiverId: _partnerId!,
        imageFile: File(picked.path),
        coupleId: _coupleId!,
        isViewOnce: isSnap,
      );
      _scrollToBottom();
    } catch (e) {
      setState(() { _errorMessage = e.toString(); });
    } finally {
      setState(() { _isSending = false; });
    }
  }

  void _scrollToBottom() {
    Future.delayed(const Duration(milliseconds: 300), () {
      if (_scrollController.hasClients) {
        _scrollController.animateTo(
          _scrollController.position.maxScrollExtent,
          duration: const Duration(milliseconds: 300),
          curve: Curves.easeOut,
        );
      }
    });
  }

  Widget _buildMessageTile(MessageModel msg) {
    final isMe = msg.senderId == _currentUserId;
    if (msg.isSnap && msg.status != MessageStatus.viewed) {
      return ListTile(
        title: Text(isMe ? 'You sent a snap!' : 'Snap received!'),
        subtitle: isMe
            ? const Text('Tap to view (will disappear)')
            : const Text('Tap to view (will disappear)'),
        trailing: isMe ? null : Icon(Icons.visibility),
        onTap: isMe
            ? null
            : () async {
                await ChatService().markSnapAsViewed(msg.id);
                // Optionally show the image in a dialog
              },
      );
    }
    if (msg.type == MessageType.image || msg.type == MessageType.snap) {
      return ListTile(
        title: Text(isMe ? 'You' : 'Partner'),
        subtitle: Image.network(msg.mediaUrl ?? ''),
        trailing: Text(msg.timestamp.toLocal().toString().substring(11, 16)),
      );
    }
    return ListTile(
      title: Text(isMe ? 'You' : 'Partner'),
      subtitle: Text(msg.content),
      trailing: Text(msg.timestamp.toLocal().toString().substring(11, 16)),
    );
  }

  @override
  Widget build(BuildContext context) {
    if (_currentUserId == null || _partnerId == null || _coupleId == null) {
      return const Scaffold(
        body: Center(child: Text('User or couple not found.')),
      );
    }
    return Scaffold(
      appBar: AppBar(
        title: const Text('Chat'),
        actions: [
          IconButton(
            icon: const Icon(Icons.camera_alt),
            onPressed: () => _sendImageMessage(isSnap: true),
            tooltip: 'Send Snap (View Once)',
          ),
          IconButton(
            icon: const Icon(Icons.image),
            onPressed: _sendImageMessage,
            tooltip: 'Send Image',
          ),
        ],
      ),
      body: Column(
        children: [
          Expanded(
            child: StreamBuilder<List<MessageModel>>(
              stream: ChatService().getMessagesStream(_coupleId!),
              builder: (context, snapshot) {
                if (snapshot.connectionState == ConnectionState.waiting) {
                  return const Center(child: CircularProgressIndicator());
                }
                if (snapshot.hasError) {
                  return Center(child: Text('Error: ${snapshot.error}'));
                }
                final messages = snapshot.data ?? [];
                if (messages.isEmpty) {
                  return const Center(child: Text('No messages yet.'));
                }
                return ListView.builder(
                  controller: _scrollController,
                  itemCount: messages.length,
                  itemBuilder: (context, i) => _buildMessageTile(messages[i]),
                );
              },
            ),
          ),
          if (_errorMessage != null)
            Padding(
              padding: const EdgeInsets.all(8),
              child: Text(_errorMessage!, style: const TextStyle(color: Colors.red)),
            ),
          Padding(
            padding: const EdgeInsets.all(8),
            child: Row(
              children: [
                Expanded(
                  child: TextField(
                    controller: _messageController,
                    decoration: const InputDecoration(hintText: 'Type a message...'),
                    onSubmitted: (_) => _sendTextMessage(),
                  ),
                ),
                IconButton(
                  icon: _isSending
                      ? const CircularProgressIndicator()
                      : const Icon(Icons.send),
                  onPressed: _isSending ? null : _sendTextMessage,
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
