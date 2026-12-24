import 'package:darb_mobile/features/resources/data/catalog_mapper.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('payment title uses student name instead of status', () {
    final item = mapCatalogItem({
      'id': 'p1',
      'studentName': 'Amina',
      'amount': 120,
      'status': 'PAID',
    });
    expect(item.title, 'Amina');
    expect(item.subtitle, contains('PAID'));
  });

  test('teacher title uses userName', () {
    final item = mapCatalogItem({
      'id': 't1',
      'userName': 'Yusuf',
      'specialization': 'Hifz',
    });
    expect(item.title, 'Yusuf');
  });

  test('parent link title joins parent and student names', () {
    final item = mapCatalogItem({
      'id': 'ps1',
      'parentName': 'Fatima',
      'studentName': 'Omar',
    });
    expect(item.title, 'Fatima → Omar');
  });

  test('attendance title uses student name', () {
    final item = mapCatalogItem({
      'id': 'a1',
      'studentName': 'Amina',
      'circleName': 'Halaqa',
      'status': 'PRESENT',
    });
    expect(item.title, 'Amina');
    expect(item.subtitle, contains('Halaqa'));
  });

  test('circle subtitle prefers teacher name over createdAt', () {
    final item = mapCatalogItem({
      'id': 'c1',
      'name': 'Halaqa',
      'teacherName': 'Yusuf',
      'status': 'PLANNING',
      'createdAt': '2026-12-19T07:33:16.153712Z',
    });
    expect(item.title, 'Halaqa');
    expect(item.subtitle, contains('Yusuf'));
    expect(item.subtitle, isNot(contains('T07:33')));
  });

  test('memorization subtitle does not repeat grade already in title', () {
    final item = mapCatalogItem({
      'id': 'm1',
      'surahNumber': 1,
      'grade': 'GOOD',
      'sessionDate': '2026-12-19',
    });
    expect(item.title, 'Surah 1 · GOOD');
    expect(item.subtitle, '2026-12-19');
  });
}
