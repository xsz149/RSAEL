import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../models/message_model.dart';
import '../services/auth_service.dart';
import '../services/chat_service.dart';
import '../services/streak_service.dart';

class ChatScreen extends StatefulWidget {
  final String chatId;
  final String partner;

  const ChatScreen({super.key, required this.chatId, required this.partner});

  @override
  State<ChatScreen> createState() => _ChatScreenState();
}

class _ChatScreenState extends State<ChatScreen> {
  final TextEditingController _inputController = TextEditingController();
  final ScrollController _scrollController = ScrollController();

  @override
  void dispose() {
    _inputController.dispose();
    _scrollController.dispose();
    super.dispose();
  }

  Future<void> _sendMessage() async {
    final text = _inputController.text.trim();
    if (text.isEmpty) return;
    final auth = context.read<AuthService>();
    final chatService = context.read<ChatService>();
    final sender = auth.currentUser?.username ?? '';
    await chatService.sendMessage(
      chatId: widget.chatId,
      sender: sender,
      recipient: widget.partner,
      text: text,
    );
    _inputController.clear();
    Future.delayed(const Duration(milliseconds: 120), () {
      if (_scrollController.hasClients) {
        _scrollController.animateTo(
          _scrollController.position.maxScrollExtent,
          duration: const Duration(milliseconds: 250),
          curve: Curves.easeOut,
        );
      }
    });
  }

  Widget _buildMessageBubble(MessageModel message, bool isMe) {
    return Align(
      alignment: isMe ? Alignment.centerRight : Alignment.centerLeft,
      child: Container(
        margin: const EdgeInsets.symmetric(vertical: 6, horizontal: 12),
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
        decoration: BoxDecoration(
          color: isMe ? const Color(0xFF8B5CF6) : const Color(0xFF2D1646),
          borderRadius: BorderRadius.circular(20),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            if (!isMe)
              Text(message.sender, style: const TextStyle(fontWeight: FontWeight.bold, color: Colors.white70)),
            Text(message.text, style: const TextStyle(color: Colors.white, fontSize: 16)),
            const SizedBox(height: 6),
            Text(
              _formatTime(message.createdAt),
              style: const TextStyle(fontSize: 11, color: Colors.white60),
            ),
          ],
        ),
      ),
    );
  }

  static String _formatTime(DateTime datetime) {
    return '${datetime.hour.toString().padLeft(2, '0')}:${datetime.minute.toString().padLeft(2, '0')}';
  }

  @override
  Widget build(BuildContext context) {
    final auth = context.watch<AuthService>();
    final streak = context.watch<StreakService>();
    final chatService = context.read<ChatService>();
    final user = auth.currentUser;

    if (user == null) {
      return const Scaffold(body: Center(child: CircularProgressIndicator()));
    }

    return Scaffold(
      appBar: AppBar(
        title: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(widget.partner),
            const SizedBox(height: 4),
            StreamBuilder<DocumentSnapshot<Map<String, dynamic>>>(
              stream: FirebaseFirestore.instance.collection('streaks').doc(widget.chatId).snapshots(),
              builder: (context, snapshot) {
                if (!snapshot.hasData || !snapshot.data!.exists) {
                  return const Text('ابدأ المحادثة لتحافظ على الستريك', style: TextStyle(fontSize: 12));
                }
                final data = snapshot.data!.data()!;
                final streakDays = (data['streakDays'] as int?) ?? 0;
                final expiresAt = (data['expiresAt'] as Timestamp?)?.toDate();
                final remaining = expiresAt != null ? expiresAt.difference(DateTime.now()) : Duration.zero;
                return Text(
                  'ستريك ${streak.badgeText(streakDays)} - ينتهي خلال ${streak.countdownLabel(remaining.isNegative ? Duration.zero : remaining)}',
                  style: const TextStyle(fontSize: 12),
                );
              },
            ),
          ],
        ),
      ),
      body: Column(
        children: [
          Expanded(
            child: StreamBuilder<List<MessageModel>>(
              stream: chatService.messagesStream(widget.chatId),
              builder: (context, snapshot) {
                if (snapshot.connectionState == ConnectionState.waiting) {
                  return const Center(child: CircularProgressIndicator());
                }
                final messages = snapshot.data ?? [];
                if (messages.isEmpty) {
                  return Center(
                    child: Text('ابدأ المحادثة مع ${widget.partner} للحفاظ على ستريك جديد!', style: Theme.of(context).textTheme.bodyLarge),
                  );
                }
                return ListView.builder(
                  controller: _scrollController,
                  itemCount: messages.length,
                  itemBuilder: (context, index) {
                    final message = messages[index];
                    final isMe = message.sender == user.username;
                    return _buildMessageBubble(message, isMe);
                  },
                );
              },
            ),
          ),
          SafeArea(
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
              child: Row(
                children: [
                  Expanded(
                    child: TextField(
                      controller: _inputController,
                      decoration: const InputDecoration(
                        hintText: 'اكتب رسالة...',
                        border: OutlineInputBorder(borderRadius: BorderRadius.all(Radius.circular(16))),
                      ),
                      textInputAction: TextInputAction.send,
                      onSubmitted: (_) => _sendMessage(),
                    ),
                  ),
                  const SizedBox(width: 10),
                  FloatingActionButton(
                    onPressed: _sendMessage,
                    child: const Icon(Icons.send),
                    mini: true,
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}
