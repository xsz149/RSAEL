import 'package:cloud_firestore/cloud_firestore.dart';

class UserModel {
  final String id;
  final String username;
  final String bio;
  final String avatarUrl;
  final int streakDays;
  final DateTime? lastUsernameChange;
  final bool twoFactorEnabled;
  final bool publicProfile;
  final List<String> friends;
  final DateTime? lastInteractionAt;

  UserModel({
    required this.id,
    required this.username,
    this.bio = '',
    this.avatarUrl = '',
    this.streakDays = 0,
    this.lastUsernameChange,
    this.twoFactorEnabled = false,
    this.publicProfile = true,
    this.friends = const [],
    this.lastInteractionAt,
  });

  factory UserModel.fromMap(String id, Map<String, dynamic> data) {
    return UserModel(
      id: id,
      username: data['username'] as String? ?? '',
      bio: data['bio'] as String? ?? '',
      avatarUrl: data['avatarUrl'] as String? ?? '',
      streakDays: (data['streakDays'] as int?) ?? 0,
      lastUsernameChange: (data['lastUsernameChange'] as Timestamp?)?.toDate(),
      twoFactorEnabled: data['twoFactorEnabled'] as bool? ?? false,
      publicProfile: data['publicProfile'] as bool? ?? true,
      friends: List<String>.from(data['friends'] as List<dynamic>? ?? []),
      lastInteractionAt: (data['lastInteractionAt'] as Timestamp?)?.toDate(),
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'username': username,
      'bio': bio,
      'avatarUrl': avatarUrl,
      'streakDays': streakDays,
      'lastUsernameChange': lastUsernameChange,
      'twoFactorEnabled': twoFactorEnabled,
      'publicProfile': publicProfile,
      'friends': friends,
      'lastInteractionAt': lastInteractionAt,
    };
  }
}
