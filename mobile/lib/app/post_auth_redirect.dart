/// Logged-out redirect, keeping invite query on join and onboarding.
String? unauthenticatedRedirect({
  required String location,
  required Uri uri,
}) {
  if (location == '/login' || location == '/register') return null;
  if (location == '/join' || location == '/onboarding') {
    final next = uri.hasQuery ? '${uri.path}?${uri.query}' : uri.path;
    return '/login?next=${Uri.encodeComponent(next)}';
  }
  return '/login';
}

/// Post-login destination, matching web invite restore behavior.
String resolvePostAuthPath({
  required bool needsOnboarding,
  required String landingPath,
  String? next,
}) {
  final safeNext = (next != null && next.startsWith('/')) ? next : null;
  if (!needsOnboarding) {
    return safeNext ?? landingPath;
  }
  final invite = inviteQueryFromNext(safeNext);
  if (invite != null) {
    return '/onboarding?$invite';
  }
  return '/onboarding';
}

/// Keep invite `next` on login/register routes.
String authRouteWithNext(String path, String? next) {
  if (next == null || next.isEmpty || !next.startsWith('/')) return path;
  return '$path?next=${Uri.encodeComponent(next)}';
}

String? inviteQueryFromNext(String? next) {
  if (next == null || !next.startsWith('/')) return null;
  final uri = Uri.parse(next);
  if (uri.path != '/join' && uri.path != '/onboarding') return null;
  final code = uri.queryParameters['code'];
  if (code == null || code.isEmpty) return null;
  final params = <String, String>{'code': code};
  final role = uri.queryParameters['role'];
  if (role != null && role.isNotEmpty) {
    params['role'] = role;
  }
  return Uri(queryParameters: params).query;
}

String onboardingJoinPath({String? code, String? role}) {
  final params = <String, String>{};
  if (code != null && code.trim().isNotEmpty) {
    params['code'] = code.trim();
  }
  if (role != null && role.trim().isNotEmpty) {
    params['role'] = role.trim();
  }
  if (params.isEmpty) return '/join';
  return Uri(path: '/join', queryParameters: params).toString();
}
