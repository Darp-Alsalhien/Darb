// Surah names and ayah counts (names and counts only, never Quran text).
// Primary source: quran.com API v4 chapters, https://api.quran.com/api/v4/chapters
// Cross-checked against: alquran.cloud, https://api.alquran.cloud/v1/surah
// Result: all 114 ayah counts agree (total 6236). Arabic names differ only in
// alif and hamza spelling for 5 surahs (1, 14, 76, 82, 84); the quran.com spelling is used.
// Latin names differ in transliteration for 66 surahs; the quran.com spelling is used.
// Same data as mobile/lib/core/quran/surahs.dart (Flutter copy).

class SurahInfo {
  const SurahInfo(this.number, this.arabicName, this.latinName, this.ayahCount);

  final int number;
  final String arabicName;
  final String latinName;
  final int ayahCount;
}

const int surahCount = 114;

const List<SurahInfo> surahs = [
  SurahInfo(1, "الفاتحة", "Al-Fatihah", 7),
  SurahInfo(2, "البقرة", "Al-Baqarah", 286),
  SurahInfo(3, "آل عمران", "Ali 'Imran", 200),
  SurahInfo(4, "النساء", "An-Nisa", 176),
  SurahInfo(5, "المائدة", "Al-Ma'idah", 120),
  SurahInfo(6, "الأنعام", "Al-An'am", 165),
  SurahInfo(7, "الأعراف", "Al-A'raf", 206),
  SurahInfo(8, "الأنفال", "Al-Anfal", 75),
  SurahInfo(9, "التوبة", "At-Tawbah", 129),
  SurahInfo(10, "يونس", "Yunus", 109),
  SurahInfo(11, "هود", "Hud", 123),
  SurahInfo(12, "يوسف", "Yusuf", 111),
  SurahInfo(13, "الرعد", "Ar-Ra'd", 43),
  SurahInfo(14, "ابراهيم", "Ibrahim", 52),
  SurahInfo(15, "الحجر", "Al-Hijr", 99),
  SurahInfo(16, "النحل", "An-Nahl", 128),
  SurahInfo(17, "الإسراء", "Al-Isra", 111),
  SurahInfo(18, "الكهف", "Al-Kahf", 110),
  SurahInfo(19, "مريم", "Maryam", 98),
  SurahInfo(20, "طه", "Taha", 135),
  SurahInfo(21, "الأنبياء", "Al-Anbya", 112),
  SurahInfo(22, "الحج", "Al-Hajj", 78),
  SurahInfo(23, "المؤمنون", "Al-Mu'minun", 118),
  SurahInfo(24, "النور", "An-Nur", 64),
  SurahInfo(25, "الفرقان", "Al-Furqan", 77),
  SurahInfo(26, "الشعراء", "Ash-Shu'ara", 227),
  SurahInfo(27, "النمل", "An-Naml", 93),
  SurahInfo(28, "القصص", "Al-Qasas", 88),
  SurahInfo(29, "العنكبوت", "Al-'Ankabut", 69),
  SurahInfo(30, "الروم", "Ar-Rum", 60),
  SurahInfo(31, "لقمان", "Luqman", 34),
  SurahInfo(32, "السجدة", "As-Sajdah", 30),
  SurahInfo(33, "الأحزاب", "Al-Ahzab", 73),
  SurahInfo(34, "سبإ", "Saba", 54),
  SurahInfo(35, "فاطر", "Fatir", 45),
  SurahInfo(36, "يس", "Ya-Sin", 83),
  SurahInfo(37, "الصافات", "As-Saffat", 182),
  SurahInfo(38, "ص", "Sad", 88),
  SurahInfo(39, "الزمر", "Az-Zumar", 75),
  SurahInfo(40, "غافر", "Ghafir", 85),
  SurahInfo(41, "فصلت", "Fussilat", 54),
  SurahInfo(42, "الشورى", "Ash-Shuraa", 53),
  SurahInfo(43, "الزخرف", "Az-Zukhruf", 89),
  SurahInfo(44, "الدخان", "Ad-Dukhan", 59),
  SurahInfo(45, "الجاثية", "Al-Jathiyah", 37),
  SurahInfo(46, "الأحقاف", "Al-Ahqaf", 35),
  SurahInfo(47, "محمد", "Muhammad", 38),
  SurahInfo(48, "الفتح", "Al-Fath", 29),
  SurahInfo(49, "الحجرات", "Al-Hujurat", 18),
  SurahInfo(50, "ق", "Qaf", 45),
  SurahInfo(51, "الذاريات", "Adh-Dhariyat", 60),
  SurahInfo(52, "الطور", "At-Tur", 49),
  SurahInfo(53, "النجم", "An-Najm", 62),
  SurahInfo(54, "القمر", "Al-Qamar", 55),
  SurahInfo(55, "الرحمن", "Ar-Rahman", 78),
  SurahInfo(56, "الواقعة", "Al-Waqi'ah", 96),
  SurahInfo(57, "الحديد", "Al-Hadid", 29),
  SurahInfo(58, "المجادلة", "Al-Mujadila", 22),
  SurahInfo(59, "الحشر", "Al-Hashr", 24),
  SurahInfo(60, "الممتحنة", "Al-Mumtahanah", 13),
  SurahInfo(61, "الصف", "As-Saf", 14),
  SurahInfo(62, "الجمعة", "Al-Jumu'ah", 11),
  SurahInfo(63, "المنافقون", "Al-Munafiqun", 11),
  SurahInfo(64, "التغابن", "At-Taghabun", 18),
  SurahInfo(65, "الطلاق", "At-Talaq", 12),
  SurahInfo(66, "التحريم", "At-Tahrim", 12),
  SurahInfo(67, "الملك", "Al-Mulk", 30),
  SurahInfo(68, "القلم", "Al-Qalam", 52),
  SurahInfo(69, "الحاقة", "Al-Haqqah", 52),
  SurahInfo(70, "المعارج", "Al-Ma'arij", 44),
  SurahInfo(71, "نوح", "Nuh", 28),
  SurahInfo(72, "الجن", "Al-Jinn", 28),
  SurahInfo(73, "المزمل", "Al-Muzzammil", 20),
  SurahInfo(74, "المدثر", "Al-Muddaththir", 56),
  SurahInfo(75, "القيامة", "Al-Qiyamah", 40),
  SurahInfo(76, "الانسان", "Al-Insan", 31),
  SurahInfo(77, "المرسلات", "Al-Mursalat", 50),
  SurahInfo(78, "النبإ", "An-Naba", 40),
  SurahInfo(79, "النازعات", "An-Nazi'at", 46),
  SurahInfo(80, "عبس", "'Abasa", 42),
  SurahInfo(81, "التكوير", "At-Takwir", 29),
  SurahInfo(82, "الإنفطار", "Al-Infitar", 19),
  SurahInfo(83, "المطففين", "Al-Mutaffifin", 36),
  SurahInfo(84, "الإنشقاق", "Al-Inshiqaq", 25),
  SurahInfo(85, "البروج", "Al-Buruj", 22),
  SurahInfo(86, "الطارق", "At-Tariq", 17),
  SurahInfo(87, "الأعلى", "Al-A'la", 19),
  SurahInfo(88, "الغاشية", "Al-Ghashiyah", 26),
  SurahInfo(89, "الفجر", "Al-Fajr", 30),
  SurahInfo(90, "البلد", "Al-Balad", 20),
  SurahInfo(91, "الشمس", "Ash-Shams", 15),
  SurahInfo(92, "الليل", "Al-Layl", 21),
  SurahInfo(93, "الضحى", "Ad-Duhaa", 11),
  SurahInfo(94, "الشرح", "Ash-Sharh", 8),
  SurahInfo(95, "التين", "At-Tin", 8),
  SurahInfo(96, "العلق", "Al-'Alaq", 19),
  SurahInfo(97, "القدر", "Al-Qadr", 5),
  SurahInfo(98, "البينة", "Al-Bayyinah", 8),
  SurahInfo(99, "الزلزلة", "Az-Zalzalah", 8),
  SurahInfo(100, "العاديات", "Al-'Adiyat", 11),
  SurahInfo(101, "القارعة", "Al-Qari'ah", 11),
  SurahInfo(102, "التكاثر", "At-Takathur", 8),
  SurahInfo(103, "العصر", "Al-'Asr", 3),
  SurahInfo(104, "الهمزة", "Al-Humazah", 9),
  SurahInfo(105, "الفيل", "Al-Fil", 5),
  SurahInfo(106, "قريش", "Quraysh", 4),
  SurahInfo(107, "الماعون", "Al-Ma'un", 7),
  SurahInfo(108, "الكوثر", "Al-Kawthar", 3),
  SurahInfo(109, "الكافرون", "Al-Kafirun", 6),
  SurahInfo(110, "النصر", "An-Nasr", 3),
  SurahInfo(111, "المسد", "Al-Masad", 5),
  SurahInfo(112, "الإخلاص", "Al-Ikhlas", 4),
  SurahInfo(113, "الفلق", "Al-Falaq", 5),
  SurahInfo(114, "الناس", "An-Nas", 6),
];

/// The surah for a number from 1 to 114, or null for anything else.
SurahInfo? findSurah(Object? number) {
  if (number is! int || number < 1 || number > surahCount) return null;
  return surahs[number - 1];
}

/// The name shown to a person: Arabic for ar, Latin otherwise.
/// An invalid or missing number falls back to the number itself, never to an empty string.
String surahName(Object? number, String languageCode) {
  final surah = findSurah(number);
  if (surah == null) {
    return number == null ? '?' : '$number';
  }
  return languageCode == 'ar' ? surah.arabicName : surah.latinName;
}

/// Label for the picker, for example "78 · النبأ / An-Naba".
String surahOptionLabel(SurahInfo surah) =>
    '${surah.number} · ${surah.arabicName} / ${surah.latinName}';
