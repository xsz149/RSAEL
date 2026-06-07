import 'package:cloud_firestore/cloud_firestore.dart';

import '../models/chat_model.dart';
import '../models/message_model.dart';

class ChatService {
  final FirebaseFirestore _db = FirebaseFirestore.instance;

  String makeChatId(String first, String second) {
    final participants = [first.trim().toLowerCase(), second.trim().toLowerCase()];
    participants.sort();
    return participants.join('_');
  }

  Stream<List<MessageModel>> messagesStream(String chatId) {
    return _db
        .collection('chats')
        .doc(chatId)
        .collection('messages')
        .orderBy('createdAt', descending: false)
        .snapshots()
        .map((snapshot) => snapshot.docs
            .map((doc) => MessageModel.fromMap(doc.id, doc.data()))
            .toList());
  }

  Stream<List<ChatPreview>> previewsFor(String username) {
    return _db
        .collection('chats')
        .where('participants', arrayContains: username.trim().toLowerCase())
        .orderBy('lastActivity', descending: true)
        .snapshots()
        .map((snapshot) => snapshot.docs
            .map((doc) => ChatPreview.fromMap(doc.id, doc.data()))
            .toList());
  }

  Future<void> sendMessage({
    required String chatId,
    required String sender,
    required String recipient,
    required String text,
    String type = 'text',
  }) async {
    final now = DateTime.now();
    final messageRef = _db.collection('chats').doc(chatId).collection('messages').doc();
    await messageRef.set({
      'sender': sender,
      'text': text,
      'type': type,
      'createdAt': Timestamp.fromDate(now),
      'reactions': <String, int>{},
    });

    await _db.collection('chats').doc(chatId).set({
      'participants': [sender, recipient],
      'lastMessage': text,
      'lastActivity': Timestamp.fromDate(now),
    }, SetOptions(merge: true));

    await _updateStreak(chatId, sender, recipient, now);
  }

  Future<void> _updateStreak(String chatId, String sender, String recipient, DateTime now) async {
    final streakRef = _db.collection('streaks').doc(chatId);
    final snapshot = await streakRef.get();
    int streakDays = 1;
    if (snapshot.exists) {
      final data = snapshot.data()!;
      final lastInteraction = (data['lastInteractionAt'] as Timestamp?)?.toDate();
      final previous = (data['streakDays'] as int?) ?? 0;
      if (lastInteraction != null && now.difference(lastInteraction) <= const Duration(hours: 24)) {
        streakDays = previous + 1;
      }
    }

    await streakRef.set({
      'participants': [sender, recipient],
      'lastInteractionAt': Timestamp.fromDate(now),
      'streakDays': streakDays,
      'expiresAt': Timestamp.fromDate(now.add(const Duration(hours: 24))),
      'updatedAt': Timestamp.fromDate(now),
    }, SetOptions(merge: true));
  }

  Future<void> sendFriendRequest({
    required String from,
    required String to,
  }) async {
    final requestId = '${from.trim().toLowerCase()}_$to';
    await _db.collection('friend_requests').doc(requestId).set({
      'from': from.trim().toLowerCase(),
      'to': to.trim().toLowerCase(),
      'createdAt': Timestamp.now(),
      'status': 'pending',
    });
  }
}
