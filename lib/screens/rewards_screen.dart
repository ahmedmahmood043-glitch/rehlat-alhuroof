import 'package:flutter/material.dart';

import '../data/badges.dart';
import '../services/progress.dart';
import '../theme.dart';
import '../widgets/common.dart';
import 'parents/parent_gate.dart';

const kWeekDays = ['الأحد', 'الاثنين', 'الثلاثاء', 'الأربعاء', 'الخميس', 'الجمعة', 'السبت'];
String shortDay(DateTime d) => kWeekDays[d.weekday % 7].replaceFirst('ال', '');

/// جوائز الطفل: النجوم وأيام التعلّم والشارات.
class RewardsScreen extends StatelessWidget {
  const RewardsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: Progress.instance,
      builder: (context, _) {
        final p = Progress.instance;
        final now = DateTime.now();
        final days = [for (int i = 6; i >= 0; i--) now.subtract(Duration(days: i))];
        return ListView(
          padding: const EdgeInsets.fromLTRB(20, 16, 20, 24),
          children: [
            Row(children: [
              Expanded(child: Text('جوائزي', style: txt(26, weight: FontWeight.w800))),
              TextButton.icon(
                onPressed: () => openParentArea(context),
                icon: const Icon(Icons.lock_rounded, size: 18, color: AppColors.muted),
                label: Text('للوالدين', style: txt(15, color: AppColors.muted)),
                style: TextButton.styleFrom(
                  backgroundColor: Colors.white,
                  minimumSize: const Size(44, 44),
                  shape: const StadiumBorder(),
                  padding: const EdgeInsets.symmetric(horizontal: 14),
                ),
              ),
            ]),
            const SizedBox(height: 14),
            Container(
              padding: const EdgeInsets.all(18),
              decoration: BoxDecoration(
                color: AppColors.teal,
                borderRadius: BorderRadius.circular(28),
                boxShadow: const [BoxShadow(color: AppColors.tealDark, offset: Offset(0, 5))],
              ),
              child: Row(children: [
                Expanded(
                  child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                    Text('مجموع نجومك', style: txt(15, color: const Color(0xFFCFF0EA))),
                    Row(children: [
                      const StarIcon(size: 36),
                      const SizedBox(width: 6),
                      Text('${p.totalStars}', style: txt(40, weight: FontWeight.w800, color: Colors.white, height: 1.2)),
                    ]),
                    Text('أتقنتَ ${p.masteredCount} حروف، وأكملت ${p.lessonsDone} درساً',
                        style: txt(14, color: const Color(0xFFCFF0EA))),
                  ]),
                ),
                const Owl(size: 78, happy: true),
              ]),
            ),
            const SizedBox(height: 16),
            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(24),
                boxShadow: const [BoxShadow(color: AppColors.sandLine, offset: Offset(0, 2))],
              ),
              child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                Text('أيام التعلّم هذا الأسبوع', style: txt(16, weight: FontWeight.w600)),
                const SizedBox(height: 10),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    for (final d in days)
                      Column(children: [
                        Container(
                          width: 36,
                          height: 36,
                          decoration: BoxDecoration(
                            shape: BoxShape.circle,
                            color: p.activeOn(d) ? AppColors.star : (dayKey(d) == todayKey() ? Colors.white : AppColors.sand),
                            border: dayKey(d) == todayKey() && !p.activeOn(d)
                                ? Border.all(color: AppColors.orange, width: 3)
                                : null,
                          ),
                          child: p.activeOn(d) ? const Icon(Icons.check_rounded, color: Colors.white, size: 20) : null,
                        ),
                        const SizedBox(height: 4),
                        Text(dayKey(d) == todayKey() ? 'اليوم' : shortDay(d),
                            style: txt(12,
                                color: dayKey(d) == todayKey() ? AppColors.ink : AppColors.muted,
                                weight: dayKey(d) == todayKey() ? FontWeight.w800 : FontWeight.w400)),
                      ]),
                  ],
                ),
                if (p.streak > 1) ...[
                  const SizedBox(height: 10),
                  Text('${p.streak} أيام متتالية، استمر!', style: txt(15, weight: FontWeight.w600, color: AppColors.orange)),
                ],
              ]),
            ),
            const SizedBox(height: 18),
            Text('شاراتي', style: txt(18, weight: FontWeight.w800)),
            const SizedBox(height: 10),
            GridView.count(
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              crossAxisCount: 3,
              mainAxisSpacing: 12,
              crossAxisSpacing: 12,
              childAspectRatio: 0.82,
              children: [
                for (final b in kBadges) _BadgeTile(badge: b, earned: b.earned(p)),
              ],
            ),
          ],
        );
      },
    );
  }
}

class _BadgeTile extends StatelessWidget {
  final BadgeDef badge;
  final bool earned;
  const _BadgeTile({required this.badge, required this.earned});
  @override
  Widget build(BuildContext context) => Tooltip(
        message: badge.hint,
        triggerMode: TooltipTriggerMode.tap,
        child: Column(children: [
          Container(
            width: 72,
            height: 72,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              color: earned ? AppColors.orangePale : AppColors.locked,
              border: earned ? Border.all(color: AppColors.orange, width: 4) : null,
            ),
            child: Icon(badge.icon, size: 34, color: earned ? AppColors.orangeText : AppColors.lockedText),
          ),
          const SizedBox(height: 6),
          Text(badge.title,
              textAlign: TextAlign.center,
              style: txt(13, weight: earned ? FontWeight.w800 : FontWeight.w400, color: earned ? AppColors.ink : AppColors.muted)),
        ]),
      );
}
