/// Canonical day codes submitted in `daysOfWeek`.
///
/// Matches the API example `SUN,TUE,THU`: English three-letter codes, comma
/// separated, no spaces, Sunday-first week order.
const kCircleDayCodes = <String>[
  'SUN',
  'MON',
  'TUE',
  'WED',
  'THU',
  'FRI',
  'SAT',
];

const _aliases = <String, String>{
  'SUN': 'SUN',
  'SUNDAY': 'SUN',
  'MON': 'MON',
  'MONDAY': 'MON',
  'TUE': 'TUE',
  'TUES': 'TUE',
  'TUESDAY': 'TUE',
  'WED': 'WED',
  'WEDNESDAY': 'WED',
  'THU': 'THU',
  'THUR': 'THU',
  'THURS': 'THU',
  'THURSDAY': 'THU',
  'FRI': 'FRI',
  'FRIDAY': 'FRI',
  'SAT': 'SAT',
  'SATURDAY': 'SAT',
};

/// Encodes selected day codes in canonical week order, e.g. `SUN,TUE,THU`.
String encodeCircleDays(Iterable<String> selected) {
  final set = selected.map((code) => code.toUpperCase()).toSet();
  return kCircleDayCodes.where(set.contains).join(',');
}

/// Parses a stored `daysOfWeek` string into canonical codes.
///
/// Returns `null` when [raw] is non-empty but cannot be parsed, so the original
/// text can be kept and submitted unchanged.
Set<String>? parseCircleDays(String raw) {
  final trimmed = raw.trim();
  if (trimmed.isEmpty) return <String>{};
  final parts = trimmed
      .split(RegExp(r'[,;/\s]+'))
      .map((part) => part.trim())
      .where((part) => part.isNotEmpty)
      .toList(growable: false);
  if (parts.isEmpty) return <String>{};
  final selected = <String>{};
  for (final part in parts) {
    final code = _aliases[part.toUpperCase()];
    if (code == null) return null;
    selected.add(code);
  }
  return selected;
}

/// Weekday codes starting at [firstDayOfWeekIndex] (0 = Sunday).
List<String> circleDaysInLocaleOrder(int firstDayOfWeekIndex) {
  final start = firstDayOfWeekIndex.clamp(0, 6);
  return [
    for (var i = 0; i < 7; i++) kCircleDayCodes[(start + i) % 7],
  ];
}
