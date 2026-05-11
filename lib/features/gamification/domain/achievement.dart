import 'package:flutter/material.dart';

enum AchievementType {
  budgetMaster,
  saver,
  transactionPro,
  frugal,
  earlyBird,
  consistent,
}

class Achievement {
  final String id;
  final String nameKey;
  final String descriptionKey;
  final IconData icon;
  final Color color;
  final AchievementType type;
  final bool isUnlocked;
  final DateTime? unlockedAt;
  final double progress; // 0.0 to 1.0

  const Achievement({
    required this.id,
    required this.nameKey,
    required this.descriptionKey,
    required this.icon,
    required this.color,
    required this.type,
    this.isUnlocked = false,
    this.unlockedAt,
    this.progress = 0.0,
  });

  Achievement copyWith({
    bool? isUnlocked,
    DateTime? unlockedAt,
    double? progress,
  }) {
    return Achievement(
      id: id,
      nameKey: nameKey,
      descriptionKey: descriptionKey,
      icon: icon,
      color: color,
      type: type,
      isUnlocked: isUnlocked ?? this.isUnlocked,
      unlockedAt: unlockedAt ?? this.unlockedAt,
      progress: progress ?? this.progress,
    );
  }
}
