import '../../features/lookups/domain/entities/lookup_option.dart';

List<LookupOption> teachersForMosque(
  List<LookupOption> teachers,
  String? mosqueId,
) {
  if (mosqueId == null || mosqueId.isEmpty) return teachers;
  return teachers
      .where((teacher) => teacher.extra['mosqueId'] == mosqueId)
      .toList(growable: false);
}

List<LookupOption> enrollmentsForCircle(
  List<LookupOption> enrollments,
  String? circleId,
) {
  if (circleId == null || circleId.isEmpty) return enrollments;
  return enrollments
      .where((enrollment) => enrollment.extra['circleId'] == circleId)
      .toList(growable: false);
}

List<LookupOption> circlesForStudent(
  List<LookupOption> circles,
  List<LookupOption> enrollments,
  String? studentId,
) {
  if (studentId == null || studentId.isEmpty) return circles;
  final circleIds = enrollments
      .where((enrollment) {
        if (enrollment.extra['studentId'] != studentId) return false;
        final status =
            (enrollment.extra['status'] ?? enrollment.subtitle ?? 'ACTIVE')
                .toUpperCase();
        return status == 'ACTIVE';
      })
      .map((enrollment) => enrollment.extra['circleId'])
      .whereType<String>()
      .where((id) => id.isNotEmpty)
      .toSet();
  return circles
      .where((circle) => circleIds.contains(circle.id))
      .toList(growable: false);
}
