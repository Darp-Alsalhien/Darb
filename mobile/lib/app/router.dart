import 'dart:async';

import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../features/achievements/presentation/award_achievement_page.dart';
import '../features/admin/presentation/admin_dashboard_page.dart';
import '../features/attendance/presentation/create/create_attendance_cubit.dart';
import '../features/attendance/presentation/create/create_attendance_page.dart';
import '../features/attendance/presentation/edit/edit_attendance_cubit.dart';
import '../features/attendance/presentation/edit/edit_attendance_page.dart';
import '../features/attendance/presentation/excuse/submit_excuse_cubit.dart';
import '../features/attendance/presentation/excuse/submit_excuse_page.dart';
import '../features/attendance/presentation/roster/circle_roster_page.dart';
import '../features/auth/presentation/login/login_page.dart';
import '../features/auth/presentation/password/change_password_page.dart';
import '../features/auth/presentation/register/register_page.dart';
import '../features/auth/presentation/session/auth_session_cubit.dart';
import '../features/auth/presentation/session/auth_session_state.dart';
import '../features/circles/presentation/create/create_circle_cubit.dart';
import '../features/circles/presentation/create/create_circle_page.dart';
import '../features/circles/presentation/edit/edit_circle_page.dart';
import '../features/enrollments/presentation/enrollment_form_page.dart';
import '../features/family/presentation/child_page.dart';
import '../features/goals/presentation/student_goals_page.dart';
import '../features/home/presentation/home_page.dart';
import '../features/join/presentation/join_page.dart';
import '../features/journey/presentation/my_path_page.dart';
import '../features/memorization/presentation/create/create_memorization_cubit.dart';
import '../features/memorization/presentation/create/create_memorization_page.dart';
import '../features/memorization/presentation/edit/edit_memorization_cubit.dart';
import '../features/memorization/presentation/edit/edit_memorization_page.dart';
import '../features/memorization/presentation/student/student_recitation_page.dart';
import '../features/messages/presentation/circle_thread_page.dart';
import '../features/notifications/presentation/send_notification_page.dart';
import '../features/mosques/presentation/create_mosque_page.dart';
import '../features/onboarding/presentation/onboarding_page.dart';
import '../features/payments/presentation/payment_form_page.dart';
import '../features/people/presentation/person_edit_page.dart';
import '../features/people/presentation/person_form_page.dart';
import '../features/reports/presentation/generate_report_page.dart';
import '../features/resources/presentation/resource_detail_page.dart';
import '../features/resources/presentation/resource_list_page.dart';
import '../features/settings/presentation/profile_page.dart';
import '../features/shell/presentation/app_shell.dart';
import '../features/shell/presentation/forbidden_page.dart';
import '../features/shell/presentation/more_page.dart';
import '../features/workspace/domain/entities/workspace_profile.dart';
import '../features/workspace/presentation/workspace_cubit.dart';
import '../features/workspace/presentation/workspace_state.dart';
import 'di.dart';
import 'nav/role_nav.dart';
import 'post_auth_redirect.dart';

GoRouter createRouter(
  AuthSessionCubit sessionCubit,
  WorkspaceCubit workspaceCubit,
) {
  return GoRouter(
    initialLocation: '/login',
    refreshListenable: Listenable.merge([
      GoRouterRefreshStream(sessionCubit.stream),
      GoRouterRefreshStream(workspaceCubit.stream),
    ]),
    redirect: (context, state) {
      final authState = sessionCubit.state;
      final location = state.matchedLocation;
      final loggingIn = location == '/login';
      final registering = location == '/register';

      if (authState is AuthSessionUnknown) {
        return null;
      }
      if (authState is AuthSessionUnauthenticated) {
        return unauthenticatedRedirect(
          location: location,
          uri: state.uri,
        );
      }
      if (authState is AuthSessionAuthenticated) {
        final role = authState.session.role;
        final workspaceState = workspaceCubit.state;
        final profile = workspaceState.mapOrNull(ready: (s) => s.profile);
        final workspaceLoading = workspaceState is WorkspaceLoading;
        final workspaceError = workspaceState is WorkspaceError;
        final workspaceReady = workspaceState is WorkspaceReady;

        if (loggingIn || registering) {
          if (workspaceLoading || workspaceError) return null;
          return resolvePostAuthPath(
            needsOnboarding: _needsOnboarding(role, profile),
            next: state.uri.queryParameters['next'],
            landingPath: defaultLandingPath(role),
          );
        }

        if (workspaceReady && _needsOnboarding(role, profile)) {
          if (location == '/onboarding' || location == '/join') return null;
          final invite = inviteQueryFromNext(
            state.uri.hasQuery
                ? '${state.uri.path}?${state.uri.query}'
                : state.uri.path,
          );
          if (invite != null) return '/onboarding?$invite';
          return '/onboarding';
        }
        if (location == '/onboarding' &&
            workspaceReady &&
            !_needsOnboarding(role, profile)) {
          return defaultLandingPath(role);
        }

        final mutationGate = _mutationRedirect(location, role);
        if (mutationGate != null) return mutationGate;
        if (_isKnownMutationPath(location)) return null;

        final dest = destinationByPath(location) ??
            destinationByPath(_parentPath(location));
        if (dest != null &&
            !roleCanAccess(authState.session.role, dest.id)) {
          return '/forbidden';
        }
        return null;
      }
      return null;
    },
    routes: [
      GoRoute(
        path: '/login',
        builder: (context, state) => const LoginPage(),
      ),
      GoRoute(
        path: '/register',
        builder: (context, state) => const RegisterPage(),
      ),
      GoRoute(
        path: '/onboarding',
        builder: (context, state) => OnboardingPage(
          initialCode: state.uri.queryParameters['code'],
          initialRole: state.uri.queryParameters['role'],
        ),
      ),
      ShellRoute(
        builder: (context, state, child) => AppShell(child: child),
        routes: [
          GoRoute(
            path: '/home',
            builder: (context, state) => const HomePage(),
          ),
          GoRoute(
            path: '/more',
            builder: (context, state) => const MorePage(),
          ),
          GoRoute(
            path: '/forbidden',
            builder: (context, state) => const ForbiddenPage(),
          ),
          GoRoute(
            path: '/family/:childId',
            builder: (context, state) {
              final id = state.pathParameters['childId']!;
              return ChildPage(key: ValueKey(id), childId: id);
            },
          ),
          GoRoute(
            path: '/join',
            builder: (context, state) => JoinPage(
              initialCode: state.uri.queryParameters['code'],
              initialRole: state.uri.queryParameters['role'],
            ),
          ),
          GoRoute(
            path: '/progress/new',
            builder: (context, state) {
              final role = sessionCubit.state.mapOrNull(
                authenticated: (s) => s.session.role,
              );
              if (normalizeRole(role ?? '') == 'STUDENT') {
                return StudentRecitationPage(
                  cubit: getIt<CreateMemorizationCubit>(),
                );
              }
              return CreateMemorizationPage(
                cubit: getIt<CreateMemorizationCubit>(),
              );
            },
          ),
          GoRoute(
            path: '/messages/circle/:circleId',
            builder: (context, state) => CircleThreadPage(
              circleId: state.pathParameters['circleId']!,
            ),
          ),
          GoRoute(
            path: '/payments/new',
            builder: (context, state) => const PaymentFormPage(),
          ),
          GoRoute(
            path: '/payments/:id/edit',
            builder: (context, state) => PaymentFormPage(
              paymentId: state.pathParameters['id'],
            ),
          ),
          GoRoute(
            path: '/achievements/new',
            builder: (context, state) => AwardAchievementPage(
              initialStudentId: state.uri.queryParameters['studentId'],
              initialMosqueId: state.uri.queryParameters['mosqueId'],
            ),
          ),
          GoRoute(
            path: '/reports/new',
            builder: (context, state) => const GenerateReportPage(),
          ),
          GoRoute(
            path: '/enrollments/new',
            builder: (context, state) => const EnrollmentFormPage(),
          ),
          GoRoute(
            path: '/attendance/roster',
            onExit: (context, state) => CircleRosterPage.confirmLeave(),
            builder: (context, state) => CircleRosterPage(
              initialCircleId: state.uri.queryParameters['circleId'],
            ),
          ),
          GoRoute(
            path: '/progress/student/:studentId',
            builder: (context, state) => ResourceListPage(
              destination: AppDestination.progress,
              filterStudentId: state.pathParameters['studentId'],
            ),
          ),
          GoRoute(
            path: '/attendance/student/:studentId',
            builder: (context, state) => ResourceListPage(
              destination: AppDestination.attendance,
              filterStudentId: state.pathParameters['studentId'],
            ),
          ),
          GoRoute(
            path: '/attendance/circle/:circleId',
            builder: (context, state) => ResourceListPage(
              destination: AppDestination.attendance,
              filterCircleId: state.pathParameters['circleId'],
            ),
          ),
          GoRoute(
            path: '/achievements/student/:studentId',
            builder: (context, state) => ResourceListPage(
              destination: AppDestination.achievements,
              filterStudentId: state.pathParameters['studentId'],
            ),
          ),
          GoRoute(
            path: '/circles/:id/edit',
            builder: (context, state) => EditCirclePage(
              circleId: state.pathParameters['id']!,
            ),
          ),
          GoRoute(
            path: '/students/new',
            builder: (context, state) =>
                const PersonFormPage(kind: PersonFormKind.student),
          ),
          GoRoute(
            path: '/teachers/new',
            builder: (context, state) =>
                const PersonFormPage(kind: PersonFormKind.teacher),
          ),
          GoRoute(
            path: '/parent-students/new',
            builder: (context, state) =>
                const PersonFormPage(kind: PersonFormKind.parentStudent),
          ),
          GoRoute(
            path: '/mosque-admins/new',
            builder: (context, state) =>
                const PersonFormPage(kind: PersonFormKind.mosqueAdmin),
          ),
          GoRoute(
            path: '/mosques/new',
            builder: (context, state) => const CreateMosquePage(),
          ),
          GoRoute(
            path: '/students/:id/edit',
            builder: (context, state) => PersonEditPage(
              kind: PersonFormKind.student,
              id: state.pathParameters['id']!,
            ),
          ),
          GoRoute(
            path: '/teachers/:id/edit',
            builder: (context, state) => PersonEditPage(
              kind: PersonFormKind.teacher,
              id: state.pathParameters['id']!,
            ),
          ),
          GoRoute(
            path: '/parent-students/:id/edit',
            builder: (context, state) => PersonEditPage(
              kind: PersonFormKind.parentStudent,
              id: state.pathParameters['id']!,
            ),
          ),
          GoRoute(
            path: '/mosque-admins/:id/edit',
            builder: (context, state) => PersonEditPage(
              kind: PersonFormKind.mosqueAdmin,
              id: state.pathParameters['id']!,
            ),
          ),
          GoRoute(
            path: '/goals/student/:id',
            builder: (context, state) => StudentGoalsPage(
              studentId: state.pathParameters['id']!,
            ),
          ),
          GoRoute(
            path: '/settings/password',
            builder: (context, state) => const ChangePasswordPage(),
          ),
          GoRoute(
            path: '/settings/language',
            builder: (context, state) => const LanguagePage(),
          ),
          GoRoute(
            path: '/notifications/new',
            builder: (context, state) => const SendNotificationPage(),
          ),
          for (final dest in kNavDestinations) ...[
            GoRoute(
              path: dest.path,
              builder: (context, state) {
                if (dest.id == AppDestination.profile) {
                  return const ProfilePage();
                }
                if (dest.id == AppDestination.admin) {
                  return const AdminDashboardPage();
                }
                if (dest.id == AppDestination.journey) {
                  return const MyPathPage();
                }
                return ResourceListPage(destination: dest.id);
              },
              routes: [
                if (dest.id == AppDestination.attendance) ...[
                  GoRoute(
                    path: 'new',
                    builder: (context, state) => CreateAttendancePage(
                      cubit: getIt<CreateAttendanceCubit>(),
                    ),
                  ),
                  GoRoute(
                    path: ':id',
                    builder: (context, state) => ResourceDetailPage(
                      destination: dest.id,
                      id: state.pathParameters['id']!,
                    ),
                    routes: [
                      GoRoute(
                        path: 'edit',
                        builder: (context, state) {
                          final id = state.pathParameters['id']!;
                          return EditAttendancePage(
                            cubit: getIt<EditAttendanceCubit>(param1: id),
                          );
                        },
                      ),
                      GoRoute(
                        path: 'excuse',
                        builder: (context, state) {
                          final id = state.pathParameters['id']!;
                          return SubmitExcusePage(
                            cubit: getIt<SubmitExcuseCubit>(param1: id),
                          );
                        },
                      ),
                    ],
                  ),
                ] else if (dest.id == AppDestination.circles) ...[
                  GoRoute(
                    path: 'new',
                    builder: (context, state) => CreateCirclePage(
                      cubit: getIt<CreateCircleCubit>(),
                    ),
                  ),
                  GoRoute(
                    path: ':id',
                    builder: (context, state) => ResourceDetailPage(
                      destination: dest.id,
                      id: state.pathParameters['id']!,
                    ),
                  ),
                ] else if (dest.id == AppDestination.progress)
                  GoRoute(
                    path: ':id',
                    builder: (context, state) => ResourceDetailPage(
                      destination: dest.id,
                      id: state.pathParameters['id']!,
                    ),
                    routes: [
                      GoRoute(
                        path: 'edit',
                        builder: (context, state) {
                          final id = state.pathParameters['id']!;
                          return EditMemorizationPage(
                            cubit: getIt<EditMemorizationCubit>(param1: id),
                          );
                        },
                      ),
                    ],
                  )
                else if (dest.id != AppDestination.profile &&
                    dest.id != AppDestination.admin &&
                    dest.id != AppDestination.journey)
                  GoRoute(
                    path: ':id',
                    builder: (context, state) => ResourceDetailPage(
                      destination: dest.id,
                      id: state.pathParameters['id']!,
                    ),
                  ),
              ],
            ),
          ],
        ],
      ),
    ],
  );
}

bool _needsOnboarding(String role, WorkspaceProfile? profile) {
  if (!roleNeedsOnboarding(role)) return false;
  if (profile == null) return true;
  final mosqueId = profile.mosqueId;
  if (mosqueId == null || mosqueId.isEmpty) return true;
  final status = profile.membershipStatus?.toUpperCase();
  return status == 'PENDING' || status == 'NONE';
}

/// Returns `/forbidden` when the role cannot use a mutation route; `null` if
/// allowed or the path is not a mutation route.
String? _mutationRedirect(String location, String role) {
  if (location == '/join') {
    return roleCanJoinViaInvite(role) ? null : '/forbidden';
  }
  if (location == '/onboarding') {
    return roleNeedsOnboarding(role) ? null : '/forbidden';
  }
  if (location.startsWith('/family/')) {
    return normalizeRole(role) == 'PARENT' ? null : '/forbidden';
  }
  if (location == '/progress/new') {
    // Staff record for a student; a student logs their own recitation.
    return roleCanMutateStaff(role) || normalizeRole(role) == 'STUDENT'
        ? null
        : '/forbidden';
  }
  if (location == '/attendance/new' || location == '/attendance/roster') {
    return roleCanMutateStaff(role) ? null : '/forbidden';
  }
  if (location == '/circles/new' || _isCircleEditPath(location)) {
    return roleCanMutateCircles(role) ? null : '/forbidden';
  }
  if (location == '/payments/new' ||
      location.startsWith('/payments/') && location.endsWith('/edit') ||
      location == '/reports/new' ||
      location == '/enrollments/new' ||
      location == '/notifications/new') {
    return kCircleMutateRoles.contains(normalizeRole(role))
        ? null
        : '/forbidden';
  }
  if (location == '/achievements/new') {
    return roleCanAwardAchievements(role) ? null : '/forbidden';
  }
  if (location == '/students/new' ||
      location == '/teachers/new' ||
      location == '/parent-students/new') {
    return roleCanManagePeople(role) ? null : '/forbidden';
  }
  if (location == '/mosque-admins/new' ||
      location.startsWith('/mosque-admins/') && location.endsWith('/edit') ||
      location == '/mosques/new') {
    return normalizeRole(role) == 'SUPER_ADMIN' ? null : '/forbidden';
  }
  if (location.startsWith('/students/') && location.endsWith('/edit') ||
      location.startsWith('/teachers/') && location.endsWith('/edit') ||
      location.startsWith('/parent-students/') && location.endsWith('/edit')) {
    return roleCanManagePeople(role) ? null : '/forbidden';
  }
  if (location.startsWith('/goals/student/')) {
    return roleCanAccess(role, AppDestination.students) ||
            roleCanAccess(role, AppDestination.progress)
        ? null
        : '/forbidden';
  }
  if (location.startsWith('/progress/student/')) {
    return roleCanAccess(role, AppDestination.progress) ? null : '/forbidden';
  }
  if (location.startsWith('/attendance/student/')) {
    return roleCanAccess(role, AppDestination.attendance) ? null : '/forbidden';
  }
  if (location.startsWith('/attendance/circle/')) {
    return roleCanMutateStaff(role) ? null : '/forbidden';
  }
  if (location.startsWith('/achievements/student/')) {
    return roleCanAccess(role, AppDestination.achievements)
        ? null
        : '/forbidden';
  }
  if (_isAttendanceExcusePath(location)) {
    return roleCanSubmitExcuse(role) ? null : '/forbidden';
  }
  if (_isAttendanceEditPath(location) || _isProgressEditPath(location)) {
    return roleCanMutateStaff(role) ? null : '/forbidden';
  }
  return null;
}

bool _isKnownMutationPath(String location) {
  const exact = {
    '/join',
    '/onboarding',
    '/progress/new',
    '/attendance/new',
    '/attendance/roster',
    '/circles/new',
    '/payments/new',
    '/achievements/new',
    '/reports/new',
    '/enrollments/new',
    '/students/new',
    '/teachers/new',
    '/parent-students/new',
    '/mosque-admins/new',
    '/mosques/new',
    '/settings/password',
    '/settings/language',
    '/notifications/new',
  };
  if (exact.contains(location)) return true;
  if (location.startsWith('/messages/circle/')) return true;
  if (location.startsWith('/goals/student/')) return true;
  if (location.startsWith('/progress/student/')) return true;
  if (location.startsWith('/attendance/student/')) return true;
  if (location.startsWith('/attendance/circle/')) return true;
  if (location.startsWith('/achievements/student/')) return true;
  if (location.startsWith('/payments/') && location.endsWith('/edit')) {
    return true;
  }
  if ((location.startsWith('/students/') ||
          location.startsWith('/teachers/') ||
          location.startsWith('/parent-students/') ||
          location.startsWith('/mosque-admins/')) &&
      location.endsWith('/edit')) {
    return true;
  }
  if (_isCircleEditPath(location)) return true;
  return _isAttendanceExcusePath(location) ||
      _isAttendanceEditPath(location) ||
      _isProgressEditPath(location);
}

bool _isAttendanceExcusePath(String location) {
  final parts = location.split('/').where((p) => p.isNotEmpty).toList();
  return parts.length == 3 &&
      parts[0] == 'attendance' &&
      parts[2] == 'excuse';
}

bool _isAttendanceEditPath(String location) {
  final parts = location.split('/').where((p) => p.isNotEmpty).toList();
  return parts.length == 3 &&
      parts[0] == 'attendance' &&
      parts[2] == 'edit';
}

bool _isProgressEditPath(String location) {
  final parts = location.split('/').where((p) => p.isNotEmpty).toList();
  return parts.length == 3 &&
      parts[0] == 'dashboard' &&
      parts[2] == 'edit';
}

bool _isCircleEditPath(String location) {
  final parts = location.split('/').where((p) => p.isNotEmpty).toList();
  return parts.length == 3 && parts[0] == 'circles' && parts[2] == 'edit';
}

String _parentPath(String location) {
  final parts = location.split('/').where((p) => p.isNotEmpty).toList();
  if (parts.length < 2) return location;
  return '/${parts.sublist(0, parts.length - 1).join('/')}';
}

/// Adapts a [Stream] into a [Listenable] for go_router refresh.
final class GoRouterRefreshStream extends ChangeNotifier {
  GoRouterRefreshStream(Stream<dynamic> stream) {
    _subscription = stream.listen((_) => notifyListeners());
  }

  late final StreamSubscription<dynamic> _subscription;

  @override
  void dispose() {
    unawaited(_subscription.cancel());
    super.dispose();
  }
}
