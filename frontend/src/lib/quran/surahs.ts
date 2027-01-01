/* Surah names and ayah counts (names and counts only, never Quran text).
 * Primary source: quran.com API v4 chapters, https://api.quran.com/api/v4/chapters
 * Cross-checked against: alquran.cloud, https://api.alquran.cloud/v1/surah
 * Result: all 114 ayah counts agree (total 6236). Arabic names differ only in
 * alif and hamza spelling for 5 surahs (1, 14, 76, 82, 84); the quran.com spelling is used.
 * Latin names differ in transliteration for 66 surahs; the quran.com spelling is used.
 * Same data as mobile/lib/core/quran/surahs.dart (Flutter copy). */
export type Surah = {
  number: number;
  arabicName: string;
  latinName: string;
  ayahCount: number;
};

export const SURAH_COUNT = 114;

export const SURAHS: readonly Surah[] = [
  { number: 1, arabicName: "الفاتحة", latinName: "Al-Fatihah", ayahCount: 7 },
  { number: 2, arabicName: "البقرة", latinName: "Al-Baqarah", ayahCount: 286 },
  { number: 3, arabicName: "آل عمران", latinName: "Ali 'Imran", ayahCount: 200 },
  { number: 4, arabicName: "النساء", latinName: "An-Nisa", ayahCount: 176 },
  { number: 5, arabicName: "المائدة", latinName: "Al-Ma'idah", ayahCount: 120 },
  { number: 6, arabicName: "الأنعام", latinName: "Al-An'am", ayahCount: 165 },
  { number: 7, arabicName: "الأعراف", latinName: "Al-A'raf", ayahCount: 206 },
  { number: 8, arabicName: "الأنفال", latinName: "Al-Anfal", ayahCount: 75 },
  { number: 9, arabicName: "التوبة", latinName: "At-Tawbah", ayahCount: 129 },
  { number: 10, arabicName: "يونس", latinName: "Yunus", ayahCount: 109 },
  { number: 11, arabicName: "هود", latinName: "Hud", ayahCount: 123 },
  { number: 12, arabicName: "يوسف", latinName: "Yusuf", ayahCount: 111 },
  { number: 13, arabicName: "الرعد", latinName: "Ar-Ra'd", ayahCount: 43 },
  { number: 14, arabicName: "ابراهيم", latinName: "Ibrahim", ayahCount: 52 },
  { number: 15, arabicName: "الحجر", latinName: "Al-Hijr", ayahCount: 99 },
  { number: 16, arabicName: "النحل", latinName: "An-Nahl", ayahCount: 128 },
  { number: 17, arabicName: "الإسراء", latinName: "Al-Isra", ayahCount: 111 },
  { number: 18, arabicName: "الكهف", latinName: "Al-Kahf", ayahCount: 110 },
  { number: 19, arabicName: "مريم", latinName: "Maryam", ayahCount: 98 },
  { number: 20, arabicName: "طه", latinName: "Taha", ayahCount: 135 },
  { number: 21, arabicName: "الأنبياء", latinName: "Al-Anbya", ayahCount: 112 },
  { number: 22, arabicName: "الحج", latinName: "Al-Hajj", ayahCount: 78 },
  { number: 23, arabicName: "المؤمنون", latinName: "Al-Mu'minun", ayahCount: 118 },
  { number: 24, arabicName: "النور", latinName: "An-Nur", ayahCount: 64 },
  { number: 25, arabicName: "الفرقان", latinName: "Al-Furqan", ayahCount: 77 },
  { number: 26, arabicName: "الشعراء", latinName: "Ash-Shu'ara", ayahCount: 227 },
  { number: 27, arabicName: "النمل", latinName: "An-Naml", ayahCount: 93 },
  { number: 28, arabicName: "القصص", latinName: "Al-Qasas", ayahCount: 88 },
  { number: 29, arabicName: "العنكبوت", latinName: "Al-'Ankabut", ayahCount: 69 },
  { number: 30, arabicName: "الروم", latinName: "Ar-Rum", ayahCount: 60 },
  { number: 31, arabicName: "لقمان", latinName: "Luqman", ayahCount: 34 },
  { number: 32, arabicName: "السجدة", latinName: "As-Sajdah", ayahCount: 30 },
  { number: 33, arabicName: "الأحزاب", latinName: "Al-Ahzab", ayahCount: 73 },
  { number: 34, arabicName: "سبإ", latinName: "Saba", ayahCount: 54 },
  { number: 35, arabicName: "فاطر", latinName: "Fatir", ayahCount: 45 },
  { number: 36, arabicName: "يس", latinName: "Ya-Sin", ayahCount: 83 },
  { number: 37, arabicName: "الصافات", latinName: "As-Saffat", ayahCount: 182 },
  { number: 38, arabicName: "ص", latinName: "Sad", ayahCount: 88 },
  { number: 39, arabicName: "الزمر", latinName: "Az-Zumar", ayahCount: 75 },
  { number: 40, arabicName: "غافر", latinName: "Ghafir", ayahCount: 85 },
  { number: 41, arabicName: "فصلت", latinName: "Fussilat", ayahCount: 54 },
  { number: 42, arabicName: "الشورى", latinName: "Ash-Shuraa", ayahCount: 53 },
  { number: 43, arabicName: "الزخرف", latinName: "Az-Zukhruf", ayahCount: 89 },
  { number: 44, arabicName: "الدخان", latinName: "Ad-Dukhan", ayahCount: 59 },
  { number: 45, arabicName: "الجاثية", latinName: "Al-Jathiyah", ayahCount: 37 },
  { number: 46, arabicName: "الأحقاف", latinName: "Al-Ahqaf", ayahCount: 35 },
  { number: 47, arabicName: "محمد", latinName: "Muhammad", ayahCount: 38 },
  { number: 48, arabicName: "الفتح", latinName: "Al-Fath", ayahCount: 29 },
  { number: 49, arabicName: "الحجرات", latinName: "Al-Hujurat", ayahCount: 18 },
  { number: 50, arabicName: "ق", latinName: "Qaf", ayahCount: 45 },
  { number: 51, arabicName: "الذاريات", latinName: "Adh-Dhariyat", ayahCount: 60 },
  { number: 52, arabicName: "الطور", latinName: "At-Tur", ayahCount: 49 },
  { number: 53, arabicName: "النجم", latinName: "An-Najm", ayahCount: 62 },
  { number: 54, arabicName: "القمر", latinName: "Al-Qamar", ayahCount: 55 },
  { number: 55, arabicName: "الرحمن", latinName: "Ar-Rahman", ayahCount: 78 },
  { number: 56, arabicName: "الواقعة", latinName: "Al-Waqi'ah", ayahCount: 96 },
  { number: 57, arabicName: "الحديد", latinName: "Al-Hadid", ayahCount: 29 },
  { number: 58, arabicName: "المجادلة", latinName: "Al-Mujadila", ayahCount: 22 },
  { number: 59, arabicName: "الحشر", latinName: "Al-Hashr", ayahCount: 24 },
  { number: 60, arabicName: "الممتحنة", latinName: "Al-Mumtahanah", ayahCount: 13 },
  { number: 61, arabicName: "الصف", latinName: "As-Saf", ayahCount: 14 },
  { number: 62, arabicName: "الجمعة", latinName: "Al-Jumu'ah", ayahCount: 11 },
  { number: 63, arabicName: "المنافقون", latinName: "Al-Munafiqun", ayahCount: 11 },
  { number: 64, arabicName: "التغابن", latinName: "At-Taghabun", ayahCount: 18 },
  { number: 65, arabicName: "الطلاق", latinName: "At-Talaq", ayahCount: 12 },
  { number: 66, arabicName: "التحريم", latinName: "At-Tahrim", ayahCount: 12 },
  { number: 67, arabicName: "الملك", latinName: "Al-Mulk", ayahCount: 30 },
  { number: 68, arabicName: "القلم", latinName: "Al-Qalam", ayahCount: 52 },
  { number: 69, arabicName: "الحاقة", latinName: "Al-Haqqah", ayahCount: 52 },
  { number: 70, arabicName: "المعارج", latinName: "Al-Ma'arij", ayahCount: 44 },
  { number: 71, arabicName: "نوح", latinName: "Nuh", ayahCount: 28 },
  { number: 72, arabicName: "الجن", latinName: "Al-Jinn", ayahCount: 28 },
  { number: 73, arabicName: "المزمل", latinName: "Al-Muzzammil", ayahCount: 20 },
  { number: 74, arabicName: "المدثر", latinName: "Al-Muddaththir", ayahCount: 56 },
  { number: 75, arabicName: "القيامة", latinName: "Al-Qiyamah", ayahCount: 40 },
  { number: 76, arabicName: "الانسان", latinName: "Al-Insan", ayahCount: 31 },
  { number: 77, arabicName: "المرسلات", latinName: "Al-Mursalat", ayahCount: 50 },
  { number: 78, arabicName: "النبإ", latinName: "An-Naba", ayahCount: 40 },
  { number: 79, arabicName: "النازعات", latinName: "An-Nazi'at", ayahCount: 46 },
  { number: 80, arabicName: "عبس", latinName: "'Abasa", ayahCount: 42 },
  { number: 81, arabicName: "التكوير", latinName: "At-Takwir", ayahCount: 29 },
  { number: 82, arabicName: "الإنفطار", latinName: "Al-Infitar", ayahCount: 19 },
  { number: 83, arabicName: "المطففين", latinName: "Al-Mutaffifin", ayahCount: 36 },
  { number: 84, arabicName: "الإنشقاق", latinName: "Al-Inshiqaq", ayahCount: 25 },
  { number: 85, arabicName: "البروج", latinName: "Al-Buruj", ayahCount: 22 },
  { number: 86, arabicName: "الطارق", latinName: "At-Tariq", ayahCount: 17 },
  { number: 87, arabicName: "الأعلى", latinName: "Al-A'la", ayahCount: 19 },
  { number: 88, arabicName: "الغاشية", latinName: "Al-Ghashiyah", ayahCount: 26 },
  { number: 89, arabicName: "الفجر", latinName: "Al-Fajr", ayahCount: 30 },
  { number: 90, arabicName: "البلد", latinName: "Al-Balad", ayahCount: 20 },
  { number: 91, arabicName: "الشمس", latinName: "Ash-Shams", ayahCount: 15 },
  { number: 92, arabicName: "الليل", latinName: "Al-Layl", ayahCount: 21 },
  { number: 93, arabicName: "الضحى", latinName: "Ad-Duhaa", ayahCount: 11 },
  { number: 94, arabicName: "الشرح", latinName: "Ash-Sharh", ayahCount: 8 },
  { number: 95, arabicName: "التين", latinName: "At-Tin", ayahCount: 8 },
  { number: 96, arabicName: "العلق", latinName: "Al-'Alaq", ayahCount: 19 },
  { number: 97, arabicName: "القدر", latinName: "Al-Qadr", ayahCount: 5 },
  { number: 98, arabicName: "البينة", latinName: "Al-Bayyinah", ayahCount: 8 },
  { number: 99, arabicName: "الزلزلة", latinName: "Az-Zalzalah", ayahCount: 8 },
  { number: 100, arabicName: "العاديات", latinName: "Al-'Adiyat", ayahCount: 11 },
  { number: 101, arabicName: "القارعة", latinName: "Al-Qari'ah", ayahCount: 11 },
  { number: 102, arabicName: "التكاثر", latinName: "At-Takathur", ayahCount: 8 },
  { number: 103, arabicName: "العصر", latinName: "Al-'Asr", ayahCount: 3 },
  { number: 104, arabicName: "الهمزة", latinName: "Al-Humazah", ayahCount: 9 },
  { number: 105, arabicName: "الفيل", latinName: "Al-Fil", ayahCount: 5 },
  { number: 106, arabicName: "قريش", latinName: "Quraysh", ayahCount: 4 },
  { number: 107, arabicName: "الماعون", latinName: "Al-Ma'un", ayahCount: 7 },
  { number: 108, arabicName: "الكوثر", latinName: "Al-Kawthar", ayahCount: 3 },
  { number: 109, arabicName: "الكافرون", latinName: "Al-Kafirun", ayahCount: 6 },
  { number: 110, arabicName: "النصر", latinName: "An-Nasr", ayahCount: 3 },
  { number: 111, arabicName: "المسد", latinName: "Al-Masad", ayahCount: 5 },
  { number: 112, arabicName: "الإخلاص", latinName: "Al-Ikhlas", ayahCount: 4 },
  { number: 113, arabicName: "الفلق", latinName: "Al-Falaq", ayahCount: 5 },
  { number: 114, arabicName: "الناس", latinName: "An-Nas", ayahCount: 6 },
];

const BY_NUMBER = new Map(SURAHS.map((surah) => [surah.number, surah]));

/** The surah for a number from 1 to 114, or undefined for anything else. */
export function findSurah(number: unknown): Surah | undefined {
  return typeof number === "number" ? BY_NUMBER.get(number) : undefined;
}

/**
 * The name shown to a person: Arabic for ar, Latin for en and de.
 * An invalid or missing number falls back to the number itself, never to an empty string.
 */
export function surahName(number: unknown, locale: string | undefined): string {
  const surah = findSurah(number);
  if (!surah) {
    return typeof number === "number" && Number.isFinite(number) ? String(number) : "?";
  }
  return locale === "ar" ? surah.arabicName : surah.latinName;
}

/** Label for the picker, for example "78 · النبأ / An-Naba". */
export function surahOptionLabel(surah: Surah): string {
  return `${surah.number} · ${surah.arabicName} / ${surah.latinName}`;
}
