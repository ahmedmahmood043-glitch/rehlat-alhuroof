import 'package:flutter_test/flutter_test.dart';
import 'package:rehlat_alhuroof/data/letters.dart';

void main() {
  test('الحروف ٢٨ حرفاً بترتيب صحيح ومعرّفات فريدة', () {
    expect(kLetters.length, 28);
    for (int i = 0; i < kLetters.length; i++) {
      expect(kLetters[i].index, i);
    }
    expect(kLetterById.length, 28);
  });

  test('كل كلمة تبدأ بحرفها', () {
    for (final l in kLetters) {
      final first = l.word.substring(0, 1);
      if (l.id == 'alif') {
        expect(first, 'أ');
      } else {
        expect(first, l.char, reason: l.word);
      }
      expect(l.wordHead + l.wordTail, l.word);
    }
  });

  test('الحروف المتشابهة موجودة', () {
    for (final l in kLetters) {
      for (final s in l.similar) {
        expect(kLetterById.containsKey(s), isTrue, reason: '${l.id} -> $s');
      }
    }
  });

  test('سبع وحدات في كل منها أربعة حروف', () {
    for (int u = 1; u <= kUnitCount; u++) {
      expect(lettersOfUnit(u).length, 4);
    }
  });
}
