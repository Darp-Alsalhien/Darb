import 'package:material_ui/material_ui.dart';

/// Destinations mirrored from the web `APP_NAV_ITEMS` role matrix.
enum AppDestination {
  home,
  admin,
  mosques,
  mosqueAdmins,
  teachers,
  students,
  parentStudents,
  circles,
  enrollments,
  attendance,
  achievements,
  messages,
  notifications,
  payments,
  reports,
  profile,
  progress,
  journey,
}

typedef RoleSet = Set<String>;

final class NavDestination {
  const NavDestination({
    required this.id,
    required this.path,
    required this.roles,
    required this.icon,
    required this.labelKey,
  });

  final AppDestination id;
  final String path;
  final RoleSet roles;
  final IconData icon;
  final String labelKey;
}

const _allRoles = {
  'SUPER_ADMIN',
  'MOSQUE_ADMIN',
  'TEACHER',
  'STUDENT',
  'PARENT',
};

const _adminRoles = {'SUPER_ADMIN', 'MOSQUE_ADMIN'};
const _staffRoles = {'SUPER_ADMIN', 'MOSQUE_ADMIN', 'TEACHER'};

/// Staff who can create memorization / attendance (web `STAFF_ROLES`).
const kStaffMutateRoles = _staffRoles;

/// Admins who can create circles (API + web `canManageCircles` — not TEACHER).
const kCircleMutateRoles = _adminRoles;

const kNavDestinations = <NavDestination>[
  NavDestination(
    id: AppDestination.journey,
    path: '/journey',
    roles: {'STUDENT'},
    icon: Icons.route_outlined,
    labelKey: 'navMyPath',
  ),
  NavDestination(
    id: AppDestination.admin,
    path: '/admin',
    roles: _adminRoles,
    icon: Icons.dashboard_outlined,
    labelKey: 'navAdmin',
  ),
  NavDestination(
    id: AppDestination.mosques,
    path: '/mosques',
    roles: _adminRoles,
    icon: Icons.account_balance_outlined,
    labelKey: 'navMosques',
  ),
  NavDestination(
    id: AppDestination.mosqueAdmins,
    path: '/mosque-admins',
    roles: {'SUPER_ADMIN'},
    icon: Icons.admin_panel_settings_outlined,
    labelKey: 'navMosqueAdmins',
  ),
  NavDestination(
    id: AppDestination.teachers,
    path: '/teachers',
    roles: _adminRoles,
    icon: Icons.school_outlined,
    labelKey: 'navTeachers',
  ),
  NavDestination(
    id: AppDestination.students,
    path: '/students',
    roles: {'SUPER_ADMIN', 'MOSQUE_ADMIN', 'TEACHER', 'PARENT'},
    icon: Icons.groups_outlined,
    labelKey: 'navStudents',
  ),
  NavDestination(
    id: AppDestination.parentStudents,
    path: '/parent-students',
    roles: _adminRoles,
    icon: Icons.family_restroom_outlined,
    labelKey: 'navParentStudents',
  ),
  NavDestination(
    id: AppDestination.circles,
    path: '/circles',
    roles: _allRoles,
    icon: Icons.circle_outlined,
    labelKey: 'navCircles',
  ),
  NavDestination(
    id: AppDestination.enrollments,
    path: '/enrollments',
    roles: _staffRoles,
    icon: Icons.assignment_outlined,
    labelKey: 'navEnrollments',
  ),
  NavDestination(
    id: AppDestination.attendance,
    path: '/attendance',
    roles: _allRoles,
    icon: Icons.fact_check_outlined,
    labelKey: 'navAttendance',
  ),
  NavDestination(
    id: AppDestination.achievements,
    path: '/achievements',
    roles: _allRoles,
    icon: Icons.emoji_events_outlined,
    labelKey: 'navAchievements',
  ),
  NavDestination(
    id: AppDestination.messages,
    path: '/messages',
    roles: _allRoles,
    icon: Icons.chat_bubble_outline,
    labelKey: 'navMessages',
  ),
  NavDestination(
    id: AppDestination.notifications,
    path: '/notifications',
    roles: _allRoles,
    icon: Icons.notifications_outlined,
    labelKey: 'navNotifications',
  ),
  NavDestination(
    id: AppDestination.payments,
    path: '/payments',
    roles: _adminRoles,
    icon: Icons.payments_outlined,
    labelKey: 'navPayments',
  ),
  NavDestination(
    id: AppDestination.reports,
    path: '/reports',
    roles: _adminRoles,
    icon: Icons.description_outlined,
    labelKey: 'navReports',
  ),
  NavDestination(
    id: AppDestination.progress,
    path: '/dashboard',
    // Students/parents view progress; staff need the list to reach create FAB.
    roles: {'STUDENT', 'PARENT', ..._staffRoles},
    icon: Icons.menu_book_outlined,
    labelKey: 'navProgress',
  ),
  NavDestination(
    id: AppDestination.profile,
    path: '/settings/profile',
    roles: _allRoles,
    icon: Icons.person_outline,
    labelKey: 'navProfile',
  ),
];

String normalizeRole(String role) =>
    role.toUpperCase().replaceAll('-', '_');

/// SUPER_ADMIN fleet lists must wait for a mosque before fetching.
/// SUPER_ADMIN fleet lists must be narrowed to the page mosque.
/// Other roles are already scoped by the API; a client mosque filter would
/// hide PARENT children in other mosques and TEACHER rows whose circles
/// are not in the teacher-only `/circles` list.
bool catalogUsesClientMosqueFilter(String? role) {
  if (role == null || role.isEmpty) return false;
  return normalizeRole(role) == 'SUPER_ADMIN';
}

bool destinationRequiresMosqueScope({
  required String? role,
  required AppDestination destination,
}) {
  if (role == null || role.isEmpty || normalizeRole(role) != 'SUPER_ADMIN') {
    return false;
  }
  return destination == AppDestination.payments ||
      destination == AppDestination.reports ||
      destination == AppDestination.achievements ||
      destination == AppDestination.students ||
      destination == AppDestination.teachers ||
      destination == AppDestination.enrollments ||
      destination == AppDestination.circles ||
      destination == AppDestination.attendance ||
      destination == AppDestination.progress ||
      destination == AppDestination.parentStudents ||
      destination == AppDestination.mosqueAdmins;
}

List<NavDestination> navForRole(String role) {
  final normalized = normalizeRole(role);
  return kNavDestinations
      .where((item) => item.roles.contains(normalized))
      .toList(growable: false);
}

bool roleCanAccess(String role, AppDestination destination) {
  if (destination == AppDestination.home) return true;
  final normalized = normalizeRole(role);
  return kNavDestinations.any(
    (item) => item.id == destination && item.roles.contains(normalized),
  );
}

bool roleCanMutateStaff(String role) =>
    kStaffMutateRoles.contains(normalizeRole(role));

bool roleCanMutateCircles(String role) =>
    kCircleMutateRoles.contains(normalizeRole(role));

/// API `/attendance/{id}/excuse` is STUDENT/PARENT only.
bool roleCanSubmitExcuse(String role) {
  final normalized = normalizeRole(role);
  return normalized == 'STUDENT' || normalized == 'PARENT';
}

/// Member invite-join roles (not mosque admins).
bool roleCanJoinViaInvite(String role) {
  final normalized = normalizeRole(role);
  return normalized == 'STUDENT' ||
      normalized == 'TEACHER' ||
      normalized == 'PARENT';
}

bool roleCanManagePeople(String role) =>
    kCircleMutateRoles.contains(normalizeRole(role));

bool roleCanAwardAchievements(String role) => roleCanMutateStaff(role);

bool roleNeedsOnboarding(String role) {
  final normalized = normalizeRole(role);
  return normalized != 'SUPER_ADMIN';
}

/// Create FAB / mutate entry for list destinations.
bool roleCanMutateDestination(String role, AppDestination destination) {
  final normalized = normalizeRole(role);
  return switch (destination) {
    AppDestination.progress || AppDestination.attendance =>
      roleCanMutateStaff(role),
    AppDestination.circles => roleCanMutateCircles(role),
    AppDestination.payments || AppDestination.reports =>
      kCircleMutateRoles.contains(normalized),
    AppDestination.achievements => roleCanAwardAchievements(role),
    AppDestination.enrollments => kCircleMutateRoles.contains(normalized),
    AppDestination.students ||
    AppDestination.teachers ||
    AppDestination.parentStudents =>
      roleCanManagePeople(role),
    AppDestination.mosqueAdmins || AppDestination.mosques =>
      normalized == 'SUPER_ADMIN',
    _ => false,
  };
}

String? createPathForDestination(AppDestination destination) {
  return switch (destination) {
    AppDestination.progress => '/progress/new',
    AppDestination.attendance => '/attendance/roster',
    AppDestination.circles => '/circles/new',
    AppDestination.payments => '/payments/new',
    AppDestination.achievements => '/achievements/new',
    AppDestination.reports => '/reports/new',
    AppDestination.enrollments => '/enrollments/new',
    AppDestination.students => '/students/new',
    AppDestination.teachers => '/teachers/new',
    AppDestination.parentStudents => '/parent-students/new',
    AppDestination.mosqueAdmins => '/mosque-admins/new',
    AppDestination.mosques => '/mosques/new',
    _ => null,
  };
}

NavDestination? destinationByPath(String path) {
  for (final item in kNavDestinations) {
    if (item.path == path) return item;
  }
  return null;
}

String defaultLandingPath(String role) {
  switch (normalizeRole(role)) {
    case 'STUDENT':
      return '/dashboard';
    default:
      // Staff start where the day's work is; parents at their children.
      return '/home';
  }
}

/// Bottom-bar primary tabs (Home + up to 3 role destinations + More).
List<NavDestination> primaryTabsForRole(String role) {
  final all = navForRole(role);
  // Students get their path and their recitations; the rest is under More.
  final preferredOrder = <AppDestination>[
    if (normalizeRole(role) == 'STUDENT') ...[
      AppDestination.journey,
      AppDestination.progress,
    ],
    // Parents reach each child from Home; the student list would repeat it.
    if (normalizeRole(role) == 'PARENT') ...[
      AppDestination.attendance,
      AppDestination.progress,
      AppDestination.messages,
    ],
    AppDestination.circles,
    AppDestination.attendance,
    AppDestination.students,
    AppDestination.progress,
    AppDestination.admin,
    AppDestination.mosques,
    AppDestination.messages,
  ];
  final picked = <NavDestination>[];
  for (final id in preferredOrder) {
    final match = all.where((d) => d.id == id);
    if (match.isEmpty) continue;
    picked.add(match.first);
    if (picked.length == 3) break;
  }
  return picked;
}
