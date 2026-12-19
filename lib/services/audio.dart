import 'package:audioplayers/audioplayers.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';

import '../data/letters.dart';
import 'progress.dart';

/// عبارات البومة المسجّلة (اختيارية). الملف: assets/audio/voice/<key>.mp3
class Voice {
  static const welcome = 'welcome';
  static const praise1 = 'praise_1'; // أحسنت!
  static const praise2 = 'praise_2'; // رائع!
  static const praise3 = 'praise_3'; // ممتاز!
  static const tryAgain = 'try_again'; // قريب! حاول مرة أخرى
  static const listenChoose = 'listen_choose'; // اسمع واختر الحرف
  static const doesStart = 'does_start'; // هل تبدأ الكلمة بهذا الحرف؟
  static const traceIt = 'trace_it'; // اكتب الحرف بإصبعك
  static const formStart = 'form_start'; // أين الحرف في أول الكلمة؟
  static const formMiddle = 'form_middle'; // أين الحرف في وسط الكلمة؟
  static const formEnd = 'form_end'; // أين الحرف في آخر الكلمة؟
  static const whichSyllable = 'which_syllable'; // اسمع واختر الحركة
  static const lessonDone = 'lesson_done'; // انتهى الدرس، أحسنت!
  static const restTime = 'rest_time'; // حان وقت الراحة
  static const catchLetter = 'catch_letter'; // اصطد هذا الحرف
  static const matchPicture = 'match_picture'; // بأي حرف تبدأ الصورة؟

  static const praises = [praise1, praise2, praise3];
}

/// يشغّل الأصوات المسجّلة. إن لم يكن الملف موجوداً بعد، يتجاهله بهدوء.
class Audio {
  Audio._();
  static final Audio instance = Audio._();

  final AudioPlayer _player = AudioPlayer();
  Set<String> _assets = {};
  bool _ready = false;

  Future<void> init() async {
    try {
      final manifest = await AssetManifest.loadFromAssetBundle(rootBundle);
      _assets = manifest.listAssets().toSet();
    } catch (e) {
      debugPrint('Asset manifest failed: $e');
    }
    await _player.setReleaseMode(ReleaseMode.stop);
    _ready = true;
  }

  /// [path] نسبي إلى مجلد assets، مثل audio/words/baa.mp3
  bool has(String path) => _assets.contains('assets/$path');
  bool hasImage(String fullPath) => _assets.contains(fullPath);

  /// يعيد true إذا شُغّل الصوت فعلاً.
  Future<bool> play(String path) async {
    if (!_ready || !Progress.instance.soundOn || !has(path)) return false;
    try {
      await _player.stop();
      await _player.play(AssetSource(path));
      return true;
    } catch (e) {
      debugPrint('Audio failed for $path: $e');
      return false;
    }
  }

  Future<bool> voice(String key) => play('audio/voice/$key.mp3');
  Future<bool> letterSound(Letter l) => play(l.soundAsset);
  Future<bool> letterName(Letter l) => play(l.nameAsset);
  Future<bool> syllable(Letter l, int h) => play(l.syllableAsset(h));
  Future<bool> word(Letter l) => play(l.wordAudioAsset);

  Future<void> praise() => voice(Voice.praises[DateTime.now().millisecond % 3]);

  Future<void> stop() => _player.stop();
}
