import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../models/chat_model.dart';
import '../services/auth_service.dart';
import '../services/chat_service.dart';
import '../services/streak_service.dart';
import 'chat_screen.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  final TextEditingController _friendController = TextEditingController();
  String _statusMessage = '';

  @override
  void dispose() {
    _friendController.dispose();
    super.dispose();
  }

  Future<void> _inviteFriend(BuildContext context) async {
    final username = _friendController.text.trim();
    if (username.isEmpty) {
      setState(() => _statusMessage = 'اكتب اسم المستخدم لإرسال طلب صداقة.');
      return;
    }

    final auth = context.read<AuthService>();
    final chatService = context.read<ChatService>();
    await chatService.sendFriendRequest(from: auth.currentUser!.username, to: username);
    setState(() {
      _statusMessage = 'تم إرسال طلب الصداقة إلى $username.';
      _friendController.clear();
    });
  }

  @override
  Widget build(BuildContext context) {
    final auth = context.watch<AuthService>();
    final user = auth.currentUser;
    final streak = context.watch<StreakService>();

    if (user == null) {
      return const Scaffold(body: Center(child: CircularProgressIndicator()));
    }

    return Scaffold(
      appBar: AppBar(
        title: const Text('رسأل'),
        actions: [
          IconButton(
            onPressed: () => auth.signOut(),
            icon: const Icon(Icons.logout),
            tooltip: 'تسجيل الخروج',
          ),
        ],
      ),
      body: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('مرحباً، ${user.username}', style: Theme.of(context).textTheme.headlineSmall),
            const SizedBox(height: 8),
            Card(
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Row(
                  children: [
                    CircleAvatar(radius: 30, backgroundColor: streak.badgeColor(user.streakDays), child: Text(user.username.substring(0, 1).toUpperCase())),
                    const SizedBox(width: 16),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(streak.badgeText(user.streakDays), style: Theme.of(context).textTheme.titleMedium),
                          const SizedBox(height: 8),
                          Text(user.bio, style: Theme.of(context).textTheme.bodyMedium),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 16),
            const Text('المحادثات النشطة', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
            const SizedBox(height: 8),
            Expanded(
              child: StreamBuilder<List<ChatPreview>>(
                stream: context.read<ChatService>().previewsFor(user.username),
                builder: (context, snapshot) {
                  if (snapshot.connectionState == ConnectionState.waiting) {
                    return const Center(child: CircularProgressIndicator());
                  }
                  final previews = snapshot.data ?? [];
                  if (previews.isEmpty) {
                    return const Center(child: Text('لا توجد محادثات حالياً. ابدأ بدعوة صديق.'));
                  }
                  return ListView.builder(
                    itemCount: previews.length,
                    itemBuilder: (context, index) {
                      final preview = previews[index];
                      final partner = preview.participants.firstWhere((name) => name != user.username, orElse: () => user.username);
                      return Card(
                        child: ListTile(
                          title: Text(partner),
                          subtitle: Text(preview.lastMessage),
                          trailing: Chip(label: Text('${preview.streakDays} يوم')),
                          onTap: () {
                            final chatId = preview.chatId;
                            Navigator.push(
                              context,
                              MaterialPageRoute(
                                builder: (context) => ChatScreen(chatId: chatId, partner: partner),
                              ),
                            );
                          },
                        ),
                      );
                    },
                  );
                },
              ),
            ),
            const SizedBox(height: 12),
            Card(
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    const Text('أضف صديق', style: TextStyle(fontWeight: FontWeight.bold)),
                    const SizedBox(height: 12),
                    TextField(
                      controller: _friendController,
                      decoration: const InputDecoration(
                        labelText: 'اسم المستخدم',
                        prefixIcon: Icon(Icons.person_add),
                      ),
                    ),
                    const SizedBox(height: 12),
                    FilledButton.tonal(
                      onPressed: () => _inviteFriend(context),
                      child: const Text('إرسال طلب صداقة'),
                    ),
                    if (_statusMessage.isNotEmpty) ...[
                      const SizedBox(height: 12),
                      Text(_statusMessage, style: const TextStyle(color: Colors.green)),
                    ],
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
