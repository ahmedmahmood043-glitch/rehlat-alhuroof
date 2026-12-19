import 'package:flutter/material.dart';

import '../data/letters.dart';
import '../services/progress.dart';
import '../widgets/exercises.dart';
import 'session_screen.dart';

/// مراجعة نهاية الوحدة: صور وكلمات، واصطياد حرف، واستماع، وكتابة.
class UnitReviewScreen extends StatefulWidget {
  final int unit;
  const UnitReviewScreen({super.key, required this.unit});
  @override
  State<UnitReviewScreen> createState() => _UnitReviewScreenState();
}

class _UnitReviewScreenState extends State<UnitReviewScreen> {
  int get unit => widget.unit;
  late final List<Letter> letters = lettersOfUnit(unit);
  late final List<Letter> pool = Progress.instance.learnedLetters;
  late final List<Letter> pictureTargets = [...letters]..shuffle();
  late final List<Letter> listenTargets = [...letters]..shuffle();
  late final Letter catchTarget = ([...letters]..shuffle()).first;
  late final Letter traceTarget = ([...letters]..shuffle()).first;

  @override
  Widget build(BuildContext context) {
    return SessionScreen(
      title: 'مراجعة الوحدة $unit',
      doneText: 'أنهيتَ الوحدة $unit!',
      stages: [
        (k, done) => PictureMatchExercise(key: k, targets: pictureTargets, pool: pool, onDone: done),
        (k, done) => CatchLetterExercise(key: k, target: catchTarget, pool: pool, onDone: done),
        (k, done) => ListenChooseExercise(key: k, targets: listenTargets, pool: pool, onDone: done),
        (k, done) => TraceExercise(
            key: k, glyph: traceTarget.char, attempts: 2, onDone: done, title: 'اكتب حرف ${traceTarget.name}'),
      ],
      onFinish: (results) {
        final c = results.fold<int>(0, (a, r) => a + r.$1);
        final t = results.fold<int>(0, (a, r) => a + r.$2);
        Progress.instance.completeUnitReview(unit, t == 0 ? 1 : c / t);
        return starsFor(c, t);
      },
    );
  }
}
