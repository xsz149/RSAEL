import 'package:cloud_firestore/cloud_firestore.dart';

class ChatPreview {
  final String chatId;
  final List<String> participants;
  final String lastMessage;
  final DateTime lastActivity;
  final int streakDays;
  final DateTime? expiresAt;

  ChatPreview({
    required this.chatId,
    required this.participants,
    required this.lastMessage,
    required this.lastActivity,
    this.streakDays = 0,
    this.expiresAt,
  });

  factory ChatPreview.fromMap(String chatId, Map<String, dynamic> data) {
    return ChatPreview(
      chatId: chatId,
      participants: List<String>.from(data['participants'] as List<dynamic>? ?? []),
      lastMessage: data['lastMessage'] as String? ?? '',
      lastActivity: (data['lastActivity'] as Timestamp?)?.toDate() ?? DateTime.now(),
      streakDays: (data['streakDays'] as int?) ?? 0,
      expiresAt: (data['expiresAt'] as Timestamp?)?.toDate(),
    );
  }
}
