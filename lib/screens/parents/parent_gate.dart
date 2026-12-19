import 'dart:math';

import 'package:flutter/material.dart';

import '../../theme.dart';
import 'parents_dashboard.dart';

/// سؤال حسابي بسيط يمنع الطفل من فتح منطقة الوالدين.
Future<void> openParentArea(BuildContext context) async {
  final r = Random();
  final a = 3 + r.nextInt(7), b = 3 + r.nextInt(7);
  final answer = a * b;
  final options = <int>{answer};
  while (options.length < 4) {
    options.add(answer + (r.nextInt(13) - 6));
  }
  final list = options.where((x) => x > 0).toList()..shuffle();
  final ok = await showDialog<bool>(
    context: context,
    builder: (ctx) => AlertDialog(
      backgroundColor: AppColors.parentGround,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24)),
      title: Text('للوالدين فقط', style: txt(20, weight: FontWeight.w800)),
      content: Column(mainAxisSize: MainAxisSize.min, children: [
        Text('كم يساوي $a × $b ؟', style: txt(22, weight: FontWeight.w600)),
        const SizedBox(height: 16),
        Wrap(spacing: 10, runSpacing: 10, alignment: WrapAlignment.center, children: [
          for (final o in list)
            SizedBox(
              width: 96,
              height: 52,
              child: OutlinedButton(
                onPressed: () => Navigator.of(ctx).pop(o == answer),
                child: Text('$o', style: txt(20, weight: FontWeight.w600)),
              ),
            ),
        ]),
      ]),
      actions: [
        TextButton(onPressed: () => Navigator.of(ctx).pop(false), child: Text('إلغاء', style: txt(16))),
      ],
    ),
  );
  if (ok == true && context.mounted) {
    await Navigator.of(context).push(MaterialPageRoute(builder: (_) => const ParentsDashboard()));
  }
}
