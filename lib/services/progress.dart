import 'dart:async';
import 'dart:convert';
import 'dart:math' as math;

import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../data/letters.dart';

String dayKey(DateTime d) =>
    '${d.year.toString().padLeft(4, '0')}-${d.month.toString().padLeft(2, '0')}-${d.day.toString().padLeft(2, '0')}';

String todayKey() => dayKey(DateTime.now());

DateTime parseDay(String k) {
  final p = k.split('-').map(int.parse).toList();
  return DateTime(p[0], p[1], p[2]);
}

/// فترات المراجعة المتباعدة بالأيام.
const List<int> kReviewIntervals = [1, 3, 7, 14, 30];

/// كل ما يحفظه التطبيق عن تقدّم الطفل، محفوظ على الجهاز نفسه.
class Progress extends ChangeNotifier {
  Progress._();
  static final Progress instance = Progress._();

  static const _key = 'progress_v1';
  SharedPreferences? _prefs;
  Timer? _saveTimer;

  // الملف الشخصي
  bool onboarded = false;
  String childName = '';
  int childAge = 5;
  int avatar = 0;

  // التقدّم
  int lessonsDone = 0; // عدد دروس الحروف المكتملة بالترتيب
  Map<String, int> letterStars = {};
  Map<String, List<String>> goodSessions = {};
  Map<String, String> reviewDue = {};
  Map<String, int> reviewStep = {};
  Map<String, int> mistakes = {};
  Map<String, int> confusions = {}; // "target>chosen"
  Set<int> unitReviewsDone = {};
  int totalStars = 0;
  int perfectTraces = 0;
  int correctListens = 0;
  Map<String, int> dailySeconds = {};

  // الإعدادات
  int sessionMinutes = 10;
  bool soundOn = true;
  String restShownDay = '';

  Future<void> load() async {
    _prefs = await SharedPreferences.getInstance();
    final raw = _prefs!.getString(_key);
    if (raw == null) return;
    try {
      final m = jsonDecode(raw) as Map<String, dynamic>;
      onboarded = m['onboarded'] ?? false;
      childName = m['childName'] ?? '';
      childAge = m['childAge'] ?? 5;
      avatar = m['avatar'] ?? 0;
      lessonsDone = m['lessonsDone'] ?? 0;
      letterStars = Map<String, int>.from(m['letterStars'] ?? {});
      goodSessions = (m['goodSessions'] as Map<String, dynamic>? ?? {})
          .map((k, v) => MapEntry(k, List<String>.from(v)));
      reviewDue = Map<String, String>.from(m['reviewDue'] ?? {});
      reviewStep = Map<String, int>.from(m['reviewStep'] ?? {});
      mistakes = Map<String, int>.from(m['mistakes'] ?? {});
      confusions = Map<String, int>.from(m['confusions'] ?? {});
      unitReviewsDone = Set<int>.from(m['unitReviewsDone'] ?? []);
      totalStars = m['totalStars'] ?? 0;
      perfectTraces = m['perfectTraces'] ?? 0;
      correctListens = m['correctListens'] ?? 0;
      dailySeconds = Map<String, int>.from(m['dailySeconds'] ?? {});
      sessionMinutes = m['sessionMinutes'] ?? 10;
      soundOn = m['soundOn'] ?? true;
      restShownDay = m['restShownDay'] ?? '';
    } catch (e) {
      debugPrint('Progress load failed: $e');
    }
  }

  Map<String, dynamic> _toJson() => {
        'onboarded': onboarded,
        'childName': childName,
        'childAge': childAge,
        'avatar': avatar,
        'lessonsDone': lessonsDone,
        'letterStars': letterStars,
        'goodSessions': goodSessions,
        'reviewDue': reviewDue,
        'reviewStep': reviewStep,
        'mistakes': mistakes,
        'confusions': confusions,
        'unitReviewsDone': unitReviewsDone.toList(),
        'totalStars': totalStars,
        'perfectTraces': perfectTraces,
        'correctListens': correctListens,
        'dailySeconds': dailySeconds,
        'sessionMinutes': sessionMinutes,
        'soundOn': soundOn,
        'restShownDay': restShownDay,
      };

  void _changed() {
    notifyListeners();
    _saveTimer?.cancel();
    _saveTimer = Timer(const Duration(milliseconds: 400), saveNow);
  }

  Future<void> saveNow() async {
    _saveTimer?.cancel();
    await _prefs?.setString(_key, jsonEncode(_toJson()));
  }

  // ---------- الملف الشخصي والإعدادات ----------

  void setProfile({required String name, required int age, required int avatarIndex}) {
    childName = name;
    childAge = age;
    avatar = avatarIndex;
    onboarded = true;
    _changed();
  }

  void setSessionMinutes(int m) {
    sessionMinutes = m;
    _changed();
  }

  void setSoundOn(bool v) {
    soundOn = v;
    _changed();
  }

  void markRestShown() {
    restShownDay = todayKey();
    _changed();
  }

  Future<void> resetAll() async {
    final name = childName, age = childAge, av = avatar;
    lessonsDone = 0;
    letterStars = {};
    goodSessions = {};
    reviewDue = {};
    reviewStep = {};
    mistakes = {};
    confusions = {};
    unitReviewsDone = {};
    totalStars = 0;
    perfectTraces = 0;
    correctListens = 0;
    dailySeconds = {};
    restShownDay = '';
    childName = name;
    childAge = age;
    avatar = av;
    _changed();
    await saveNow();
  }

  // ---------- حالة الحروف ----------

  bool isLessonDone(Letter l) => l.index < lessonsDone;
  bool isCurrent(Letter l) => l.index == lessonsDone;
  bool isUnlocked(Letter l) => l.index <= lessonsDone;
  int starsOf(Letter l) => letterStars[l.id] ?? 0;
  bool isMastered(Letter l) => (goodSessions[l.id]?.length ?? 0) >= 3;
  int get masteredCount => kLetters.where(isMastered).length;

  List<Letter> get learnedLetters => kLetters.where(isLessonDone).toList();

  /// مراجعة الوحدة متاحة بعد إكمال حروفها الأربعة.
  bool isUnitReviewUnlocked(int unit) => lessonsDone >= unit * 4;
  bool isUnitReviewDone(int unit) => unitReviewsDone.contains(unit);

  void _addGoodSession(String id) {
    final list = goodSessions.putIfAbsent(id, () => []);
    final t = todayKey();
    if (!list.contains(t)) list.add(t);
  }

  void _scheduleReview(String id, {required bool success}) {
    int step = reviewStep[id] ?? 0;
    step = success ? math.min(step + 1, kReviewIntervals.length - 1) : 0;
    reviewStep[id] = step;
    final due = DateTime.now().add(Duration(days: kReviewIntervals[step]));
    reviewDue[id] = dayKey(due);
  }

  /// يُستدعى في نهاية درس الحرف. [accuracy] بين 0 و1.
  int completeLesson(Letter l, double accuracy) {
    final stars = accuracy >= 0.9 ? 3 : (accuracy >= 0.7 ? 2 : 1);
    final prev = letterStars[l.id] ?? 0;
    if (stars > prev) {
      totalStars += stars - prev;
      letterStars[l.id] = stars;
    }
    if (accuracy >= 0.8) _addGoodSession(l.id);
    if (l.index == lessonsDone && lessonsDone < kLetters.length) lessonsDone++;
    reviewStep[l.id] = 0;
    reviewDue[l.id] = dayKey(DateTime.now().add(const Duration(days: 1)));
    _changed();
    return stars;
  }

  void completeUnitReview(int unit, double accuracy) {
    if (!unitReviewsDone.contains(unit)) {
      unitReviewsDone.add(unit);
      totalStars += accuracy >= 0.8 ? 3 : 1;
    }
    _changed();
  }

  /// يسجّل إجابة في أي لعبة أو تمرين.
  void recordAnswer({required Letter target, Letter? chosen, required bool correct, bool listening = false}) {
    if (correct) {
      if (listening) correctListens++;
    } else {
      mistakes[target.id] = (mistakes[target.id] ?? 0) + 1;
      if (chosen != null && chosen.id != target.id) {
        final k = '${target.id}>${chosen.id}';
        confusions[k] = (confusions[k] ?? 0) + 1;
      }
    }
    _changed();
  }

  void recordTrace(int stars) {
    if (stars >= 3) perfectTraces++;
    _changed();
  }

  void addStars(int n) {
    totalStars += n;
    _changed();
  }

  // ---------- المراجعة المتباعدة ----------

  List<Letter> dueReviews() {
    final today = DateTime.now();
    final t = DateTime(today.year, today.month, today.day);
    final due = learnedLetters.where((l) {
      final d = reviewDue[l.id];
      return d != null && !parseDay(d).isAfter(t);
    }).toList();
    due.sort((a, b) => (reviewDue[a.id]!).compareTo(reviewDue[b.id]!));
    return due;
  }

  /// نتيجة مراجعة حرف واحد في جلسة المراجعة.
  void completeReview(Letter l, double accuracy) {
    final ok = accuracy >= 0.8;
    if (ok) _addGoodSession(l.id);
    _scheduleReview(l.id, success: ok);
    _changed();
  }

  // ---------- الوقت والأيام ----------

  void addSeconds(int s) {
    final k = todayKey();
    dailySeconds[k] = (dailySeconds[k] ?? 0) + s;
    _changed();
  }

  int minutesOn(DateTime d) => ((dailySeconds[dayKey(d)] ?? 0) / 60).round();
  int get minutesToday => minutesOn(DateTime.now());

  int get minutesThisWeek {
    int total = 0;
    for (int i = 0; i < 7; i++) {
      total += minutesOn(DateTime.now().subtract(Duration(days: i)));
    }
    return total;
  }

  bool activeOn(DateTime d) => (dailySeconds[dayKey(d)] ?? 0) >= 60;

  int get streak {
    var d = DateTime.now();
    if (!activeOn(d)) d = d.subtract(const Duration(days: 1));
    int n = 0;
    while (activeOn(d)) {
      n++;
      d = d.subtract(const Duration(days: 1));
    }
    return n;
  }

  bool get sessionLimitReached =>
      minutesToday >= sessionMinutes && restShownDay != todayKey();

  /// الحروف التي يتعثّر فيها الطفل أكثر من غيرها.
  List<MapEntry<Letter, String>> weakLetters({int max = 3}) {
    final entries = mistakes.entries.where((e) => e.value >= 2).toList()
      ..sort((a, b) => b.value.compareTo(a.value));
    final out = <MapEntry<Letter, String>>[];
    for (final e in entries.take(max)) {
      final l = kLetterById[e.key];
      if (l == null) continue;
      String? withId;
      int best = 0;
      confusions.forEach((k, v) {
        final p = k.split('>');
        if (p[0] == l.id && v > best) {
          best = v;
          withId = p[1];
        }
      });
      final other = withId == null ? null : kLetterById[withId!];
      final desc = other != null
          ? 'يخلط بينه وبين حرف ${other.name} ($best مرات)'
          : 'أخطأ فيه ${e.value} مرات';
      out.add(MapEntry(l, desc));
    }
    return out;
  }
}
