import 'package:flutter/material.dart';

import '../services/progress.dart';

class BadgeDef {
  final String title;
  final IconData icon;
  final String hint; // كيف تُكسب
  final bool Function(Progress p) earned;
  const BadgeDef(this.title, this.icon, this.hint, this.earned);
}

final List<BadgeDef> kBadges = [
  BadgeDef('أول حرف', Icons.looks_one_rounded, 'أكمل درس أول حرف', (p) => p.lessonsDone >= 1),
  BadgeDef('٣ أيام متتالية', Icons.local_fire_department_rounded, 'تعلّم ٣ أيام متتالية', (p) => p.streak >= 3),
  BadgeDef('كاتب ماهر', Icons.edit_rounded, 'اكتب ١٠ حروف بثلاث نجوم', (p) => p.perfectTraces >= 10),
  BadgeDef('الأذن الذكية', Icons.hearing_rounded, '٥٠ إجابة صحيحة في الاستماع', (p) => p.correctListens >= 50),
  BadgeDef('الوحدة الأولى', Icons.flag_rounded, 'أكمل مراجعة الوحدة الأولى', (p) => p.isUnitReviewDone(1)),
  BadgeDef('عشرة حروف', Icons.filter_9_plus_rounded, 'أكمل ١٠ حروف', (p) => p.lessonsDone >= 10),
  BadgeDef('أسبوع كامل', Icons.calendar_month_rounded, 'تعلّم ٧ أيام متتالية', (p) => p.streak >= 7),
  BadgeDef('نصف الطريق', Icons.hiking_rounded, 'أكمل ١٤ حرفاً', (p) => p.lessonsDone >= 14),
  BadgeDef('بطل الحروف', Icons.emoji_events_rounded, 'أكمل الحروف الـ٢٨ كلها', (p) => p.lessonsDone >= 28),
];
