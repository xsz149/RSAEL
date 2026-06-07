import 'package:cloud_firestore/cloud_firestore.dart';

class MessageModel {
  final String id;
  final String sender;
  final String text;
  final DateTime createdAt;
  final String type;
  final Map<String, int> reactions;
  final String? replyTo;

  MessageModel({
    required this.id,
    required this.sender,
    required this.text,
    required this.createdAt,
    this.type = 'text',
    this.reactions = const {},
    this.replyTo,
  });

  factory MessageModel.fromMap(String id, Map<String, dynamic> data) {
    return MessageModel(
      id: id,
      sender: data['sender'] as String? ?? '',
      text: data['text'] as String? ?? '',
      createdAt: (data['createdAt'] as Timestamp?)?.toDate() ?? DateTime.now(),
      type: data['type'] as String? ?? 'text',
      reactions: Map<String, int>.from(data['reactions'] as Map<String, dynamic>? ?? {}),
      replyTo: data['replyTo'] as String?,
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'sender': sender,
      'text': text,
      'createdAt': createdAt,
      'type': type,
      'reactions': reactions,
      'replyTo': replyTo,
    };
  }
}
