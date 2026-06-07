import 'package:flutter/material.dart';

class StreakLevel {
  final int minDays;
  final String label;
  final Color color;
  final String effect;

  const StreakLevel({
    required this.minDays,
    required this.label,
    required this.color,
    required this.effect,
  });
}

class StreakService extends ChangeNotifier {
  final List<StreakLevel> levels = const [
    StreakLevel(minDays: 0, label: '🔥 نار', color: Color(0xFFFB923C), effect: 'Orange Flame'),
    StreakLevel(minDays: 50, label: '💎 بلور أزرق', color: Color(0xFF60A5FA), effect: 'Blue Crystal Flame'),
    StreakLevel(minDays: 100, label: '⚡ برق بنفسجي', color: Color(0xFFA78BFA), effect: 'Purple Electric Flame'),
    StreakLevel(minDays: 150, label: '🌟 نجمة ذهبية', color: Color(0xFFFACC15), effect: 'Golden Star Flame'),
    StreakLevel(minDays: 200, label: '🌌 مجرة', color: Color(0xFF7C3AED), effect: 'Galaxy Flame'),
    StreakLevel(minDays: 250, label: '👑 تاج ملكي', color: Color(0xFFF59E0B), effect: 'Royal Crown Flame'),
    StreakLevel(minDays: 300, label: '🏆 أسطورة', color: Color(0xFFF43F5E), effect: 'Legendary Flame'),
    StreakLevel(minDays: 500, label: '🚀 لا نهائي', color: Color(0xFF22C55E), effect: 'Cosmic Infinite Flame'),
  ];

  StreakLevel badgeFor(int days) {
    StreakLevel selected = levels.first;
    for (final level in levels) {
      if (days >= level.minDays) {
        selected = level;
      }
    }
    return selected;
  }

  String badgeText(int days) {
    final level = badgeFor(days);
    return '${level.label} · $days يومًا';
  }

  Color badgeColor(int days) => badgeFor(days).color;

  String countdownLabel(Duration countdown) {
    final hours = countdown.inHours.remainder(24).toString().padLeft(2, '0');
    final minutes = countdown.inMinutes.remainder(60).toString().padLeft(2, '0');
    final seconds = countdown.inSeconds.remainder(60).toString().padLeft(2, '0');
    return '$hours:$minutes:$seconds';
  }
}
