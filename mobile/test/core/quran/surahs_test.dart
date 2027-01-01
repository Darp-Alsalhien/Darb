import 'package:flutter_test/flutter_test.dart';

import 'package:darb_mobile/core/quran/surahs.dart';

void main() {
  group('surah data', () {
    test('has 114 entries with numbers 1 to 114 and no gaps', () {
      expect(surahs, hasLength(114));
      expect(surahCount, 114);
      for (var i = 0; i < surahs.length; i++) {
        expect(surahs[i].number, i + 1);
      }
    });

    test('every name is non-empty, trimmed and unique', () {
      final arabic = <String>{};
      final latin = <String>{};
      for (final surah in surahs) {
        expect(surah.arabicName.trim(), isNotEmpty, reason: '${surah.number}');
        expect(surah.latinName.trim(), isNotEmpty, reason: '${surah.number}');
        expect(surah.arabicName, isNot(contains('  ')), reason: '${surah.number}');
        expect(surah.latinName, isNot(contains('  ')), reason: '${surah.number}');
        expect(arabic.add(surah.arabicName), isTrue, reason: 'duplicate ${surah.number}');
        expect(latin.add(surah.latinName), isTrue, reason: 'duplicate ${surah.number}');
      }
    });

    test('ayah counts add up to 6236', () {
      expect(surahs.fold<int>(0, (sum, s) => sum + s.ayahCount), 6236);
      expect(surahs.every((s) => s.ayahCount >= 1), isTrue);
    });

    test('surah 78 is An-Naba with 40 ayat', () {
      final surah = findSurah(78)!;
      expect(surah.latinName, 'An-Naba');
      expect(surah.ayahCount, 40);
      expect(surahOptionLabel(surah), '78 · ${surah.arabicName} / An-Naba');
    });
  });

  group('surahName', () {
    test('uses Arabic for ar and Latin for en and de', () {
      expect(surahName(78, 'ar'), findSurah(78)!.arabicName);
      expect(surahName(78, 'en'), 'An-Naba');
      expect(surahName(78, 'de'), 'An-Naba');
    });

    test('falls back to the number for invalid or missing input, never empty', () {
      for (final bad in <Object?>[null, 0, 115, -3, 'x', 2.5]) {
        final name = surahName(bad, 'en');
        expect(name, isNotEmpty, reason: '$bad');
      }
      expect(surahName(0, 'en'), '0');
      expect(surahName(115, 'ar'), '115');
      expect(surahName('78', 'en'), '78');
      expect(surahName(null, 'en'), '?');
    });

    test('findSurah is null outside 1 to 114', () {
      expect(findSurah(0), isNull);
      expect(findSurah(115), isNull);
      expect(findSurah(null), isNull);
      expect(findSurah(1)?.number, 1);
    });
  });
}
