import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../data/letters.dart';
import '../services/progress.dart';
import '../theme.dart';
import '../widgets/common.dart';
import 'lesson_screen.dart';
import 'review_screen.dart';
import 'unit_review_screen.dart';

/// خريطة الرحلة: الحروف الـ٢٨ على طريق متعرّج، مقسّمة إلى ٧ وحدات.
class MapScreen extends StatefulWidget {
  final VoidCallback onOpenGames;
  const MapScreen({super.key, required this.onOpenGames});
  @override
  State<MapScreen> createState() => _MapScreenState();
}

class _MapScreenState extends State<MapScreen> {
  final _currentKey = GlobalKey();

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) => _scrollToCurrent());
  }

  void _scrollToCurrent() {
    final ctx = _currentKey.currentContext;
    if (ctx != null) {
      Scrollable.ensureVisible(ctx, alignment: 0.4, duration: const Duration(milliseconds: 500));
    }
  }

  Future<void> _openLesson(Letter l) async {
    await Navigator.of(context).push(MaterialPageRoute(builder: (_) => LessonScreen(letter: l)));
    if (mounted) WidgetsBinding.instance.addPostFrameCallback((_) => _scrollToCurrent());
  }

  void _locked() {
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(SnackBar(
        content: Text('أكمل الحرف الحالي أولاً لتفتح هذه المحطة', style: txt(15, color: Colors.white)),
      ));
  }

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: Progress.instance,
      builder: (context, _) {
        final p = Progress.instance;
        final due = p.dueReviews();
        return CustomScrollView(
          slivers: [
            SliverToBoxAdapter(child: _header(p)),
            if (due.isNotEmpty) SliverToBoxAdapter(child: _reviewBanner(due)),
            for (int u = 1; u <= kUnitCount; u++) ...[
              SliverToBoxAdapter(child: _unitTitle(u)),
              SliverToBoxAdapter(child: _unitPath(u, p)),
            ],
            if (p.lessonsDone >= kLetters.length) SliverToBoxAdapter(child: _finished()),
            const SliverToBoxAdapter(child: SizedBox(height: 40)),
          ],
        );
      },
    );
  }

  Widget _header(Progress p) => Padding(
        padding: const EdgeInsets.fromLTRB(20, 16, 20, 6),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                const Avatar(),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text('مرحباً يا ${p.childName}', style: txt(15, color: AppColors.muted)),
                      Text('رحلة الحروف', style: txt(26, weight: FontWeight.w800, height: 1.2)),
                    ],
                  ),
                ),
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 6),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(999),
                    boxShadow: const [BoxShadow(color: AppColors.sandLine, offset: Offset(0, 2))],
                  ),
                  child: Row(children: [
                    const StarIcon(size: 22),
                    const SizedBox(width: 4),
                    Text('${p.totalStars}', style: txt(18, weight: FontWeight.w800)),
                  ]),
                ),
              ],
            ),
            const SizedBox(height: 14),
            Text('أكملتَ ${p.lessonsDone} من ٢٨ حرفاً', style: txt(14, color: AppColors.muted)),
            const SizedBox(height: 6),
            ProgressBar(value: p.lessonsDone / kLetters.length),
          ],
        ),
      );

  Widget _reviewBanner(List<Letter> due) => Padding(
        padding: const EdgeInsets.fromLTRB(20, 10, 20, 0),
        child: Material(
          color: AppColors.tealPale,
          borderRadius: BorderRadius.circular(22),
          child: InkWell(
            borderRadius: BorderRadius.circular(22),
            onTap: () => Navigator.of(context).push(
                MaterialPageRoute(builder: (_) => ReviewScreen(letters: due.take(4).toList()))),
            child: Padding(
              padding: const EdgeInsets.all(14),
              child: Row(children: [
                const Owl(size: 44),
                const SizedBox(width: 10),
                Expanded(
                  child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                    Text('مراجعة اليوم', style: txt(18, weight: FontWeight.w800, color: AppColors.tealDark)),
                    Text('حروف تنتظرك: ${due.take(4).map((l) => l.char).join(' ')}',
                        style: txt(15, color: AppColors.tealDark)),
                  ]),
                ),
                const Icon(Icons.play_circle_fill_rounded, color: AppColors.teal, size: 40),
              ]),
            ),
          ),
        ),
      );

  Widget _unitTitle(int u) => Padding(
        padding: const EdgeInsets.fromLTRB(20, 22, 20, 4),
        child: Row(children: [
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
            decoration: BoxDecoration(color: AppColors.sand, borderRadius: BorderRadius.circular(999)),
            child: Text('الوحدة $u', style: txt(14, weight: FontWeight.w600, color: AppColors.muted)),
          ),
          const SizedBox(width: 8),
          const Expanded(child: Divider(color: AppColors.sand, thickness: 2)),
        ]),
      );

  static const _zig = [0.08, 0.38, 0.62, 0.38];

  Widget _unitPath(int u, Progress p) {
    final letters = lettersOfUnit(u);
    return LayoutBuilder(builder: (context, box) {
      final w = box.maxWidth - 40;
      return Padding(
        padding: const EdgeInsets.symmetric(horizontal: 20),
        child: Column(
          children: [
            for (int i = 0; i < letters.length; i++)
              Padding(
                padding: EdgeInsetsDirectional.only(
                    start: p.isCurrent(letters[i]) ? math.min(w * _zig[i], math.max(0.0, w - 236)) : w * _zig[i],
                    top: 8,
                    bottom: 8),
                child: Align(alignment: AlignmentDirectional.centerStart, child: _node(letters[i], p)),
              ),
            Padding(
              padding: EdgeInsetsDirectional.only(start: w * 0.12, top: 8, bottom: 8),
              child: Align(alignment: AlignmentDirectional.centerStart, child: _unitReviewNode(u, p)),
            ),
          ],
        ),
      );
    });
  }

  Widget _node(Letter l, Progress p) {
    if (p.isCurrent(l)) {
      return Row(
        key: _currentKey,
        mainAxisSize: MainAxisSize.min,
        children: [
          Semantics(
            button: true,
            label: 'ابدأ درس حرف ${l.name}',
            child: GestureDetector(
              onTap: () => _openLesson(l),
              child: Container(
                width: 92,
                height: 92,
                alignment: Alignment.center,
                decoration: const BoxDecoration(
                  color: AppColors.orange,
                  shape: BoxShape.circle,
                  boxShadow: [
                    BoxShadow(color: Color(0xFFFAD6BE), spreadRadius: 9),
                    BoxShadow(color: AppColors.orangeDark, offset: Offset(0, 6)),
                  ],
                ),
                child: Text(l.char, style: txt(48, weight: FontWeight.w800, color: Colors.white, height: 1.2)),
              ),
            ),
          ),
          const SizedBox(width: 16),
          Column(mainAxisSize: MainAxisSize.min, children: [
            SpeechBubble(text: 'هيا نتعلّم حرف ${l.name}!', maxWidth: 120),
            const SizedBox(height: 4),
            const Owl(size: 48),
          ]),
        ],
      );
    }
    final done = p.isLessonDone(l);
    return Semantics(
      button: true,
      label: done ? 'حرف ${l.name}، ${p.starsOf(l)} نجوم' : 'حرف ${l.name}، مقفل',
      child: GestureDetector(
        onTap: done ? () => _openLesson(l) : _locked,
        child: Column(mainAxisSize: MainAxisSize.min, children: [
          Stack(clipBehavior: Clip.none, children: [
            Container(
              width: 72,
              height: 72,
              alignment: Alignment.center,
              decoration: BoxDecoration(
                color: done ? Colors.white : AppColors.locked,
                shape: BoxShape.circle,
                border: done ? Border.all(color: AppColors.tealLight, width: 4) : null,
              ),
              child: Text(l.char,
                  style: txt(34, weight: FontWeight.w800, color: done ? AppColors.teal : AppColors.lockedText, height: 1.2)),
            ),
            if (!done)
              const PositionedDirectional(
                bottom: -4,
                end: -4,
                child: CircleAvatar(
                    radius: 13,
                    backgroundColor: Colors.white,
                    child: Icon(Icons.lock_rounded, size: 14, color: AppColors.lockedText)),
              ),
            if (done && p.isMastered(l))
              const PositionedDirectional(
                top: -4,
                end: -4,
                child: CircleAvatar(
                    radius: 12,
                    backgroundColor: AppColors.teal,
                    child: Icon(Icons.check_rounded, size: 16, color: Colors.white)),
              ),
          ]),
          if (done) Transform.translate(offset: const Offset(0, -6), child: StarRow(stars: p.starsOf(l))),
        ]),
      ),
    );
  }

  Widget _unitReviewNode(int u, Progress p) {
    final open = p.isUnitReviewUnlocked(u);
    final done = p.isUnitReviewDone(u);
    return Semantics(
      button: true,
      label: open ? 'مراجعة الوحدة $u' : 'مراجعة الوحدة $u، مقفلة',
      child: GestureDetector(
        onTap: open
            ? () => Navigator.of(context).push(MaterialPageRoute(builder: (_) => UnitReviewScreen(unit: u)))
            : _locked,
        child: Row(mainAxisSize: MainAxisSize.min, children: [
          Container(
            width: 64,
            height: 64,
            decoration: BoxDecoration(
              color: open ? (done ? AppColors.star : const Color(0xFFFFF1CC)) : AppColors.locked,
              borderRadius: BorderRadius.circular(20),
              border: open && !done ? Border.all(color: AppColors.star, width: 3) : null,
            ),
            child: Icon(Icons.emoji_events_rounded,
                size: 34, color: open ? (done ? Colors.white : const Color(0xFFB57A0A)) : AppColors.lockedText),
          ),
          const SizedBox(width: 10),
          Text(done ? 'أنهيتَ مراجعة الوحدة' : 'مراجعة الوحدة',
              style: txt(15, weight: FontWeight.w600, color: open ? AppColors.ink : AppColors.lockedText)),
        ]),
      ),
    );
  }

  Widget _finished() => Padding(
        padding: const EdgeInsets.all(20),
        child: Column(children: [
          const Owl(size: 90, happy: true),
          const SizedBox(height: 8),
          Text('أكملتَ الحروف كلها! أنت بطل الحروف', textAlign: TextAlign.center, style: txt(22, weight: FontWeight.w800)),
          const SizedBox(height: 12),
          BigButton(label: 'العب وراجع', icon: Icons.sports_esports_rounded, onTap: widget.onOpenGames),
        ]),
      );
}
