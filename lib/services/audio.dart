import 'package:audioplayers/audioplayers.dart';
import 'package:flutter_tts/flutter_tts.dart';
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

  /// نص كل عبارة، يُنطق بالصوت الاصطناعي إن لم تُسجَّل.
  static const texts = {
    welcome: 'أهلاً بك في رحلة الحروف!',
    praise1: 'أحسنت!',
    praise2: 'رائع!',
    praise3: 'ممتاز!',
    tryAgain: 'قريب! حاول مرة أخرى',
    listenChoose: 'اسمع واختر الحرف',
    doesStart: 'هل تبدأ الكلمة بهذا الحرف؟',
    traceIt: 'اكتب الحرف بإصبعك، ابدأ من اليمين',
    formStart: 'أين الحرف في أول الكلمة؟',
    formMiddle: 'أين الحرف في وسط الكلمة؟',
    formEnd: 'أين الحرف في آخر الكلمة؟',
    whichSyllable: 'اسمع واختر الحركة الصحيحة',
    lessonDone: 'انتهى الدرس، أحسنت!',
    restTime: 'تعلّمت كثيراً اليوم، حان وقت الراحة',
    catchLetter: 'اصطد كل الحروف المشابهة لهذا الحرف',
    matchPicture: 'بأي حرف تبدأ هذه الكلمة؟',
  };
}

/// يشغّل الأصوات المسجّلة، وإن لم يكن الملف موجوداً ينطق النص بالصوت الاصطناعي في الجوال.
class Audio {
  Audio._();
  static final Audio instance = Audio._();

  final AudioPlayer _player = AudioPlayer();
  final FlutterTts _tts = FlutterTts();
  Set<String> _assets = {};
  bool _ready = false;
  bool _ttsReady = false;

  Future<void> init() async {
    try {
      final manifest = await AssetManifest.loadFromAssetBundle(rootBundle);
      _assets = manifest.listAssets().toSet();
    } catch (e) {
      debugPrint('Asset manifest failed: $e');
    }
    await _player.setReleaseMode(ReleaseMode.stop);
    await _initTts();
    _ready = true;
  }

  Future<void> _initTts() async {
    try {
      for (final lang in const ['ar-SA', 'ar-EG', 'ar-AE', 'ar']) {
        final ok = await _tts.isLanguageAvailable(lang);
        if (ok == true || ok == 1) {
          await _tts.setLanguage(lang);
          _ttsReady = true;
          break;
        }
      }
      if (!_ttsReady) {
        final r = await _tts.setLanguage('ar');
        _ttsReady = r == 1 || r == true;
      }
      await _tts.setSpeechRate(0.38); // أبطأ قليلاً ليناسب الأطفال
      await _tts.setPitch(1.1);
      await _tts.setVolume(1.0);
      await _tts.awaitSpeakCompletion(true); // لتتابع العبارات دون أن تقطع إحداها الأخرى
    } catch (e) {
      debugPrint('TTS init failed: $e');
      _ttsReady = false;
    }
  }

  /// هل يتوفّر صوت عربي اصطناعي على هذا الجوال؟
  bool get hasSyntheticVoice => _ttsReady;

  Future<bool> _speak(String text) async {
    if (!_ttsReady) return false;
    try {
      await _player.stop();
      await _tts.stop();
      await _tts.speak(text);
      return true;
    } catch (e) {
      debugPrint('TTS failed for $text: $e');
      return false;
    }
  }

  /// [path] نسبي إلى مجلد assets، مثل audio/words/baa.mp3
  bool has(String path) => _assets.contains('assets/$path');
  bool hasImage(String fullPath) => _assets.contains(fullPath);

  /// يشغّل التسجيل إن وُجد، وإلا ينطق [speak] بالصوت الاصطناعي.
  /// يعيد true إذا سُمع صوت فعلاً.
  Future<bool> play(String path, {String? speak}) async {
    if (!_ready || !Progress.instance.soundOn) return false;
    if (has(path)) {
      try {
        await _tts.stop();
        await _player.stop();
        await _player.play(AssetSource(path));
        return true;
      } catch (e) {
        debugPrint('Audio failed for $path: $e');
      }
    }
    if (speak != null) return _speak(speak);
    return false;
  }

  Future<bool> voice(String key) => play('audio/voice/$key.mp3', speak: Voice.texts[key]);
  Future<bool> letterSound(Letter l) => play(l.soundAsset, speak: l.syllables[0]);
  Future<bool> letterName(Letter l) => play(l.nameAsset, speak: l.name);
  Future<bool> syllable(Letter l, int h) => play(l.syllableAsset(h), speak: l.syllables[h]);
  Future<bool> word(Letter l) => play(l.wordAudioAsset, speak: l.word);

  Future<void> praise() => voice(Voice.praises[DateTime.now().millisecond % 3]);

  Future<void> stop() async {
    await _player.stop();
    try {
      await _tts.stop();
    } catch (_) {}
  }
}
