import 'package:flutter/material.dart';

import '../../data/letters.dart';
import '../../services/progress.dart';
import '../../theme.dart';
import '../../widgets/common.dart';
import '../rewards_screen.dart' show shortDay;

/// لوحة الوالدين: التقدّم، والحروف الصعبة، والإعدادات.
class ParentsDashboard extends StatelessWidget {
  const ParentsDashboard({super.key});

  @override
  Widget build(BuildContext context) {
    return Theme(
      data: Theme.of(context).copyWith(scaffoldBackgroundColor: AppColors.parentGround),
      child: Scaffold(
        body: SafeArea(
          child: ListenableBuilder(
            listenable: Progress.instance,
            builder: (context, _) {
              final p = Progress.instance;
              return ListView(
                padding: const EdgeInsets.fromLTRB(20, 8, 20, 32),
                children: [
                  Row(children: [
                    RoundIconButton(
                        icon: Icons.arrow_back_rounded, tooltip: 'رجوع', onTap: () => Navigator.of(context).pop()),
                    const SizedBox(width: 12),
                    Expanded(child: Text('لوحة الوالدين', style: txt(22, weight: FontWeight.w800))),
                  ]),
                  const SizedBox(height: 16),
                  _childCard(context, p),
                  const SizedBox(height: 14),
                  Row(children: [
                    _stat('${p.minutesThisWeek}', 'دقيقة تعلّم هذا الأسبوع', AppColors.teal),
                    const SizedBox(width: 10),
                    _stat('${p.lessonsDone} / ٢٨', 'دروس مكتملة', AppColors.teal),
                    const SizedBox(width: 10),
                    _stat('${p.masteredCount}', 'حروف متقنة', AppColors.orangeText),
                  ]),
                  const SizedBox(height: 14),
                  _card(
                    title: 'دقائق التعلّم يومياً',
                    trailing: 'الهدف ${p.sessionMinutes} دقائق',
                    child: _MinutesChart(p: p),
                  ),
                  const SizedBox(height: 14),
                  _card(title: 'يحتاج إلى تدريب', child: _weak(p)),
                  const SizedBox(height: 14),
                  _card(title: 'الحروف', child: _lettersGrid(p)),
                  const SizedBox(height: 14),
                  _card(title: 'الإعدادات', child: _settings(context, p)),
                  const SizedBox(height: 14),
                  _card(
                    title: 'نصائح',
                    child: Text(
                      '• جلسة قصيرة كل يوم أفضل من جلسة طويلة مرة في الأسبوع.\n'
                      '• اجلس مع طفلك في الدروس الأولى وردّد معه الأصوات.\n'
                      '• امدحه على المحاولة لا على النتيجة فقط.\n'
                      '• الحروف التي تظهر في «يحتاج إلى تدريب» تتكرر له تلقائياً في المراجعة.',
                      style: txt(15, height: 1.7),
                    ),
                  ),
                ],
              );
            },
          ),
        ),
      ),
    );
  }

  Widget _childCard(BuildContext context, Progress p) => _card(
        child: Row(children: [
          const Avatar(size: 48),
          const SizedBox(width: 12),
          Expanded(
            child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Text(p.childName, style: txt(18, weight: FontWeight.w800)),
              Text('${p.childAge} سنوات · ${p.streak} أيام متتالية', style: txt(14, color: AppColors.muted)),
            ]),
          ),
          TextButton(onPressed: () => _editChild(context, p), child: Text('تعديل', style: txt(15, color: AppColors.teal))),
        ]),
      );

  Future<void> _editChild(BuildContext context, Progress p) async {
    final name = TextEditingController(text: p.childName);
    int age = p.childAge;
    await showDialog<void>(
      context: context,
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, set) => AlertDialog(
          title: Text('بيانات الطفل', style: txt(20, weight: FontWeight.w800)),
          content: Column(mainAxisSize: MainAxisSize.min, children: [
            TextField(controller: name, decoration: const InputDecoration(labelText: 'الاسم'), style: txt(18)),
            const SizedBox(height: 16),
            Row(children: [
              Text('العمر', style: txt(16)),
              const Spacer(),
              IconButton(
                  tooltip: 'أصغر',
                  onPressed: age > 3 ? () => set(() => age--) : null,
                  icon: const Icon(Icons.remove_circle_outline)),
              Text('$age', style: txt(20, weight: FontWeight.w800)),
              IconButton(
                  tooltip: 'أكبر',
                  onPressed: age < 10 ? () => set(() => age++) : null,
                  icon: const Icon(Icons.add_circle_outline)),
            ]),
          ]),
          actions: [
            TextButton(onPressed: () => Navigator.of(ctx).pop(), child: Text('إلغاء', style: txt(16))),
            FilledButton(
              onPressed: () {
                if (name.text.trim().isNotEmpty) {
                  p.setProfile(name: name.text.trim(), age: age, avatarIndex: p.avatar);
                }
                Navigator.of(ctx).pop();
              },
              child: Text('حفظ', style: txt(16, color: Colors.white)),
            ),
          ],
        ),
      ),
    );
    name.dispose();
  }

  Widget _stat(String value, String label, Color color) => Expanded(
        child: Container(
          padding: const EdgeInsets.all(12),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(18),
            border: Border.all(color: const Color(0xFFE6DFD2)),
          ),
          child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Text(value, style: txt(24, weight: FontWeight.w800, color: color, height: 1.2)),
            Text(label, style: txt(12, color: AppColors.muted, height: 1.4)),
          ]),
        ),
      );

  Widget _card({String? title, String? trailing, required Widget child}) => Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(20),
          border: Border.all(color: const Color(0xFFE6DFD2)),
        ),
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          if (title != null)
            Padding(
              padding: const EdgeInsets.only(bottom: 10),
              child: Row(children: [
                Expanded(child: Text(title, style: txt(17, weight: FontWeight.w800))),
                if (trailing != null) Text(trailing, style: txt(13, color: AppColors.muted)),
              ]),
            ),
          child,
        ]),
      );

  Widget _weak(Progress p) {
    final weak = p.weakLetters();
    if (weak.isEmpty) {
      return Text('لا توجد حروف صعبة حتى الآن. أحسنتم!', style: txt(15, color: AppColors.muted));
    }
    return Column(children: [
      for (final e in weak)
        Padding(
          padding: const EdgeInsets.symmetric(vertical: 6),
          child: Row(children: [
            Container(
              width: 44,
              height: 44,
              alignment: Alignment.center,
              decoration: BoxDecoration(color: AppColors.orangePale, borderRadius: BorderRadius.circular(12)),
              child: Text(e.key.char, style: txt(26, weight: FontWeight.w800, color: AppColors.orangeText, height: 1.2)),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                Text('حرف ${e.key.name}', style: txt(15, weight: FontWeight.w800)),
                Text(e.value, style: txt(13, color: AppColors.muted)),
                Text('ملاحظة: ${e.key.note}', style: txt(13, color: AppColors.muted)),
              ]),
            ),
          ]),
        ),
    ]);
  }

  Widget _lettersGrid(Progress p) => Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Wrap(spacing: 6, runSpacing: 6, children: [
          for (final l in kLetters)
            Container(
              width: 38,
              height: 38,
              alignment: Alignment.center,
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(10),
                color: p.isMastered(l)
                    ? AppColors.teal
                    : (p.isLessonDone(l) ? AppColors.tealPale : AppColors.locked),
              ),
              child: Text(l.char,
                  style: txt(20,
                      weight: FontWeight.w800,
                      height: 1.2,
                      color: p.isMastered(l)
                          ? Colors.white
                          : (p.isLessonDone(l) ? AppColors.tealDark : AppColors.lockedText))),
            ),
        ]),
        const SizedBox(height: 10),
        Wrap(spacing: 14, children: [
          _legend(AppColors.teal, 'متقن'),
          _legend(AppColors.tealPale, 'تعلّمه'),
          _legend(AppColors.locked, 'لم يبدأ'),
        ]),
      ]);

  Widget _legend(Color c, String t) => Row(mainAxisSize: MainAxisSize.min, children: [
        Container(width: 14, height: 14, decoration: BoxDecoration(color: c, borderRadius: BorderRadius.circular(4))),
        const SizedBox(width: 4),
        Text(t, style: txt(13, color: AppColors.muted)),
      ]);

  Widget _settings(BuildContext context, Progress p) => Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Text('مدة الجلسة اليومية', style: txt(15)),
        const SizedBox(height: 8),
        SegmentedButton<int>(
          segments: [
            for (final m in const [5, 10, 15, 20]) ButtonSegment(value: m, label: Text('$m د', style: txt(15))),
          ],
          selected: {p.sessionMinutes},
          showSelectedIcon: false,
          onSelectionChanged: (s) => p.setSessionMinutes(s.first),
        ),
        const SizedBox(height: 4),
        Text('بعدها تقترح البومة على الطفل أخذ استراحة.', style: txt(13, color: AppColors.muted)),
        const Divider(height: 28),
        SwitchListTile(
          contentPadding: EdgeInsets.zero,
          value: p.soundOn,
          onChanged: p.setSoundOn,
          title: Text('الأصوات', style: txt(15)),
          activeColor: AppColors.tealLight,
        ),
        const Divider(height: 20),
        TextButton.icon(
          onPressed: () => _confirmReset(context, p),
          icon: const Icon(Icons.restart_alt_rounded, color: Color(0xFFB3261E)),
          label: Text('مسح التقدّم والبدء من جديد', style: txt(15, color: const Color(0xFFB3261E))),
        ),
      ]);

  Future<void> _confirmReset(BuildContext context, Progress p) async {
    final ok = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text('مسح التقدّم؟', style: txt(20, weight: FontWeight.w800)),
        content: Text('ستُحذف كل النجوم والدروس المكتملة. لا يمكن التراجع عن هذا.', style: txt(16)),
        actions: [
          TextButton(onPressed: () => Navigator.of(ctx).pop(false), child: Text('إلغاء', style: txt(16))),
          FilledButton(
            style: FilledButton.styleFrom(backgroundColor: const Color(0xFFB3261E)),
            onPressed: () => Navigator.of(ctx).pop(true),
            child: Text('مسح', style: txt(16, color: Colors.white)),
          ),
        ],
      ),
    );
    if (ok == true) await p.resetAll();
  }
}

class _MinutesChart extends StatelessWidget {
  final Progress p;
  const _MinutesChart({required this.p});

  @override
  Widget build(BuildContext context) {
    final now = DateTime.now();
    final days = [for (int i = 6; i >= 0; i--) now.subtract(Duration(days: i))];
    final mins = [for (final d in days) p.minutesOn(d)];
    final goal = p.sessionMinutes;
    final top = [goal * 1.5, ...mins.map((m) => m.toDouble())].reduce((a, b) => a > b ? a : b);
    const h = 110.0;
    return Column(children: [
      SizedBox(
        height: h,
        child: Stack(children: [
          Positioned(
            left: 0,
            right: 0,
            bottom: h * goal / top,
            child: Container(height: 1.5, color: const Color(0xFFF2C3A3)),
          ),
          Positioned.fill(
            child: Row(
            crossAxisAlignment: CrossAxisAlignment.end,
            mainAxisAlignment: MainAxisAlignment.spaceAround,
            children: [
              for (int i = 0; i < 7; i++)
                Tooltip(
                  message: '${mins[i]} دقيقة',
                  child: Container(
                    width: 24,
                    height: mins[i] == 0 ? 3 : (h * mins[i] / top).clamp(4.0, h).toDouble(),
                    decoration: BoxDecoration(
                      color: mins[i] == 0
                          ? AppColors.sand
                          : (i == 6 ? AppColors.star : AppColors.tealLight),
                      borderRadius: const BorderRadius.vertical(top: Radius.circular(7)),
                    ),
                  ),
                ),
            ],
          ),
          ),
        ]),
      ),
      const Divider(height: 1),
      const SizedBox(height: 6),
      Row(
        mainAxisAlignment: MainAxisAlignment.spaceAround,
        children: [
          for (int i = 0; i < 7; i++)
            SizedBox(
              width: 40,
              child: Text(i == 6 ? 'اليوم' : shortDay(days[i]),
                  textAlign: TextAlign.center,
                  style: txt(11, color: i == 6 ? AppColors.ink : AppColors.muted, weight: i == 6 ? FontWeight.w800 : FontWeight.w400)),
            ),
        ],
      ),
    ]);
  }
}
