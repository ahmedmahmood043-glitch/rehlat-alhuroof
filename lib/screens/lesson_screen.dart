import 'package:flutter/material.dart';

import '../data/letters.dart';
import '../services/audio.dart';
import '../services/progress.dart';
import '../theme.dart';
import '../widgets/common.dart';
import '../widgets/exercises.dart';

/// درس الحرف: سبع خطوات ثابتة كما في المنهج.
class LessonScreen extends StatefulWidget {
  final Letter letter;
  const LessonScreen({super.key, required this.letter});
  @override
  State<LessonScreen> createState() => _LessonScreenState();
}

class _LessonScreenState extends State<LessonScreen> {
  int _step = 0;
  int _correct = 0;
  int _total = 0;
  int _stars = 0;
  static const _steps = 7;

  Letter get l => widget.letter;

  void _done(int c, int t) {
    _correct += c;
    _total += t;
    _next();
  }

  void _next() {
    if (_step == _steps - 2) {
      final acc = _total == 0 ? 1.0 : _correct / _total;
      _stars = Progress.instance.completeLesson(l, acc);
      Audio.instance.voice(Voice.lessonDone);
    }
    setState(() => _step++);
  }

  @override
  void dispose() {
    Audio.instance.stop();
    super.dispose();
  }

  late final List<Letter> _targets = _gameTargets();

  List<Letter> _gameTargets() {
    final learned = Progress.instance.learnedLetters.where((x) => x.id != l.id).toList()..shuffle();
    return [l, l, ...learned.take(2), l]..shuffle();
  }

  Widget _body() {
    switch (_step) {
      case 0:
        return _Intro(letter: l, onNext: _next);
      case 1:
        return StartsWithExercise(key: const ValueKey(1), letter: l, onDone: _done);
      case 2:
        return TraceExercise(key: const ValueKey(2), glyph: l.char, onDone: _done, title: 'اكتب حرف ${l.name}');
      case 3:
        return FormsExercise(key: const ValueKey(3), letter: l, onDone: _done);
      case 4:
        return SyllableExercise(key: const ValueKey(4), letter: l, onDone: _done);
      case 5:
        return ListenChooseExercise(key: const ValueKey(5), targets: _targets, onDone: _done);
      default:
        return _Reward(letter: l, stars: _stars, correct: _correct, total: _total);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        child: Column(
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(20, 10, 20, 6),
              child: Row(children: [
                RoundIconButton(
                    icon: Icons.close_rounded, tooltip: 'إغلاق الدرس', onTap: () => Navigator.of(context).pop()),
                const SizedBox(width: 14),
                Expanded(
                  child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                    Text('حرف ${l.name}', style: txt(15, color: AppColors.muted)),
                    const SizedBox(height: 4),
                    ProgressBar(value: _step / (_steps - 1), color: AppColors.star),
                  ]),
                ),
              ]),
            ),
            Expanded(
              child: AnimatedSwitcher(
                duration: const Duration(milliseconds: 250),
              layoutBuilder: (current, previous) => Stack(
                fit: StackFit.expand,
                children: [...previous, if (current != null) current],
              ),
                child: KeyedSubtree(key: ValueKey('step$_step'), child: _body()),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _Intro extends StatefulWidget {
  final Letter letter;
  final VoidCallback onNext;
  const _Intro({required this.letter, required this.onNext});
  @override
  State<_Intro> createState() => _IntroState();
}

class _IntroState extends State<_Intro> {
  Letter get l => widget.letter;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) async {
      await Audio.instance.letterSound(l);
    });
  }

  @override
  Widget build(BuildContext context) {
    return ListView(
      padding: const EdgeInsets.fromLTRB(20, 8, 20, 20),
      children: [
        Container(
          padding: const EdgeInsets.all(20),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(32),
            boxShadow: const [BoxShadow(color: AppColors.sandLine, offset: Offset(0, 4))],
          ),
          child: Column(children: [
            Semantics(
              button: true,
              label: 'حرف ${l.name}، اضغط لتسمع صوته',
              child: GestureDetector(
                onTap: () => playOrHint(context, Audio.instance.letterSound(l)),
                child: Text(l.char, style: txt(150, weight: FontWeight.w800, color: AppColors.teal, height: 1.25)),
              ),
            ),
            const SizedBox(height: 8),
            Wrap(alignment: WrapAlignment.center, spacing: 10, runSpacing: 10, children: [
              _pill(Icons.volume_up_rounded, 'اسمع الصوت: ${l.syllables[0]}',
                  () => playOrHint(context, Audio.instance.letterSound(l))),
              _pill(Icons.record_voice_over_rounded, 'اسمه: ${l.name}',
                  () => playOrHint(context, Audio.instance.letterName(l))),
            ]),
            const Padding(padding: EdgeInsets.symmetric(vertical: 16), child: Divider(color: AppColors.sand)),
            GestureDetector(
              onTap: () => playOrHint(context, Audio.instance.word(l)),
              child: Row(mainAxisAlignment: MainAxisAlignment.center, children: [
                WordPicture(letter: l, size: 110),
                const SizedBox(width: 16),
                Column(children: [
                  HighlightedWord(letter: l),
                  const Icon(Icons.volume_up_rounded, color: AppColors.muted),
                ]),
              ]),
            ),
          ]),
        ),
        const SizedBox(height: 18),
        OwlSays(text: 'هذا حرف ${l.name}. صوته ${l.syllables[0]}، مثل ${l.word}.'),
        const SizedBox(height: 24),
        BigButton(label: 'هيا نتعلّم', icon: Icons.arrow_back_rounded, onTap: widget.onNext),
      ],
    );
  }

  Widget _pill(IconData icon, String label, VoidCallback onTap) => Material(
        color: AppColors.orangePale,
        borderRadius: BorderRadius.circular(999),
        child: InkWell(
          borderRadius: BorderRadius.circular(999),
          onTap: onTap,
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 10),
            child: Row(mainAxisSize: MainAxisSize.min, children: [
              Icon(icon, color: AppColors.orangeText, size: 22),
              const SizedBox(width: 8),
              Text(label, style: txt(17, weight: FontWeight.w600, color: AppColors.orangeText)),
            ]),
          ),
        ),
      );
}

class _Reward extends StatelessWidget {
  final Letter letter;
  final int stars, correct, total;
  const _Reward({required this.letter, required this.stars, required this.correct, required this.total});

  @override
  Widget build(BuildContext context) {
    final next = letter.index + 1 < kLetters.length ? kLetters[letter.index + 1] : null;
    return Padding(
      padding: const EdgeInsets.all(20),
      child: Column(children: [
        const Spacer(),
        TweenAnimationBuilder<double>(
          tween: Tween(begin: 0.4, end: 1),
          duration: const Duration(milliseconds: 600),
          curve: Curves.elasticOut,
          builder: (_, v, child) => Transform.scale(scale: v, child: child),
          child: StarRow(stars: stars, size: 64),
        ),
        const SizedBox(height: 12),
        const Owl(size: 100, happy: true),
        const SizedBox(height: 12),
        Text('أحسنت! تعلّمت حرف ${letter.name}', textAlign: TextAlign.center, style: txt(26, weight: FontWeight.w800)),
        const SizedBox(height: 6),
        Text('أجبت إجابة صحيحة $correct مرة من $total', style: txt(16, color: AppColors.muted)),
        if (next != null) ...[
          const SizedBox(height: 18),
          Text('المحطة التالية: حرف ${next.name}', style: txt(18, weight: FontWeight.w600, color: AppColors.teal)),
        ],
        const Spacer(),
        BigButton(label: 'عودة إلى الخريطة', icon: Icons.map_rounded, onTap: () => Navigator.of(context).pop()),
      ]),
    );
  }
}
