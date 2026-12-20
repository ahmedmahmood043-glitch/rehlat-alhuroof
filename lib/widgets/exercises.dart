import 'dart:async';
import 'dart:math';

import 'package:flutter/material.dart';

import '../data/letters.dart';
import '../services/audio.dart';
import '../services/progress.dart';
import '../theme.dart';
import 'common.dart';
import 'tracing_pad.dart';

/// تُستدعى عند انتهاء التمرين: عدد الإجابات الصحيحة من المحاولة الأولى، والعدد الكلي.
typedef ExerciseDone = void Function(int correct, int total);

final _rnd = Random();

/// عنوان التمرين مع زر لإعادة سماع التعليمات.
class ExerciseTitle extends StatelessWidget {
  final String text;
  final String? voiceKey;
  const ExerciseTitle(this.text, {super.key, this.voiceKey});
  @override
  Widget build(BuildContext context) => Padding(
        padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 8),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Flexible(
              child: Text(text, textAlign: TextAlign.center, style: txt(24, weight: FontWeight.w800, height: 1.3)),
            ),
            if (voiceKey != null)
              IconButton(
                tooltip: 'اسمع التعليمات',
                onPressed: () => Audio.instance.voice(voiceKey!),
                icon: const Icon(Icons.record_voice_over_rounded, color: AppColors.muted),
              ),
          ],
        ),
      );
}

class RoundDots extends StatelessWidget {
  final int index, total;
  const RoundDots({super.key, required this.index, required this.total});
  @override
  Widget build(BuildContext context) => Semantics(
        label: 'السؤال ${index + 1} من $total',
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            for (int i = 0; i < total; i++)
              Container(
                width: 12,
                height: 12,
                margin: const EdgeInsets.symmetric(horizontal: 3),
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: i < index ? AppColors.tealLight : (i == index ? AppColors.star : AppColors.sand),
                ),
              ),
          ],
        ),
      );
}

/// منطق مشترك للأسئلة ذات الخيارات.
mixin RoundsMixin<T extends StatefulWidget> on State<T> {
  int round = 0;
  int correct = 0;
  bool firstTry = true;
  bool busy = false;
  int? picked;
  bool? pickedRight;
  Timer? _t;

  int get totalRounds;
  void onRoundStart();
  void onFinished();

  void startRounds() {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) onRoundStart();
    });
  }

  void answer(int option, bool right) {
    if (busy) return;
    setState(() {
      picked = option;
      pickedRight = right;
    });
    if (right) {
      if (firstTry) correct++;
      busy = true;
      Audio.instance.praise();
      _t = Timer(const Duration(milliseconds: 1000), _next);
    } else {
      firstTry = false;
      Audio.instance.voice(Voice.tryAgain);
      _t = Timer(const Duration(milliseconds: 800), () {
        if (mounted) setState(() => picked = null);
      });
    }
  }

  void _next() {
    if (!mounted) return;
    if (round + 1 >= totalRounds) {
      onFinished();
      return;
    }
    setState(() {
      round++;
      firstTry = true;
      busy = false;
      picked = null;
      pickedRight = null;
    });
    onRoundStart();
  }

  bool? stateOf(int option) => picked == option ? pickedRight : null;

  @override
  void dispose() {
    _t?.cancel();
    super.dispose();
  }
}

// ---------------------------------------------------------------------------
// ١) اسمع واختر الحرف

class ListenChooseExercise extends StatefulWidget {
  final List<Letter> targets; // حرف لكل سؤال
  final List<Letter>? pool; // مصدر حروف التمويه
  final int options;
  final ExerciseDone onDone;
  final bool useSyllable;
  const ListenChooseExercise({
    super.key,
    required this.targets,
    required this.onDone,
    this.pool,
    this.options = 4,
    this.useSyllable = false,
  });
  @override
  State<ListenChooseExercise> createState() => _ListenChooseExerciseState();
}

class _ListenChooseExerciseState extends State<ListenChooseExercise> with RoundsMixin<ListenChooseExercise> {
  late List<List<Letter>> _choices;

  @override
  int get totalRounds => widget.targets.length;

  @override
  void initState() {
    super.initState();
    _choices = [
      for (final t in widget.targets) ([t, ...distractorsFor(t, widget.options - 1, pool: widget.pool)]..shuffle())
    ];
    startRounds();
  }

  Letter get target => widget.targets[round];

  void _play() => playOrHint(context, Audio.instance.letterSound(target));

  @override
  void onRoundStart() => _play();

  @override
  void onFinished() => widget.onDone(correct, totalRounds);

  @override
  Widget build(BuildContext context) {
    final opts = _choices[round];
    return Column(
      children: [
        RoundDots(index: round, total: totalRounds),
        const ExerciseTitle('اسمع واختر الحرف', voiceKey: Voice.listenChoose),
        const SizedBox(height: 8),
        ListenButton(onTap: _play, size: 110),
        const SizedBox(height: 28),
        Expanded(
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 20),
            child: GridView.count(
              crossAxisCount: 2,
              mainAxisSpacing: 14,
              crossAxisSpacing: 14,
              childAspectRatio: 1.3,
              physics: const NeverScrollableScrollPhysics(),
              children: [
                for (int i = 0; i < opts.length; i++)
                  LetterChoice(
                    text: opts[i].char,
                    state: stateOf(i),
                    onTap: () {
                      final right = opts[i].id == target.id;
                      if (!right) {
                        Progress.instance.recordAnswer(target: target, chosen: opts[i], correct: false);
                      } else if (firstTry) {
                        Progress.instance.recordAnswer(target: target, correct: true, listening: true);
                      }
                      answer(i, right);
                    },
                  ),
              ],
            ),
          ),
        ),
      ],
    );
  }
}

// ---------------------------------------------------------------------------
// ٢) هل تبدأ الكلمة بهذا الحرف؟

class StartsWithExercise extends StatefulWidget {
  final Letter letter;
  final int rounds;
  final ExerciseDone onDone;
  const StartsWithExercise({super.key, required this.letter, required this.onDone, this.rounds = 4});
  @override
  State<StartsWithExercise> createState() => _StartsWithExerciseState();
}

class _StartsWithExerciseState extends State<StartsWithExercise> with RoundsMixin<StartsWithExercise> {
  late List<Letter> _words;

  @override
  int get totalRounds => _words.length;

  @override
  void initState() {
    super.initState();
    final others = distractorsFor(widget.letter, widget.rounds ~/ 2, pool: kLetters);
    _words = [for (int i = 0; i < widget.rounds - others.length; i++) widget.letter, ...others]..shuffle();
    startRounds();
  }

  Letter get shown => _words[round];

  @override
  void onRoundStart() => playOrHint(context, Audio.instance.word(shown));

  @override
  void onFinished() => widget.onDone(correct, totalRounds);

  void _say(bool yes) {
    final truth = shown.id == widget.letter.id;
    final right = yes == truth;
    if (!right) Progress.instance.recordAnswer(target: widget.letter, chosen: shown, correct: false);
    answer(yes ? 1 : 0, right);
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        RoundDots(index: round, total: totalRounds),
        const ExerciseTitle('هل تبدأ الكلمة بهذا الحرف؟', voiceKey: Voice.doesStart),
        Text(widget.letter.char, style: txt(72, weight: FontWeight.w800, color: AppColors.teal, height: 1.2)),
        const SizedBox(height: 8),
        GestureDetector(
          onTap: () => playOrHint(context, Audio.instance.word(shown)),
          child: Column(children: [
            WordPicture(letter: shown, size: 150),
            const SizedBox(height: 6),
            Text(shown.word, style: txt(36, weight: FontWeight.w800)),
          ]),
        ),
        const Spacer(),
        Padding(
          padding: const EdgeInsets.fromLTRB(20, 0, 20, 20),
          child: Row(children: [
            Expanded(
              child: _YesNo(
                yes: true,
                state: stateOf(1),
                onTap: () => _say(true),
              ),
            ),
            const SizedBox(width: 16),
            Expanded(
              child: _YesNo(
                yes: false,
                state: stateOf(0),
                onTap: () => _say(false),
              ),
            ),
          ]),
        ),
      ],
    );
  }
}

class _YesNo extends StatelessWidget {
  final bool yes;
  final bool? state;
  final VoidCallback onTap;
  const _YesNo({required this.yes, required this.state, required this.onTap});
  @override
  Widget build(BuildContext context) {
    final base = yes ? AppColors.tealLight : AppColors.orange;
    Color bg = Colors.white, fg = base;
    if (state == true) {
      bg = AppColors.tealLight;
      fg = Colors.white;
    } else if (state == false) {
      bg = AppColors.orangePale;
      fg = AppColors.orangeText;
    }
    return Semantics(
      button: true,
      label: yes ? 'نعم' : 'لا',
      child: GestureDetector(
        onTap: onTap,
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 180),
          height: 100,
          decoration: BoxDecoration(
            color: bg,
            borderRadius: BorderRadius.circular(26),
            border: Border.all(color: base, width: 4),
          ),
          child: Icon(yes ? Icons.check_rounded : Icons.close_rounded, size: 60, color: fg),
        ),
      ),
    );
  }
}

// ---------------------------------------------------------------------------
// ٣) تتبّع الكتابة

class TraceExercise extends StatefulWidget {
  final String glyph;
  final int attempts;
  final ExerciseDone onDone;
  final String title;
  const TraceExercise({
    super.key,
    required this.glyph,
    required this.onDone,
    this.attempts = 3,
    this.title = 'اكتب الحرف بإصبعك',
  });
  @override
  State<TraceExercise> createState() => _TraceExerciseState();
}

class _TraceExerciseState extends State<TraceExercise> {
  final _pad = GlobalKey<TracingPadState>();
  int _attempt = 0;
  int _passed = 0;
  String _msg = 'ابدأ من اليمين، وتابع على الحرف الباهت. ضع النقاط في النهاية.';
  bool _happy = false;
  bool _checking = false;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) => Audio.instance.voice(Voice.traceIt));
  }

  Future<void> _check() async {
    final pad = _pad.currentState;
    if (pad == null || pad.isEmpty || _checking) return;
    setState(() => _checking = true);
    final r = await pad.evaluate();
    if (!mounted) return;
    Progress.instance.recordTrace(r.stars);
    _attempt++;
    if (r.passed) {
      _passed++;
      Audio.instance.praise();
      _happy = true;
      _msg = r.stars == 3 ? 'ممتاز! كتابة جميلة جداً' : (r.stars == 2 ? 'أحسنت! اقتربت من الكمال' : 'جيد! حاول أن تبقى على الخط');
    } else {
      Audio.instance.voice(Voice.tryAgain);
      _happy = false;
      _msg = r.coverage < 0.55 ? 'أكمل الحرف كله، لا تنسَ أي جزء' : 'حاول أن تبقى على الحرف الباهت';
    }
    setState(() => _checking = false);
    await Future.delayed(const Duration(milliseconds: 1100));
    if (!mounted) return;
    if (_attempt >= widget.attempts) {
      widget.onDone(_passed, widget.attempts);
    } else {
      pad.clear();
      setState(() {});
    }
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        RoundDots(index: _attempt, total: widget.attempts),
        ExerciseTitle(widget.title, voiceKey: Voice.traceIt),
        Expanded(
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 20),
            child: TracingPad(key: _pad, glyph: widget.glyph),
          ),
        ),
        Padding(
          padding: const EdgeInsets.fromLTRB(20, 14, 20, 0),
          child: OwlSays(text: _msg, happy: _happy),
        ),
        Padding(
          padding: const EdgeInsets.fromLTRB(20, 14, 20, 20),
          child: Row(children: [
            Expanded(
              child: BigButton(
                label: 'امسح',
                icon: Icons.refresh_rounded,
                color: Colors.white,
                shadow: AppColors.sandLine,
                textColor: AppColors.ink,
                onTap: () => _pad.currentState?.clear(),
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              flex: 2,
              child: BigButton(label: 'انتهيت', icon: Icons.check_rounded, onTap: _checking ? null : _check),
            ),
          ]),
        ),
      ],
    );
  }
}

// ---------------------------------------------------------------------------
// ٤) أشكال الحرف في الكلمة

class FormsExercise extends StatefulWidget {
  final Letter letter;
  final ExerciseDone onDone;
  const FormsExercise({super.key, required this.letter, required this.onDone});
  @override
  State<FormsExercise> createState() => _FormsExerciseState();
}

class _FormsExerciseState extends State<FormsExercise> with RoundsMixin<FormsExercise> {
  bool _learning = true;
  late final List<int> _positions = [0, 1, 2]..shuffle(); // 0 أول، 1 وسط، 2 آخر

  @override
  int get totalRounds => 3;

  Letter get l => widget.letter;
  List<String> get _forms => [l.initial, l.medial, l.finalForm];
  static const _posNames = ['في أول الكلمة', 'في وسط الكلمة', 'في آخر الكلمة'];
  static const _posVoice = [Voice.formStart, Voice.formMiddle, Voice.formEnd];

  /// خيارات كل سؤال: أشكال مختلفة فقط (الحروف التي لا تتصل لها شكلان فقط).
  late final List<List<String>> _options = [
    for (int i = 0; i < 3; i++) (_forms.toSet().toList()..shuffle())
  ];

  @override
  void onRoundStart() => Audio.instance.voice(_posVoice[_positions[round]]);

  @override
  void onFinished() => widget.onDone(correct, totalRounds);

  @override
  Widget build(BuildContext context) => _learning ? _learn() : _quiz();

  Widget _learn() {
    final labels = ['منفصل', 'في البداية', 'في الوسط', 'في النهاية'];
    final forms = [l.isolated, l.initial, l.medial, l.finalForm];
    return Column(children: [
      ExerciseTitle('أشكال حرف ${l.name}'),
      Padding(
        padding: const EdgeInsets.symmetric(horizontal: 20),
        child: Text(
          l.connectsAfter
              ? 'يتغيّر شكل الحرف حسب مكانه في الكلمة.'
              : 'هذا الحرف لا يتصل بالحرف الذي بعده.',
          textAlign: TextAlign.center,
          style: txt(17, color: AppColors.muted),
        ),
      ),
      const SizedBox(height: 16),
      Expanded(
        child: GridView.count(
          padding: const EdgeInsets.symmetric(horizontal: 20),
          crossAxisCount: 2,
          mainAxisSpacing: 14,
          crossAxisSpacing: 14,
          childAspectRatio: 1.2,
          physics: const NeverScrollableScrollPhysics(),
          children: [
            for (int i = 0; i < 4; i++)
              Container(
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(24),
                  boxShadow: const [BoxShadow(color: AppColors.sandLine, offset: Offset(0, 3))],
                ),
                child: Column(mainAxisAlignment: MainAxisAlignment.center, children: [
                  Text(forms[i], style: txt(56, weight: FontWeight.w800, color: AppColors.teal, height: 1.3)),
                  Text(labels[i], style: txt(15, color: AppColors.muted)),
                ]),
              ),
          ],
        ),
      ),
      Padding(
        padding: const EdgeInsets.all(20),
        child: BigButton(
          label: 'هيا نتدرّب',
          icon: Icons.arrow_back_rounded,
          onTap: () {
            setState(() => _learning = false);
            startRounds();
          },
        ),
      ),
    ]);
  }

  Widget _quiz() {
    final pos = _positions[round];
    final options = _options[round];
    return Column(children: [
      RoundDots(index: round, total: totalRounds),
      ExerciseTitle('أين الحرف ${_posNames[pos]}؟', voiceKey: _posVoice[pos]),
      const SizedBox(height: 12),
      // رسم كلمة من ثلاث خانات، والخانة المطلوبة ملوّنة. الخانة الأولى على اليمين.
      Row(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          for (int i = 0; i < 3; i++)
            Container(
              width: 76,
              height: 76,
              margin: const EdgeInsets.symmetric(horizontal: 2),
              decoration: BoxDecoration(
                color: i == pos ? AppColors.orange : Colors.white,
                borderRadius: BorderRadius.horizontal(
                  right: Radius.circular(i == 0 ? 22 : 4),
                  left: Radius.circular(i == 2 ? 22 : 4),
                ),
                border: Border.all(color: i == pos ? AppColors.orangeDark : AppColors.sandLine, width: 3),
              ),
              child: i == pos ? const Icon(Icons.question_mark_rounded, color: Colors.white, size: 36) : null,
            ),
        ],
      ),
      const SizedBox(height: 28),
      Expanded(
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 20),
          child: Column(children: [
            for (int f = 0; f < options.length; f++)
              Padding(
                padding: const EdgeInsets.only(bottom: 12),
                child: LetterChoice(
                  text: options[f],
                  height: 92,
                  fontSize: 54,
                  state: stateOf(f),
                  onTap: () {
                    final right = options[f] == _forms[pos];
                    if (!right) Progress.instance.recordAnswer(target: l, correct: false);
                    answer(f, right);
                  },
                ),
              ),
          ]),
        ),
      ),
    ]);
  }
}

// ---------------------------------------------------------------------------
// ٥) الحرف مع الحركات

class SyllableExercise extends StatefulWidget {
  final Letter letter;
  final ExerciseDone onDone;
  const SyllableExercise({super.key, required this.letter, required this.onDone});
  @override
  State<SyllableExercise> createState() => _SyllableExerciseState();
}

class _SyllableExerciseState extends State<SyllableExercise> with RoundsMixin<SyllableExercise> {
  bool _learning = true;
  final _heard = <int>{};
  late final List<int> _asks = [0, 1, 2]..shuffle();

  Letter get l => widget.letter;

  @override
  int get totalRounds => 3;

  @override
  void onRoundStart() => playOrHint(context, Audio.instance.syllable(l, _asks[round]));

  @override
  void onFinished() => widget.onDone(correct, totalRounds);

  @override
  Widget build(BuildContext context) => _learning ? _learn() : _quiz();

  Widget _syllableButton(int h, {bool? state, required VoidCallback onTap}) => Expanded(
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 6),
          child: LetterChoice(text: l.syllables[h], state: state, onTap: onTap, height: 130, fontSize: 60),
        ),
      );

  Widget _learn() => Column(children: [
        ExerciseTitle('حرف ${l.name} مع الحركات'),
        Text('اضغط على كل واحد واسمع صوته', style: txt(17, color: AppColors.muted)),
        const SizedBox(height: 30),
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 14),
          child: Row(children: [
            for (int h = 0; h < 3; h++)
              _syllableButton(h, state: _heard.contains(h) ? true : null, onTap: () {
                setState(() => _heard.add(h));
                playOrHint(context, Audio.instance.syllable(l, h));
              }),
          ]),
        ),
        const SizedBox(height: 8),
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 20),
          child: Row(children: [
            for (int h = 0; h < 3; h++)
              Expanded(
                  child: Text(Letter.harakaNames[h],
                      textAlign: TextAlign.center, style: txt(15, color: AppColors.muted))),
          ]),
        ),
        const Spacer(),
        const Padding(
          padding: EdgeInsets.symmetric(horizontal: 20),
          child: OwlSays(text: 'الفتحة فوق الحرف، والكسرة تحته، والضمة واو صغيرة فوقه.'),
        ),
        Padding(
          padding: const EdgeInsets.all(20),
          child: BigButton(
            label: 'هيا نتدرّب',
            icon: Icons.arrow_back_rounded,
            onTap: _heard.length < 3
                ? null
                : () {
                    setState(() => _learning = false);
                    startRounds();
                  },
          ),
        ),
      ]);

  Widget _quiz() => Column(children: [
        RoundDots(index: round, total: totalRounds),
        const ExerciseTitle('اسمع واختر', voiceKey: Voice.whichSyllable),
        const SizedBox(height: 8),
        ListenButton(onTap: () => playOrHint(context, Audio.instance.syllable(l, _asks[round])), size: 110),
        const SizedBox(height: 36),
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 14),
          child: Row(children: [
            for (int h = 0; h < 3; h++)
              _syllableButton(h, state: stateOf(h), onTap: () {
                final right = h == _asks[round];
                if (!right) Progress.instance.recordAnswer(target: l, correct: false);
                answer(h, right);
              }),
          ]),
        ),
      ]);
}

// ---------------------------------------------------------------------------
// ٦) بأي حرف تبدأ الصورة؟

class PictureMatchExercise extends StatefulWidget {
  final List<Letter> targets;
  final List<Letter>? pool;
  final ExerciseDone onDone;
  const PictureMatchExercise({super.key, required this.targets, required this.onDone, this.pool});
  @override
  State<PictureMatchExercise> createState() => _PictureMatchExerciseState();
}

class _PictureMatchExerciseState extends State<PictureMatchExercise> with RoundsMixin<PictureMatchExercise> {
  late List<List<Letter>> _choices;

  @override
  int get totalRounds => widget.targets.length;

  @override
  void initState() {
    super.initState();
    _choices = [for (final t in widget.targets) ([t, ...distractorsFor(t, 2, pool: widget.pool)]..shuffle())];
    startRounds();
  }

  Letter get target => widget.targets[round];

  @override
  void onRoundStart() async {
    final t = target;
    await Audio.instance.voice(Voice.matchPicture);
    await Future.delayed(const Duration(milliseconds: 400));
    if (mounted && target == t) Audio.instance.word(t);
  }

  @override
  void onFinished() => widget.onDone(correct, totalRounds);

  @override
  Widget build(BuildContext context) {
    final opts = _choices[round];
    final solved = pickedRight == true;
    return Column(children: [
      RoundDots(index: round, total: totalRounds),
      const ExerciseTitle('بأي حرف تبدأ الكلمة؟', voiceKey: Voice.matchPicture),
      GestureDetector(
        onTap: () => playOrHint(context, Audio.instance.word(target)),
        child: Column(children: [
          WordPicture(letter: target, size: 160),
          const SizedBox(height: 8),
          solved
              ? HighlightedWord(letter: target, size: 40)
              : Text('؟${target.wordTail}', style: txt(40, weight: FontWeight.w800)),
        ]),
      ),
      const Spacer(),
      Padding(
        padding: const EdgeInsets.fromLTRB(14, 0, 14, 20),
        child: Row(children: [
          for (int i = 0; i < opts.length; i++)
            Expanded(
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 6),
                child: LetterChoice(
                  text: opts[i].char,
                  state: stateOf(i),
                  height: 110,
                  onTap: () {
                    final right = opts[i].id == target.id;
                    if (!right) Progress.instance.recordAnswer(target: target, chosen: opts[i], correct: false);
                    answer(i, right);
                  },
                ),
              ),
            ),
        ]),
      ),
    ]);
  }
}

// ---------------------------------------------------------------------------
// ٧) اصطد الحرف

class CatchLetterExercise extends StatefulWidget {
  final Letter target;
  final List<Letter>? pool;
  final ExerciseDone onDone;
  const CatchLetterExercise({super.key, required this.target, required this.onDone, this.pool});
  @override
  State<CatchLetterExercise> createState() => _CatchLetterExerciseState();
}

class _CatchLetterExerciseState extends State<CatchLetterExercise> {
  late List<Letter> _tiles;
  final _found = <int>{};
  final _wrongNow = <int>{};
  int _wrong = 0;
  late int _targets;

  @override
  void initState() {
    super.initState();
    _targets = 4 + _rnd.nextInt(2);
    final others = distractorsFor(widget.target, 3, pool: widget.pool);
    _tiles = [
      for (int i = 0; i < _targets; i++) widget.target,
      for (int i = 0; i < 12 - _targets; i++) others[i % others.length],
    ]..shuffle();
    WidgetsBinding.instance.addPostFrameCallback((_) async {
      await Audio.instance.voice(Voice.catchLetter);
      await Future.delayed(const Duration(milliseconds: 400));
      if (mounted) Audio.instance.letterSound(widget.target);
    });
  }

  void _tap(int i) {
    if (_found.contains(i)) return;
    if (_tiles[i].id == widget.target.id) {
      setState(() => _found.add(i));
      if (_found.length == _targets) {
        Audio.instance.praise();
        Future.delayed(const Duration(milliseconds: 900), () {
          if (mounted) widget.onDone(max(0, _targets - _wrong), _targets);
        });
      }
    } else {
      _wrong++;
      Progress.instance.recordAnswer(target: widget.target, chosen: _tiles[i], correct: false);
      setState(() => _wrongNow.add(i));
      Future.delayed(const Duration(milliseconds: 600), () {
        if (mounted) setState(() => _wrongNow.remove(i));
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Column(children: [
      const ExerciseTitle('اصطد كل الحروف المشابهة لهذا', voiceKey: Voice.catchLetter),
      Text(widget.target.char, style: txt(70, weight: FontWeight.w800, color: AppColors.orange, height: 1.2)),
      Text('وجدتَ ${_found.length} من $_targets', style: txt(16, color: AppColors.muted)),
      const SizedBox(height: 12),
      Expanded(
        child: GridView.count(
          padding: const EdgeInsets.symmetric(horizontal: 20),
          crossAxisCount: 3,
          mainAxisSpacing: 12,
          crossAxisSpacing: 12,
          physics: const NeverScrollableScrollPhysics(),
          children: [
            for (int i = 0; i < _tiles.length; i++)
              LetterChoice(
                text: _tiles[i].char,
                fontSize: 46,
                height: 90,
                state: _found.contains(i) ? true : (_wrongNow.contains(i) ? false : null),
                onTap: () => _tap(i),
              ),
          ],
        ),
      ),
    ]);
  }
}
