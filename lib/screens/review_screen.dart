import 'package:flutter/material.dart';

import '../data/letters.dart';
import '../services/progress.dart';
import '../widgets/exercises.dart';
import 'session_screen.dart';

/// المراجعة اليومية المتباعدة: لكل حرف سؤالا استماع ومحاولة كتابة.
class ReviewScreen extends StatelessWidget {
  final List<Letter> letters;
  const ReviewScreen({super.key, required this.letters});

  @override
  Widget build(BuildContext context) {
    final stages = <StageBuilder>[];
    for (final l in letters) {
      stages.add((k, done) => ListenChooseExercise(key: k, targets: [l, l], onDone: done));
      stages.add((k, done) => TraceExercise(key: k, glyph: l.char, attempts: 1, onDone: done, title: 'اكتب حرف ${l.name}'));
    }
    return SessionScreen(
      title: 'مراجعة اليوم',
      doneText: 'راجعتَ حروفك، أحسنت!',
      stages: stages,
      onFinish: (results) {
        int c = 0, t = 0;
        for (int i = 0; i < letters.length; i++) {
          final listen = results[i * 2];
          final trace = results[i * 2 + 1];
          final lc = listen.$1 + trace.$1;
          final lt = listen.$2 + trace.$2;
          c += lc;
          t += lt;
          Progress.instance.completeReview(letters[i], lt == 0 ? 1 : lc / lt);
        }
        final stars = starsFor(c, t);
        Progress.instance.addStars(1);
        return stars;
      },
    );
  }
}
