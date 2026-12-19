import 'dart:async';

import 'package:flutter/material.dart';

import '../services/audio.dart';
import '../services/progress.dart';
import '../theme.dart';
import '../widgets/common.dart';
import 'games_screen.dart';
import 'map_screen.dart';
import 'rewards_screen.dart';

/// الشاشة الرئيسية بأقسامها الثلاثة، وتحسب وقت التعلّم اليومي.
class HomeShell extends StatefulWidget {
  const HomeShell({super.key});
  @override
  State<HomeShell> createState() => _HomeShellState();
}

class _HomeShellState extends State<HomeShell> with WidgetsBindingObserver {
  int _tab = 0;
  Timer? _clock;
  bool _active = true;
  static const _tick = 30;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    _clock = Timer.periodic(const Duration(seconds: _tick), (_) => _onTick());
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    _clock?.cancel();
    super.dispose();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    _active = state == AppLifecycleState.resumed;
    if (!_active) Progress.instance.saveNow();
  }

  void _onTick() {
    if (!_active) return;
    final p = Progress.instance;
    p.addSeconds(_tick);
    if (p.sessionLimitReached && mounted) {
      p.markRestShown();
      _showRest();
    }
  }

  void _showRest() {
    Audio.instance.voice(Voice.restTime);
    showDialog<void>(
      context: context,
      builder: (ctx) => AlertDialog(
        backgroundColor: AppColors.ground,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(28)),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Owl(size: 90, happy: true),
            const SizedBox(height: 12),
            Text('أحسنت اليوم!', style: txt(24, weight: FontWeight.w800)),
            const SizedBox(height: 4),
            Text('تعلّمت كثيراً، حان وقت الراحة واللعب.',
                textAlign: TextAlign.center, style: txt(17, color: AppColors.muted)),
            const SizedBox(height: 18),
            BigButton(label: 'حسناً', onTap: () => Navigator.of(ctx).pop()),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        bottom: false,
        child: IndexedStack(
          index: _tab,
          children: [
            MapScreen(onOpenGames: () => setState(() => _tab = 1)),
            const GamesScreen(),
            const RewardsScreen(),
          ],
        ),
      ),
      bottomNavigationBar: NavigationBarTheme(
        data: NavigationBarThemeData(
          backgroundColor: Colors.white,
          indicatorColor: AppColors.tealPale,
          labelTextStyle: WidgetStateProperty.resolveWith(
            (s) => txt(13,
                weight: s.contains(WidgetState.selected) ? FontWeight.w800 : FontWeight.w400,
                color: s.contains(WidgetState.selected) ? AppColors.teal : AppColors.muted),
          ),
        ),
        child: NavigationBar(
          selectedIndex: _tab,
          onDestinationSelected: (i) => setState(() => _tab = i),
          destinations: const [
            NavigationDestination(
                icon: Icon(Icons.map_outlined, color: AppColors.muted),
                selectedIcon: Icon(Icons.map_rounded, color: AppColors.teal),
                label: 'الرحلة'),
            NavigationDestination(
                icon: Icon(Icons.sports_esports_outlined, color: AppColors.muted),
                selectedIcon: Icon(Icons.sports_esports_rounded, color: AppColors.teal),
                label: 'الألعاب'),
            NavigationDestination(
                icon: Icon(Icons.emoji_events_outlined, color: AppColors.muted),
                selectedIcon: Icon(Icons.emoji_events_rounded, color: AppColors.teal),
                label: 'جوائزي'),
          ],
        ),
      ),
    );
  }
}
