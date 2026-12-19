/// Returns whether a catalog row belongs to [selectedMosqueId].
///
/// Attendance, enrollment, and parent-student payloads omit `mosqueId`, so
/// those rows are resolved through [circleMosqueById] or [studentMosqueById].
/// Rows that cannot be resolved are excluded while a mosque is selected.
bool recordMatchesSelectedMosque({
  required Map<String, dynamic> raw,
  required String selectedMosqueId,
  Map<String, String>? circleMosqueById,
  Map<String, String>? studentMosqueById,
}) {
  final mosqueId = raw['mosqueId']?.toString();
  if (mosqueId != null && mosqueId.isNotEmpty) {
    return mosqueId == selectedMosqueId;
  }

  final circleId = raw['circleId']?.toString();
  if (circleId != null &&
      circleId.isNotEmpty &&
      circleMosqueById != null) {
    return circleMosqueById[circleId] == selectedMosqueId;
  }

  final studentId = (raw['studentId'] ??
          (studentMosqueById != null ? raw['id'] : null))
      ?.toString();
  if (studentId != null &&
      studentId.isNotEmpty &&
      studentMosqueById != null) {
    return studentMosqueById[studentId] == selectedMosqueId;
  }

  return false;
}
