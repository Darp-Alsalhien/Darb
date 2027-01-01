import 'dart:convert';

import 'package:flutter_secure_storage/flutter_secure_storage.dart';

import '../domain/celebration.dart';

/// Remembers per student what was on screen last time, for celebrations.
class JourneySeenStore {
  JourneySeenStore({FlutterSecureStorage? storage})
    : _storage = storage ?? const FlutterSecureStorage();

  final FlutterSecureStorage _storage;

  static String _key(String studentId) => 'darb.journey_seen.$studentId';

  Future<SeenProgress?> read(String studentId) async {
    final raw = await _storage.read(key: _key(studentId));
    if (raw == null) return null;
    final Object? json;
    try {
      json = jsonDecode(raw);
    } on FormatException {
      return null;
    }
    if (json is! Map) return null;
    return SeenProgress(
      juz: (json['juz'] as num?)?.toInt() ?? 0,
      level: (json['level'] as num?)?.toInt() ?? 1,
      badges: {...?(json['badges'] as List?)?.whereType<String>()},
    );
  }

  Future<void> write(String studentId, SeenProgress seen) => _storage.write(
    key: _key(studentId),
    value: jsonEncode({
      'juz': seen.juz,
      'level': seen.level,
      'badges': seen.badges.toList(),
    }),
  );
}
