import 'package:flutter/material.dart';

import '../services/audio.dart';
import '../services/progress.dart';
import '../theme.dart';
import '../widgets/common.dart';

/// أول شاشة: يُدخل الوالد اسم الطفل وعمره.
class OnboardingScreen extends StatefulWidget {
  const OnboardingScreen({super.key});
  @override
  State<OnboardingScreen> createState() => _OnboardingScreenState();
}

class _OnboardingScreenState extends State<OnboardingScreen> {
  final _name = TextEditingController();
  int _age = 5;
  int _avatar = 0;

  @override
  void initState() {
    super.initState();
    Audio.instance.voice(Voice.welcome);
  }

  @override
  void dispose() {
    _name.dispose();
    super.dispose();
  }

  void _start() {
    final n = _name.text.trim();
    if (n.isEmpty) return;
    Progress.instance.setProfile(name: n, age: _age, avatarIndex: _avatar);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.fromLTRB(24, 32, 24, 24),
          children: [
            const Center(child: Owl(size: 110, happy: true)),
            const SizedBox(height: 12),
            Text('أهلاً بكم في رحلة الحروف',
                textAlign: TextAlign.center, style: txt(28, weight: FontWeight.w800)),
            const SizedBox(height: 6),
            Text('هذه الخطوة للوالدين: عرّفونا بطفلكم.',
                textAlign: TextAlign.center, style: txt(16, color: AppColors.muted)),
            const SizedBox(height: 28),
            Text('اسم الطفل', style: txt(17, weight: FontWeight.w600)),
            const SizedBox(height: 8),
            TextField(
              controller: _name,
              textInputAction: TextInputAction.done,
              onChanged: (_) => setState(() {}),
              style: txt(20, weight: FontWeight.w600),
              decoration: InputDecoration(
                hintText: 'مثلاً: سارة',
                filled: true,
                fillColor: Colors.white,
                border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(18), borderSide: const BorderSide(color: AppColors.sandLine)),
                enabledBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(18), borderSide: const BorderSide(color: AppColors.sandLine)),
              ),
            ),
            const SizedBox(height: 22),
            Text('العمر', style: txt(17, weight: FontWeight.w600)),
            const SizedBox(height: 8),
            Wrap(
              spacing: 10,
              runSpacing: 10,
              children: [
                for (int a = 3; a <= 8; a++)
                  ChoiceChip(
                    label: Text('$a سنوات', style: txt(16, weight: FontWeight.w600, color: _age == a ? Colors.white : AppColors.ink)),
                    selected: _age == a,
                    selectedColor: AppColors.teal,
                    backgroundColor: Colors.white,
                    showCheckmark: false,
                    onSelected: (_) => setState(() => _age = a),
                  ),
              ],
            ),
            const SizedBox(height: 22),
            Text('اختر لوناً', style: txt(17, weight: FontWeight.w600)),
            const SizedBox(height: 8),
            Row(
              children: [
                for (int i = 0; i < kAvatarColors.length; i++)
                  Padding(
                    padding: const EdgeInsetsDirectional.only(end: 12),
                    child: Semantics(
                      button: true,
                      selected: _avatar == i,
                      label: 'لون ${i + 1}',
                      child: GestureDetector(
                        onTap: () => setState(() => _avatar = i),
                        child: Container(
                          width: 48,
                          height: 48,
                          decoration: BoxDecoration(
                            color: kAvatarColors[i],
                            shape: BoxShape.circle,
                            border: Border.all(color: _avatar == i ? AppColors.teal : Colors.transparent, width: 4),
                          ),
                        ),
                      ),
                    ),
                  ),
              ],
            ),
            const SizedBox(height: 36),
            BigButton(
              label: 'لنبدأ الرحلة',
              icon: Icons.arrow_back_rounded,
              onTap: _name.text.trim().isEmpty ? null : _start,
            ),
          ],
        ),
      ),
    );
  }
}
