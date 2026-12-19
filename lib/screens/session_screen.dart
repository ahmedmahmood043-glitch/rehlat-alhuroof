import 'package:flutter/material.dart';

import '../services/audio.dart';
import '../theme.dart';
import '../widgets/common.dart';
import '../widgets/exercises.dart';

typedef StageBuilder = Widget Function(Key key, ExerciseDone done);

/// شاشة عامة تشغّل مجموعة تمارين متتالية ثم تعرض النتيجة.
/// تُستعمل للمراجعة اليومية ومراجعة الوحدة والألعاب.
class SessionScreen extends StatefulWidget {
  final String title;
  final List<StageBuilder> stages;

  /// يُستدعى مرة واحدة في النهاية بنتيجة كل مرحلة، ويعيد عدد النجوم المكتسبة.
  final int Function(List<(int, int)> results) onFinish;
  final String doneText;
  const SessionScreen({
    super.key,
    required this.title,
    required this.stages,
    required this.onFinish,
    this.doneText = 'أحسنت!',
  });
  @override
  State<SessionScreen> createState() => _SessionScreenState();
}

class _SessionScreenState extends State<SessionScreen> {
  int _stage = 0;
  final List<(int, int)> _results = [];
  int _stars = 0;

  bool get _finished => _stage >= widget.stages.length;

  void _done(int c, int t) {
    _results.add((c, t));
    if (_stage + 1 >= widget.stages.length) {
      _stars = widget.onFinish(_results);
      Audio.instance.voice(Voice.lessonDone);
    }
    setState(() => _stage++);
  }

  @override
  void dispose() {
    Audio.instance.stop();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final correct = _results.fold<int>(0, (a, r) => a + r.$1);
    final total = _results.fold<int>(0, (a, r) => a + r.$2);
    return Scaffold(
      body: SafeArea(
        child: Column(children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(20, 10, 20, 6),
            child: Row(children: [
              RoundIconButton(icon: Icons.close_rounded, tooltip: 'إغلاق', onTap: () => Navigator.of(context).pop()),
              const SizedBox(width: 14),
              Expanded(
                child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                  Text(widget.title, style: txt(15, color: AppColors.muted)),
                  const SizedBox(height: 4),
                  ProgressBar(value: _stage / widget.stages.length, color: AppColors.star),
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
              child: _finished
                  ? Padding(
                      key: const ValueKey('done'),
                      padding: const EdgeInsets.all(20),
                      child: Column(children: [
                        const Spacer(),
                        StarRow(stars: _stars, size: 60),
                        const SizedBox(height: 12),
                        const Owl(size: 100, happy: true),
                        const SizedBox(height: 12),
                        Text(widget.doneText, textAlign: TextAlign.center, style: txt(26, weight: FontWeight.w800)),
                        const SizedBox(height: 6),
                        Text('أجبت إجابة صحيحة $correct مرة من $total', style: txt(16, color: AppColors.muted)),
                        const Spacer(),
                        BigButton(label: 'رجوع', icon: Icons.arrow_back_rounded, onTap: () => Navigator.of(context).pop()),
                      ]),
                    )
                  : KeyedSubtree(
                      key: ValueKey('stage$_stage'),
                      child: widget.stages[_stage](ValueKey('s$_stage'), _done),
                    ),
            ),
          ),
        ]),
      ),
    );
  }
}

int starsFor(int correct, int total) {
  if (total == 0) return 3;
  final a = correct / total;
  return a >= 0.9 ? 3 : (a >= 0.7 ? 2 : 1);
}
