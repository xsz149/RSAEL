import 'dart:convert';

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:crypto/crypto.dart';
import 'package:flutter/material.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';

import '../models/user_model.dart';

class AuthService extends ChangeNotifier {
  final FirebaseFirestore _db = FirebaseFirestore.instance;
  final FlutterSecureStorage _storage = const FlutterSecureStorage();

  UserModel? currentUser;
  bool isLoading = false;
  bool twoFactorRequested = false;
  ThemeMode themeMode = ThemeMode.system;

  bool get isAuthenticated => currentUser != null;

  Future<void> restoreSession() async {
    final userId = await _storage.read(key: 'rasael_user_id');
    if (userId != null && userId.isNotEmpty) {
      final doc = await _db.collection('users').doc(userId).get();
      if (doc.exists) {
        currentUser = UserModel.fromMap(doc.id, doc.data()!);
        notifyListeners();
      }
    }
  }

  Future<String?> register(String username, String password) async {
    isLoading = true;
    notifyListeners();

    final sanitized = username.trim().toLowerCase();
    if (sanitized.isEmpty || sanitized.length < 3) {
      isLoading = false;
      notifyListeners();
      return 'اختر اسم مستخدم أطول من 3 أحرف.';
    }

    final existing = await _db.collection('users').where('username', isEqualTo: sanitized).limit(1).get();
    if (existing.docs.isNotEmpty) {
      isLoading = false;
      notifyListeners();
      return 'هذا الاسم مستخدم بالفعل. جرّب اسمًا آخر.';
    }

    final passwordHash = _hashPassword(password);
    final docRef = _db.collection('users').doc();
    final now = DateTime.now();
    final user = UserModel(
      id: docRef.id,
      username: sanitized,
      bio: 'مرحبًا بك في رسأل!',
      avatarUrl: '',
      streakDays: 0,
      lastUsernameChange: now,
      twoFactorEnabled: false,
      publicProfile: true,
      friends: [],
      lastInteractionAt: null,
    );

    await docRef.set({
      ...user.toMap(),
      'passwordHash': passwordHash,
      'createdAt': now,
      'lastActivity': now,
    });

    currentUser = user;
    await _storage.write(key: 'rasael_user_id', value: user.id);
    await _storage.write(key: 'rasael_username', value: user.username);
    isLoading = false;
    notifyListeners();
    return null;
  }

  Future<String?> login(String username, String password) async {
    isLoading = true;
    notifyListeners();

    final sanitized = username.trim().toLowerCase();
    final query = await _db.collection('users').where('username', isEqualTo: sanitized).limit(1).get();
    if (query.docs.isEmpty) {
      isLoading = false;
      notifyListeners();
      return 'اسم المستخدم غير موجود.';
    }

    final doc = query.docs.first;
    final storedHash = doc.data()['passwordHash'] as String? ?? '';
    final passwordHash = _hashPassword(password);
    if (storedHash != passwordHash) {
      isLoading = false;
      notifyListeners();
      return 'كلمة المرور غير صحيحة.';
    }

    currentUser = UserModel.fromMap(doc.id, doc.data());
    await _storage.write(key: 'rasael_user_id', value: doc.id);
    await _storage.write(key: 'rasael_username', value: sanitized);
    isLoading = false;
    notifyListeners();
    return null;
  }

  Future<void> signOut() async {
    currentUser = null;
    await _storage.delete(key: 'rasael_user_id');
    await _storage.delete(key: 'rasael_username');
    notifyListeners();
  }

  Future<String?> changeUsername(String newUsername) async {
    if (currentUser == null) {
      return 'يجب تسجيل الدخول أولاً.';
    }

    final sanitized = newUsername.trim().toLowerCase();
    if (sanitized.isEmpty || sanitized.length < 3) {
      return 'اختر اسم مستخدم أطول من 3 أحرف.';
    }

    final now = DateTime.now();
    final lastChange = currentUser!.lastUsernameChange;
    if (lastChange != null && now.difference(lastChange).inDays < 30) {
      return 'يمكنك تغيير الاسم مرة واحدة كل 30 يومًا.';
    }

    final existing = await _db.collection('users').where('username', isEqualTo: sanitized).limit(1).get();
    if (existing.docs.isNotEmpty) {
      return 'هذا الاسم مستخدم بالفعل.';
    }

    await _db.collection('users').doc(currentUser!.id).update({
      'username': sanitized,
      'lastUsernameChange': now,
    });

    currentUser = UserModel(
      id: currentUser!.id,
      username: sanitized,
      bio: currentUser!.bio,
      avatarUrl: currentUser!.avatarUrl,
      streakDays: currentUser!.streakDays,
      lastUsernameChange: now,
      twoFactorEnabled: currentUser!.twoFactorEnabled,
      publicProfile: currentUser!.publicProfile,
      friends: currentUser!.friends,
      lastInteractionAt: currentUser!.lastInteractionAt,
    );

    await _storage.write(key: 'rasael_username', value: sanitized);
    notifyListeners();
    return null;
  }

  String _hashPassword(String password) {
    final bytes = utf8.encode(password);
    return sha256.convert(bytes).toString();
  }
}
