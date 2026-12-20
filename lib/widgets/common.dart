import 'package:flutter/material.dart';

import '../data/letters.dart';
import '../services/audio.dart';
import '../services/progress.dart';
import '../theme.dart';

const kAvatarColors = [
  Color(0xFFFFD9BF),
  Color(0xFFCFF0EA),
  Color(0xFFE5DCFF),
  Color(0xFFFFF1CC),
  Color(0xFFFFD6E0),
];
const kAvatarText = [
  Color(0xFFB24A0E),
  Color(0xFF0A5C55),
  Color(0xFF5B3FA8),
  Color(0xFF8A5A00),
  Color(0xFFA3204A),
];

DateTime? _lastHint;

/// يشغّل صوتاً، وإن لم يكن مسجّلاً بعد يُظهر تنبيهاً صغيراً للوالدين (مرة كل ٢٠ ثانية على الأكثر).
Future<void> playOrHint(BuildContext context, Future<bool> play) async {
  final ok = await play;
  final now = DateTime.now();
  if (!ok &&
      context.mounted &&
      Progress.instance.soundOn &&
      (_lastHint == null || now.difference(_lastHint!).inSeconds >= 20)) {
    _lastHint = now;
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(SnackBar(
        duration: const Duration(seconds: 5),
        content: Text('لا يوجد صوت عربي على هذا الجوال. ثبّت «خدمات التعرّف على الكلام من Google» وفعّل العربية فيها.', style: txt(15, color: Colors.white)),
      ));
  }
}

class Avatar extends StatelessWidget {
  final double size;
  const Avatar({super.key, this.size = 52});

  @override
  Widget build(BuildContext context) {
    final p = Progress.instance;
    final i = p.avatar % kAvatarColors.length;
    final initial = p.childName.isEmpty ? '؟' : p.childName.characters.first;
    return Container(
      width: size,
      height: size,
      alignment: Alignment.center,
      decoration: BoxDecoration(color: kAvatarColors[i], shape: BoxShape.circle),
      child: Text(initial, style: txt(size * 0.5, weight: FontWeight.w800, color: kAvatarText[i], height: 1.1)),
    );
  }
}

/// البومة المرافقة، مرسومة بالكود.
class Owl extends StatelessWidget {
  final double size;
  final bool happy;
  const Owl({super.key, this.size = 56, this.happy = false});

  @override
  Widget build(BuildContext context) =>
      CustomPaint(size: Size.square(size), painter: _OwlPainter(happy));
}

class _OwlPainter extends CustomPainter {
  final bool happy;
  _OwlPainter(this.happy);

  @override
  void paint(Canvas canvas, Size size) {
    final s = size.width / 60;
    canvas.scale(s);
    final p = Paint()..isAntiAlias = true;
    p.color = const Color(0xFF7A5134);
    canvas.drawPath(
        Path()
          ..moveTo(14, 14)
          ..lineTo(18, 4)
          ..lineTo(24, 12)
          ..close()
          ..moveTo(46, 14)
          ..lineTo(42, 4)
          ..lineTo(36, 12)
          ..close(),
        p);
    p.color = const Color(0xFF8B5E3C);
    canvas.drawOval(Rect.fromCenter(center: const Offset(30, 34), width: 40, height: 46), p);
    p.color = const Color(0xFFE9C9A5);
    canvas.drawOval(Rect.fromCenter(center: const Offset(30, 42), width: 24, height: 26), p);
    p.color = Colors.white;
    canvas.drawCircle(const Offset(22, 26), 7, p);
    canvas.drawCircle(const Offset(38, 26), 7, p);
    p.color = AppColors.ink;
    if (happy) {
      final eye = Paint()
        ..color = AppColors.ink
        ..style = PaintingStyle.stroke
        ..strokeWidth = 2
        ..strokeCap = StrokeCap.round;
      canvas.drawArc(Rect.fromCircle(center: const Offset(22, 28), radius: 4), 3.4, 2.6, false, eye);
      canvas.drawArc(Rect.fromCircle(center: const Offset(38, 28), radius: 4), 3.4, 2.6, false, eye);
    } else {
      canvas.drawCircle(const Offset(23, 27), 3.5, p);
      canvas.drawCircle(const Offset(37, 27), 3.5, p);
    }
    p.color = AppColors.star;
    canvas.drawPath(
        Path()
          ..moveTo(27, 32)
          ..lineTo(33, 32)
          ..lineTo(30, 37)
          ..close(),
        p);
  }

  @override
  bool shouldRepaint(covariant _OwlPainter old) => old.happy != happy;
}

class StarIcon extends StatelessWidget {
  final double size;
  final bool filled;
  const StarIcon({super.key, this.size = 18, this.filled = true});
  @override
  Widget build(BuildContext context) => Icon(Icons.star_rounded,
      size: size, color: filled ? AppColors.star : const Color(0xFFE3D6BE));
}

class StarRow extends StatelessWidget {
  final int stars;
  final double size;
  const StarRow({super.key, required this.stars, this.size = 16});
  @override
  Widget build(BuildContext context) => Row(
        mainAxisSize: MainAxisSize.min,
        children: [for (int i = 0; i < 3; i++) StarIcon(size: size, filled: i < stars)],
      );
}

class SpeechBubble extends StatelessWidget {
  final String text;
  final double maxWidth;
  const SpeechBubble({super.key, required this.text, this.maxWidth = 260});
  @override
  Widget build(BuildContext context) => Container(
        constraints: BoxConstraints(maxWidth: maxWidth),
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(16),
          boxShadow: const [BoxShadow(color: AppColors.sandLine, offset: Offset(0, 2))],
        ),
        child: Text(text, style: txt(16, weight: FontWeight.w600, height: 1.5)),
      );
}

class OwlSays extends StatelessWidget {
  final String text;
  final bool happy;
  const OwlSays({super.key, required this.text, this.happy = false});
  @override
  Widget build(BuildContext context) => Row(
        crossAxisAlignment: CrossAxisAlignment.end,
        children: [
          Owl(size: 52, happy: happy),
          const SizedBox(width: 8),
          Flexible(child: SpeechBubble(text: text)),
        ],
      );
}

/// زر أساسي كبير بظل سفلي مثل الأزرار اللعبية.
class BigButton extends StatefulWidget {
  final String label;
  final IconData? icon;
  final VoidCallback? onTap;
  final Color color;
  final Color shadow;
  final Color textColor;
  final double height;
  const BigButton({
    super.key,
    required this.label,
    this.icon,
    this.onTap,
    this.color = AppColors.teal,
    this.shadow = AppColors.tealDark,
    this.textColor = Colors.white,
    this.height = 60,
  });

  @override
  State<BigButton> createState() => _BigButtonState();
}

class _BigButtonState extends State<BigButton> {
  bool _down = false;
  @override
  Widget build(BuildContext context) {
    final enabled = widget.onTap != null;
    return Semantics(
      button: true,
      enabled: enabled,
      label: widget.label,
      child: GestureDetector(
        onTapDown: enabled ? (_) => setState(() => _down = true) : null,
        onTapCancel: () => setState(() => _down = false),
        onTapUp: enabled ? (_) => setState(() => _down = false) : null,
        onTap: widget.onTap,
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 80),
          height: widget.height,
          margin: EdgeInsets.only(top: _down ? 4 : 0, bottom: _down ? 0 : 4),
          decoration: BoxDecoration(
            color: enabled ? widget.color : AppColors.locked,
            borderRadius: BorderRadius.circular(20),
            boxShadow: _down || !enabled
                ? null
                : [BoxShadow(color: widget.shadow, offset: const Offset(0, 5))],
          ),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Text(widget.label,
                  style: txt(20, weight: FontWeight.w800, color: enabled ? widget.textColor : AppColors.lockedText)),
              if (widget.icon != null) ...[
                const SizedBox(width: 8),
                Icon(widget.icon, color: enabled ? widget.textColor : AppColors.lockedText),
              ],
            ],
          ),
        ),
      ),
    );
  }
}

class RoundIconButton extends StatelessWidget {
  final IconData icon;
  final String tooltip;
  final VoidCallback onTap;
  final double size;
  const RoundIconButton(
      {super.key, required this.icon, required this.tooltip, required this.onTap, this.size = 46});
  @override
  Widget build(BuildContext context) => Semantics(
        button: true,
        label: tooltip,
        child: Material(
          color: Colors.white,
          shape: const CircleBorder(),
          elevation: 0,
          child: InkWell(
            customBorder: const CircleBorder(),
            onTap: onTap,
            child: Container(
              width: size,
              height: size,
              decoration: const BoxDecoration(
                shape: BoxShape.circle,
                boxShadow: [BoxShadow(color: AppColors.sandLine, offset: Offset(0, 2))],
                color: Colors.white,
              ),
              child: Icon(icon, color: AppColors.ink, size: size * 0.48),
            ),
          ),
        ),
      );
}

/// شريط علوي بسيط: زر رجوع وعنوان.
class KidHeader extends StatelessWidget {
  final String title;
  final Widget? trailing;
  final VoidCallback? onBack;
  final IconData backIcon;
  const KidHeader(
      {super.key, required this.title, this.trailing, this.onBack, this.backIcon = Icons.arrow_back_rounded});
  @override
  Widget build(BuildContext context) => Padding(
        padding: const EdgeInsets.fromLTRB(20, 12, 20, 8),
        child: Row(
          children: [
            RoundIconButton(
                icon: backIcon, tooltip: 'رجوع', onTap: onBack ?? () => Navigator.of(context).maybePop()),
            Expanded(
              child: Text(title,
                  textAlign: TextAlign.center, style: txt(22, weight: FontWeight.w800)),
            ),
            SizedBox(width: 46, child: trailing),
          ],
        ),
      );
}

/// صورة كلمة الحرف. إن لم تُضف الصورة بعد، تظهر الكلمة مكتوبة داخل بطاقة ملوّنة.
class WordPicture extends StatelessWidget {
  final Letter letter;
  final double size;
  const WordPicture({super.key, required this.letter, this.size = 120});
  @override
  Widget build(BuildContext context) {
    if (Audio.instance.hasImage(letter.imageAsset)) {
      return ClipRRect(
        borderRadius: BorderRadius.circular(20),
        child: Image.asset(letter.imageAsset, width: size, height: size, fit: BoxFit.contain),
      );
    }
    final c = kAvatarColors[letter.index % kAvatarColors.length];
    return Container(
      width: size,
      height: size,
      alignment: Alignment.center,
      padding: const EdgeInsets.all(8),
      decoration: BoxDecoration(color: c, borderRadius: BorderRadius.circular(20)),
      child: FittedBox(
        child: Text(letter.word, style: txt(40, weight: FontWeight.w800, color: kAvatarText[letter.index % 5])),
      ),
    );
  }
}

/// الكلمة مع تلوين حرفها الأول.
class HighlightedWord extends StatelessWidget {
  final Letter letter;
  final double size;
  const HighlightedWord({super.key, required this.letter, this.size = 44});
  @override
  Widget build(BuildContext context) => Text.rich(
        TextSpan(children: [
          TextSpan(text: letter.wordHead, style: txt(size, weight: FontWeight.w800, color: AppColors.orange)),
          TextSpan(text: letter.wordTail, style: txt(size, weight: FontWeight.w800)),
        ]),
        textDirection: TextDirection.rtl,
      );
}

/// شريط تقدّم صغير.
class ProgressBar extends StatelessWidget {
  final double value;
  final Color color;
  final double height;
  const ProgressBar({super.key, required this.value, this.color = AppColors.tealLight, this.height = 10});
  @override
  Widget build(BuildContext context) => ClipRRect(
        borderRadius: BorderRadius.circular(height),
        child: LinearProgressIndicator(
          value: value.clamp(0.0, 1.0).toDouble(),
          minHeight: height,
          backgroundColor: AppColors.sand,
          valueColor: AlwaysStoppedAnimation(color),
        ),
      );
}

/// شريط النتيجة بعد كل إجابة.
class FeedbackBanner extends StatelessWidget {
  final bool? correct;
  final String? rightText;
  final String? wrongText;
  final String idleText;
  const FeedbackBanner({super.key, required this.correct, this.rightText, this.wrongText, required this.idleText});
  @override
  Widget build(BuildContext context) {
    if (correct == null) {
      return SizedBox(
        height: 56,
        child: Center(child: Text(idleText, style: txt(16, color: AppColors.muted))),
      );
    }
    final ok = correct!;
    return Container(
      height: 56,
      padding: const EdgeInsets.symmetric(horizontal: 16),
      decoration: BoxDecoration(
        color: ok ? AppColors.tealPale : AppColors.orangePale,
        borderRadius: BorderRadius.circular(20),
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          if (ok) const StarIcon(size: 26),
          if (ok) const SizedBox(width: 8),
          Text(ok ? (rightText ?? 'أحسنت!') : (wrongText ?? 'قريب! حاول مرة أخرى'),
              style: txt(18, weight: FontWeight.w800, color: ok ? AppColors.tealDark : AppColors.orangeText)),
        ],
      ),
    );
  }
}

/// زر حرف كبير يُستعمل في الألعاب.
class LetterChoice extends StatelessWidget {
  final String text;
  final VoidCallback? onTap;
  final bool? state; // null عادي، true صحيح، false خطأ
  final double fontSize;
  final double height;
  const LetterChoice(
      {super.key, required this.text, this.onTap, this.state, this.fontSize = 64, this.height = 120});
  @override
  Widget build(BuildContext context) {
    Color bg = Colors.white, bd = AppColors.sandLine, fg = AppColors.ink, sh = AppColors.sandLine;
    if (state == true) {
      bg = AppColors.tealLight;
      bd = AppColors.teal;
      fg = Colors.white;
      sh = AppColors.tealDark;
    } else if (state == false) {
      bg = AppColors.orangePale;
      bd = AppColors.orange;
      fg = AppColors.orangeText;
      sh = const Color(0xFFF2C3A3);
    }
    return Semantics(
      button: true,
      label: text,
      child: GestureDetector(
        onTap: onTap,
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 180),
          height: height,
          alignment: Alignment.center,
          decoration: BoxDecoration(
            color: bg,
            borderRadius: BorderRadius.circular(26),
            border: Border.all(color: bd, width: 4),
            boxShadow: [BoxShadow(color: sh, offset: const Offset(0, 5))],
          ),
          child: Text(text, style: txt(fontSize, weight: FontWeight.w800, color: fg, height: 1.2)),
        ),
      ),
    );
  }
}

/// زر الاستماع البرتقالي الكبير.
class ListenButton extends StatelessWidget {
  final VoidCallback onTap;
  final double size;
  const ListenButton({super.key, required this.onTap, this.size = 120});
  @override
  Widget build(BuildContext context) => Semantics(
        button: true,
        label: 'اسمع الصوت',
        child: GestureDetector(
          onTap: onTap,
          child: Container(
            width: size,
            height: size,
            decoration: BoxDecoration(
              color: AppColors.orange,
              shape: BoxShape.circle,
              boxShadow: [
                const BoxShadow(color: Color(0xFFFAD6BE), spreadRadius: 10),
                BoxShadow(color: AppColors.orangeDark.withAlpha(255), offset: const Offset(0, 7)),
              ],
            ),
            child: Icon(Icons.volume_up_rounded, color: Colors.white, size: size * 0.46),
          ),
        ),
      );
}

/// يختار عناصر عشوائية مختلفة.
List<T> pickDistinct<T>(List<T> pool, int n, {List<T> exclude = const []}) {
  final list = pool.where((e) => !exclude.contains(e)).toList()..shuffle();
  return list.take(n).toList();
}

/// حروف تمويه قريبة من الحرف الهدف، من الحروف المتعلَّمة أولاً ثم من الحروف المتشابهة.
List<Letter> distractorsFor(Letter target, int n, {List<Letter>? pool}) {
  final learned = (pool ?? Progress.instance.learnedLetters).where((l) => l.id != target.id).toList();
  final similar = target.similar.map((id) => kLetterById[id]!).toList();
  final out = <Letter>[];
  for (final l in similar) {
    if (out.length < n && (learned.contains(l) || learned.length < n)) out.add(l);
  }
  for (final l in (learned..shuffle())) {
    if (out.length >= n) break;
    if (!out.contains(l)) out.add(l);
  }
  for (final l in similar) {
    if (out.length >= n) break;
    if (!out.contains(l)) out.add(l);
  }
  final rest = kLetters.where((l) => l.id != target.id && !out.contains(l)).toList()..shuffle();
  while (out.length < n) {
    out.add(rest.removeLast());
  }
  return out.take(n).toList();
}
