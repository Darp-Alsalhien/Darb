import '../domain/entities/catalog_item.dart';

CatalogItem mapCatalogItem(Map<String, dynamic> raw) {
  final id = _firstString(raw, const [
        'id',
        'profileId',
        'resourceId',
        'userId',
        'mosqueId',
        'kind',
      ]) ??
      raw.hashCode.toString();

  final title = _titleFor(raw) ?? id;
  final subtitle = _subtitleFor(raw, title);

  final fields = <String, String>{};
  raw.forEach((key, value) {
    if (value == null) return;
    if (value is Map) {
      value.forEach((nestedKey, nestedValue) {
        if (nestedValue == null || nestedValue is Map || nestedValue is List) {
          return;
        }
        fields['$key.$nestedKey'] = _displayValue('$nestedKey', nestedValue);
      });
      return;
    }
    if (value is List) return;
    fields[key] = _displayValue(key, value);
  });

  return CatalogItem(
    id: id,
    title: title,
    subtitle: subtitle == title ? null : subtitle,
    fields: fields,
  );
}

String? _titleFor(Map<String, dynamic> raw) {
  final parentName = _firstString(raw, const ['parentName']);
  final studentName = _firstString(raw, const ['studentName']);
  if (parentName != null && studentName != null) {
    return '$parentName → $studentName';
  }

  final named = _firstString(raw, const [
    'fullName',
    'name',
    'studentName',
    'userName',
    'userFullName',
    'title',
    'subject',
    'summary',
    'content',
    'mosqueName',
    'email',
    'circleName',
  ]);
  if (named != null) return named;

  final surah = raw['surahNumber']?.toString();
  if (surah != null && surah.isNotEmpty) {
    final grade = raw['grade']?.toString();
    return grade == null || grade.isEmpty ? 'Surah $surah' : 'Surah $surah · $grade';
  }

  return _firstString(raw, const ['status', 'kind']);
}

String? _subtitleFor(Map<String, dynamic> raw, String title) {
  final parts = <String>[];
  for (final key in const [
    'teacherName',
    'circleName',
    'sessionDate',
    'amount',
    'status',
    'email',
    'role',
    'city',
    'mosqueName',
    'grade',
    'membershipStatus',
    'absenceReason',
    'level',
    'startTime',
    'dueDate',
  ]) {
    final rawValue = raw[key];
    if (rawValue == null) continue;
    final value = _displayValue(key, rawValue).trim();
    if (value.isEmpty || value == title || title.contains(value)) continue;
    if (parts.contains(value)) continue;
    parts.add(value);
    if (parts.length == 2) break;
  }
  if (parts.isEmpty) return null;
  return parts.join(' · ');
}

String? _firstString(Map<String, dynamic> raw, List<String> keys) {
  for (final key in keys) {
    final value = raw[key];
    if (value == null) continue;
    final text = value.toString().trim();
    if (text.isNotEmpty) return text;
  }
  return null;
}

String _displayValue(String key, Object value) {
  final text = value.toString();
  if (key.endsWith('At') || key.endsWith('Date') || key.endsWith('Time')) {
    return _formatTemporal(text);
  }
  return text;
}

String _formatTemporal(String text) {
  final parsed = DateTime.tryParse(text);
  if (parsed != null) {
    final local = parsed.toLocal();
    final date =
        '${local.year.toString().padLeft(4, '0')}-${local.month.toString().padLeft(2, '0')}-${local.day.toString().padLeft(2, '0')}';
    if (text.contains('T')) {
      final time =
          '${local.hour.toString().padLeft(2, '0')}:${local.minute.toString().padLeft(2, '0')}';
      return '$date $time';
    }
    return date;
  }
  if (RegExp(r'^\d{2}:\d{2}:\d{2}').hasMatch(text)) {
    return text.substring(0, 5);
  }
  return text;
}
