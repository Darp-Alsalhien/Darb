import '../../../app/nav/role_nav.dart';
import '../../workspace/domain/entities/workspace_profile.dart';

/// Resolves the GET list path for a catalog destination.
///
/// Role-sensitive endpoints (attendance, students) must not hit staff-only
/// collection routes for STUDENT/PARENT — that returns 403.
String? resourceListPath({
  required AppDestination destination,
  WorkspaceProfile? profile,
  String? role,
  String? selectedStudentId,
  String? selectedMosqueId,
  String? selectedCircleId,
}) {
  final normalized = role == null || role.isEmpty
      ? null
      : normalizeRole(role);
  final mosqueId = _firstNonEmpty(selectedMosqueId, profile?.mosqueId);
  final studentId = _firstNonEmpty(
    selectedStudentId,
    profile?.studentId,
  );

  switch (destination) {
    case AppDestination.admin:
      if (normalized == 'MOSQUE_ADMIN') {
        return '/api/v1/mosque-admins/join-requests';
      }
      return '/api/v1/admin/stuck-work';
    case AppDestination.mosques:
      return '/api/v1/mosques';
    case AppDestination.mosqueAdmins:
      return '/api/v1/mosque-admins';
    case AppDestination.teachers:
      return '/api/v1/teachers';
    case AppDestination.students:
      if (normalized == 'PARENT') {
        return '/api/v1/parent-students/my-children';
      }
      return '/api/v1/students';
    case AppDestination.parentStudents:
      return '/api/v1/parent-students';
    case AppDestination.circles:
      return '/api/v1/circles';
    case AppDestination.enrollments:
      return '/api/v1/enrollments';
    case AppDestination.attendance:
      // The circle list is staff only (403 for students and parents).
      if (selectedCircleId != null &&
          selectedCircleId.isNotEmpty &&
          normalized != 'STUDENT' &&
          normalized != 'PARENT') {
        return '/api/v1/attendance/circle/$selectedCircleId';
      }
      if (studentId != null) {
        return '/api/v1/attendance/student/$studentId';
      }
      if (normalized == 'STUDENT' || normalized == 'PARENT') {
        return null;
      }
      return '/api/v1/attendance';
    case AppDestination.achievements:
      if (studentId != null &&
          (normalized == 'STUDENT' ||
              normalized == 'PARENT' ||
              (selectedStudentId != null && selectedStudentId.isNotEmpty))) {
        return '/api/v1/achievements/student/$studentId';
      }
      if (normalized == 'STUDENT' || normalized == 'PARENT') {
        return null;
      }
      if (normalized == 'TEACHER') {
        // Mosque collection is admin-only; teacher lists are fanned out in datasource.
        return null;
      }
      if (mosqueId != null) {
        return '/api/v1/achievements/mosque/$mosqueId';
      }
      return null;
    case AppDestination.messages:
      return '/api/v1/messages/mine';
    case AppDestination.notifications:
      return '/api/v1/notifications/mine';
    case AppDestination.payments:
      if (mosqueId != null) {
        return '/api/v1/payments/mosque/$mosqueId';
      }
      return '/api/v1/payments';
    case AppDestination.reports:
      if (mosqueId == null) return null;
      return '/api/v1/reports/mosque/$mosqueId';
    case AppDestination.progress:
      if (studentId != null &&
          (normalized == 'STUDENT' ||
              normalized == 'PARENT' ||
              profile?.studentId == studentId ||
              (selectedStudentId != null && selectedStudentId.isNotEmpty))) {
        return '/api/v1/memorization/student/$studentId';
      }
      if (normalized == 'PARENT' && studentId != null) {
        return '/api/v1/memorization/student/$studentId';
      }
      return null;
    case AppDestination.profile:
      return '/api/v1/users/me';
    case AppDestination.home:
      return '/api/v1/me/profile';
    case AppDestination.journey:
      return null;
  }
}

String? _firstNonEmpty(String? a, [String? b, String? c]) {
  for (final value in [a, b, c]) {
    if (value != null && value.isNotEmpty) return value;
  }
  return null;
}
