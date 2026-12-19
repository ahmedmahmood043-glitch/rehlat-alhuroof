import 'dart:math';

import 'package:flutter/material.dart';

import '../data/letters.dart';
import '../services/progress.dart';
import '../theme.dart';
import '../widgets/common.dart';
import '../widgets/exercises.dart';
import 'session_screen.dart';

final _rnd = Random();

/// ألعاب حرّة بالحروف التي تعلّمها الطفل.
class GamesScreen extends StatelessWidget {
  const GamesScreen({super.key});

  List<Letter> _sample(List<Letter> from, int n) => [for (int i = 0; i < n; i++) from[_rnd.nextInt(from.length)]];

  int _finish(List<(int, int)> r) {
    final c = r.fold<int>(0, (a, x) => a + x.$1);
    final t = r.fold<int>(0, (a, x) => a + x.$2);
    final s = starsFor(c, t);
    Progress.instance.addStars(1);
    return s;
  }

  void _open(BuildContext context, Widget Function() screen) =>
      Navigator.of(context).push(MaterialPageRoute(builder: (_) => screen()));

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: Progress.instance,
      builder: (context, _) {
        final learned = Progress.instance.learnedLetters;
        final locked = learned.isEmpty;
        return ListView(
          padding: const EdgeInsets.fromLTRB(20, 16, 20, 24),
          children: [
            Text('الألعاب', style: txt(26, weight: FontWeight.w800)),
            const SizedBox(height: 4),
            Text(locked ? 'أكمل درس أول حرف لتفتح الألعاب' : 'العب بالحروف التي تعلّمتها: ${learned.map((l) => l.char).join(' ')}',
                style: txt(15, color: AppColors.muted)),
            const SizedBox(height: 18),
            _GameCard(
              title: 'اسمع واختر',
              subtitle: 'اسمع الصوت واضغط على الحرف الصحيح',
              icon: Icons.hearing_rounded,
              color: AppColors.orangePale,
              iconColor: AppColors.orangeText,
              locked: locked,
              onTap: () {
                final t = _sample(learned, 6);
                _open(
                    context,
                    () => SessionScreen(
                          title: 'اسمع واختر',
                          stages: [(k, d) => ListenChooseExercise(key: k, targets: t, pool: learned, onDone: d)],
                          onFinish: _finish,
                        ));
              },
            ),
            _GameCard(
              title: 'طابق الصورة',
              subtitle: 'بأي حرف تبدأ الكلمة؟',
              icon: Icons.image_rounded,
              color: AppColors.tealPale,
              iconColor: AppColors.tealDark,
              locked: locked,
              onTap: () {
                final t = _sample(learned, 5);
                _open(
                    context,
                    () => SessionScreen(
                          title: 'طابق الصورة',
                          stages: [(k, d) => PictureMatchExercise(key: k, targets: t, pool: learned, onDone: d)],
                          onFinish: _finish,
                        ));
              },
            ),
            _GameCard(
              title: 'اصطد الحرف',
              subtitle: 'جد كل الحروف المتشابهة',
              icon: Icons.touch_app_rounded,
              color: const Color(0xFFFFF1CC),
              iconColor: const Color(0xFF8A5A00),
              locked: locked,
              onTap: () {
                final t = _sample(learned, 2);
                _open(
                    context,
                    () => SessionScreen(
                          title: 'اصطد الحرف',
                          stages: [
                            for (final x in t) (k, d) => CatchLetterExercise(key: k, target: x, pool: learned, onDone: d),
                          ],
                          onFinish: _finish,
                        ));
              },
            ),
            _GameCard(
              title: 'لوح الكتابة',
              subtitle: 'اختر حرفاً واكتبه بإصبعك',
              icon: Icons.edit_rounded,
              color: const Color(0xFFE5DCFF),
              iconColor: const Color(0xFF5B3FA8),
              locked: locked,
              onTap: () => _open(context, () => _WritingBoard(letters: learned)),
            ),
          ],
        );
      },
    );
  }
}

class _GameCard extends StatelessWidget {
  final String title, subtitle;
  final IconData icon;
  final Color color, iconColor;
  final bool locked;
  final VoidCallback onTap;
  const _GameCard({
    required this.title,
    required this.subtitle,
    required this.icon,
    required this.color,
    required this.iconColor,
    required this.locked,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) => Padding(
        padding: const EdgeInsets.only(bottom: 14),
        child: Material(
          color: Colors.white,
          borderRadius: BorderRadius.circular(26),
          child: InkWell(
            borderRadius: BorderRadius.circular(26),
            onTap: locked ? null : onTap,
            child: Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(26),
                boxShadow: const [BoxShadow(color: AppColors.sandLine, offset: Offset(0, 3))],
                color: Colors.white,
              ),
              child: Row(children: [
                Container(
                  width: 64,
                  height: 64,
                  decoration: BoxDecoration(color: locked ? AppColors.locked : color, borderRadius: BorderRadius.circular(20)),
                  child: Icon(locked ? Icons.lock_rounded : icon, size: 34, color: locked ? AppColors.lockedText : iconColor),
                ),
                const SizedBox(width: 14),
                Expanded(
                  child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                    Text(title, style: txt(20, weight: FontWeight.w800)),
                    Text(subtitle, style: txt(14, color: AppColors.muted)),
                  ]),
                ),
                if (!locked) const Icon(Icons.play_circle_fill_rounded, color: AppColors.teal, size: 36),
              ]),
            ),
          ),
        ),
      );
}

class _WritingBoard extends StatelessWidget {
  final List<Letter> letters;
  const _WritingBoard({required this.letters});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        child: Column(children: [
          const KidHeader(title: 'لوح الكتابة'),
          Expanded(
            child: GridView.count(
              padding: const EdgeInsets.all(20),
              crossAxisCount: 4,
              mainAxisSpacing: 12,
              crossAxisSpacing: 12,
              children: [
                for (final l in letters)
                  LetterChoice(
                    text: l.char,
                    fontSize: 40,
                    height: 80,
                    onTap: () => Navigator.of(context).push(MaterialPageRoute(
                      builder: (_) => SessionScreen(
                        title: 'اكتب حرف ${l.name}',
                        stages: [
                          (k, d) => TraceExercise(key: k, glyph: l.char, onDone: d, title: 'اكتب حرف ${l.name}'),
                          (k, d) => TraceExercise(key: k, glyph: l.initial, onDone: d, attempts: 1, title: '${l.name} في أول الكلمة'),
                        ],
                        onFinish: (r) {
                          final c = r.fold<int>(0, (a, x) => a + x.$1);
                          final t = r.fold<int>(0, (a, x) => a + x.$2);
                          return starsFor(c, t);
                        },
                      ),
                    )),
                  ),
              ],
            ),
          ),
        ]),
      ),
    );
  }
}
