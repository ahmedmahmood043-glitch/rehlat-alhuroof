/// بيانات الحروف الـ٢٨ كما في منهج «رحلة الحروف».
///
/// [id] اسم لاتيني قصير يُستعمل في أسماء ملفات الصوت والصور، مثل:
///   assets/audio/letters/baa_sound.mp3
///   assets/audio/words/baa.mp3
///   assets/images/words/baa.png
class Letter {
  final int index; // 0..27
  final String id;
  final String char;
  final String name;
  final String word; // مشكولة
  final bool connectsAfter; // هل يتصل بما بعده؟
  final String note; // ملاحظة للوالدين والمعلم
  final List<String> similar; // حروف تُخلط به عادة (معرّفات)

  const Letter({
    required this.index,
    required this.id,
    required this.char,
    required this.name,
    required this.word,
    required this.connectsAfter,
    required this.note,
    required this.similar,
  });

  int get unit => index ~/ 4 + 1;

  static const tatweel = '\u0640';

  String get isolated => char;
  String get initial => connectsAfter ? '$char$tatweel' : char;
  String get medial => connectsAfter ? '$tatweel$char$tatweel' : '$tatweel$char';
  String get finalForm => '$tatweel$char';

  /// الحرف مع الفتحة والضمة والكسرة.
  List<String> get syllables {
    if (id == 'alif') return const ['أَ', 'أُ', 'إِ'];
    return ['$char\u064E', '$char\u064F', '$char\u0650'];
  }

  static const harakaKeys = ['fatha', 'damma', 'kasra'];
  static const harakaNames = ['فتحة', 'ضمة', 'كسرة'];

  /// بداية الكلمة (الحرف الأول مع حركاته) لتلوينها.
  String get wordHead {
    int i = 1;
    while (i < word.length && _isMark(word.codeUnitAt(i))) {
      i++;
    }
    return word.substring(0, i);
  }

  String get wordTail => word.substring(wordHead.length);

  static bool _isMark(int c) => (c >= 0x064B && c <= 0x0652) || c == 0x0670;

  // مسارات الملفات
  String get soundAsset => syllableAsset(0); // صوت الحرف = الحرف بالفتحة
  String get nameAsset => 'audio/letters/${id}_name.mp3';
  String syllableAsset(int h) => 'audio/letters/${id}_${harakaKeys[h]}.mp3';
  String get wordAudioAsset => 'audio/words/$id.mp3';
  String get imageAsset => 'assets/images/words/$id.png';
}

const List<Letter> kLetters = [
  Letter(index: 0, id: 'alif', char: 'ا', name: 'ألف', word: 'أَرْنَب', connectsAfter: false,
      note: 'لا يتصل بما بعده، ويُقدَّم مع الهمزة فوقه', similar: ['lam', 'waw', 'dal']),
  Letter(index: 1, id: 'baa', char: 'ب', name: 'باء', word: 'بَطَّة', connectsAfter: true,
      note: 'نقطة واحدة تحت', similar: ['taa', 'thaa', 'noon']),
  Letter(index: 2, id: 'taa', char: 'ت', name: 'تاء', word: 'تُفَّاحَة', connectsAfter: true,
      note: 'نقطتان فوق؛ يُخلط بالطاء في النطق', similar: ['baa', 'thaa', 'tah']),
  Letter(index: 3, id: 'thaa', char: 'ث', name: 'ثاء', word: 'ثَعْلَب', connectsAfter: true,
      note: 'ثلاث نقاط؛ يُخلط بالتاء والسين', similar: ['taa', 'seen', 'thal']),
  Letter(index: 4, id: 'jeem', char: 'ج', name: 'جيم', word: 'جَمَل', connectsAfter: true,
      note: 'النقطة داخل الحرف', similar: ['haa', 'khaa', 'dal']),
  Letter(index: 5, id: 'haa', char: 'ح', name: 'حاء', word: 'حِصَان', connectsAfter: true,
      note: 'حرف حلقي يحتاج تدريباً على النطق؛ يُخلط بالهاء', similar: ['jeem', 'khaa', 'heh']),
  Letter(index: 6, id: 'khaa', char: 'خ', name: 'خاء', word: 'خَرُوف', connectsAfter: true,
      note: 'نقطة فوق', similar: ['haa', 'jeem', 'ghain']),
  Letter(index: 7, id: 'dal', char: 'د', name: 'دال', word: 'دُبّ', connectsAfter: false,
      note: 'لا يتصل بما بعده', similar: ['thal', 'raa', 'dad']),
  Letter(index: 8, id: 'thal', char: 'ذ', name: 'ذال', word: 'ذُرَة', connectsAfter: false,
      note: 'يُخلط بالزاي والدال في النطق', similar: ['dal', 'zay', 'zah']),
  Letter(index: 9, id: 'raa', char: 'ر', name: 'راء', word: 'رُمَّان', connectsAfter: false,
      note: 'ينزل تحت السطر، ولا يتصل بما بعده', similar: ['zay', 'dal', 'waw']),
  Letter(index: 10, id: 'zay', char: 'ز', name: 'زاي', word: 'زَرَافَة', connectsAfter: false,
      note: 'مثل الراء مع نقطة', similar: ['raa', 'thal', 'zah']),
  Letter(index: 11, id: 'seen', char: 'س', name: 'سين', word: 'سَمَكَة', connectsAfter: true,
      note: 'ثلاث أسنان بلا نقاط', similar: ['sheen', 'sad', 'thaa']),
  Letter(index: 12, id: 'sheen', char: 'ش', name: 'شين', word: 'شَمْس', connectsAfter: true,
      note: 'ثلاث نقاط فوق الأسنان', similar: ['seen', 'thaa', 'sad']),
  Letter(index: 13, id: 'sad', char: 'ص', name: 'صاد', word: 'صَقْر', connectsAfter: true,
      note: 'حرف مفخّم؛ يُخلط بالسين', similar: ['dad', 'seen', 'tah']),
  Letter(index: 14, id: 'dad', char: 'ض', name: 'ضاد', word: 'ضِفْدَع', connectsAfter: true,
      note: 'صوت خاص بالعربية؛ يُخلط بالدال والظاء', similar: ['sad', 'dal', 'zah']),
  Letter(index: 15, id: 'tah', char: 'ط', name: 'طاء', word: 'طَائِرَة', connectsAfter: true,
      note: 'حرف مفخّم؛ يُخلط بالتاء', similar: ['zah', 'taa', 'sad']),
  Letter(index: 16, id: 'zah', char: 'ظ', name: 'ظاء', word: 'ظَرْف', connectsAfter: true,
      note: 'يُخلط بالضاد والذال', similar: ['tah', 'dad', 'thal']),
  Letter(index: 17, id: 'ain', char: 'ع', name: 'عين', word: 'عُصْفُور', connectsAfter: true,
      note: 'حرف حلقي، وأشكاله الأربعة مختلفة جداً', similar: ['ghain', 'alif', 'haa']),
  Letter(index: 18, id: 'ghain', char: 'غ', name: 'غين', word: 'غَيْمَة', connectsAfter: true,
      note: 'مثل العين مع نقطة', similar: ['ain', 'khaa', 'faa']),
  Letter(index: 19, id: 'faa', char: 'ف', name: 'فاء', word: 'فَرَاشَة', connectsAfter: true,
      note: 'نقطة فوق؛ يُخلط بالقاف في الكتابة', similar: ['qaf', 'ghain', 'waw']),
  Letter(index: 20, id: 'qaf', char: 'ق', name: 'قاف', word: 'قِطَّة', connectsAfter: true,
      note: 'نقطتان وينزل تحت السطر؛ يُخلط بالكاف', similar: ['faa', 'kaf', 'ghain']),
  Letter(index: 21, id: 'kaf', char: 'ك', name: 'كاف', word: 'كُرَة', connectsAfter: true,
      note: 'شكله في البداية والوسط يختلف عن آخره', similar: ['qaf', 'lam', 'taa']),
  Letter(index: 22, id: 'lam', char: 'ل', name: 'لام', word: 'لَيْمُون', connectsAfter: true,
      note: 'يُدرَّس معه «لا» في درس ملحق', similar: ['kaf', 'alif', 'noon']),
  Letter(index: 23, id: 'meem', char: 'م', name: 'ميم', word: 'مَوْز', connectsAfter: true,
      note: 'رأسه دائرة صغيرة', similar: ['noon', 'faa', 'heh']),
  Letter(index: 24, id: 'noon', char: 'ن', name: 'نون', word: 'نَحْلَة', connectsAfter: true,
      note: 'يشبه الباء في البداية والوسط', similar: ['baa', 'taa', 'meem']),
  Letter(index: 25, id: 'heh', char: 'ه', name: 'هاء', word: 'هِلَال', connectsAfter: true,
      note: 'أشكاله الأربعة مختلفة؛ يُخلط بالتاء المربوطة', similar: ['haa', 'taa', 'meem']),
  Letter(index: 26, id: 'waw', char: 'و', name: 'واو', word: 'وَرْدَة', connectsAfter: false,
      note: 'لا يتصل بما بعده، وهو حرف مد', similar: ['raa', 'faa', 'dal']),
  Letter(index: 27, id: 'yaa', char: 'ي', name: 'ياء', word: 'يَد', connectsAfter: true,
      note: 'نقطتان تحت، وهو حرف مد', similar: ['noon', 'baa', 'taa']),
];

final Map<String, Letter> kLetterById = {for (final l in kLetters) l.id: l};

const int kUnitCount = 7;

List<Letter> lettersOfUnit(int unit) =>
    kLetters.where((l) => l.unit == unit).toList();
