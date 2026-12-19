import 'package:darb_mobile/app/post_auth_redirect.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('unassigned invite login restores join through onboarding query', () {
    expect(
      resolvePostAuthPath(
        needsOnboarding: true,
        next: '/join?code=ABC123&role=STUDENT',
        landingPath: '/dashboard',
      ),
      '/onboarding?code=ABC123&role=STUDENT',
    );
  });

  test('assigned invite login restores join with query', () {
    expect(
      resolvePostAuthPath(
        needsOnboarding: false,
        next: '/join?code=ABC123&role=STUDENT',
        landingPath: '/dashboard',
      ),
      '/join?code=ABC123&role=STUDENT',
    );
  });

  test('register and login keep next query on auth routes', () {
    expect(
      authRouteWithNext('/register', '/join?code=ABC123&role=STUDENT'),
      '/register?next=${Uri.encodeComponent('/join?code=ABC123&role=STUDENT')}',
    );
    expect(
      authRouteWithNext('/login', '/join?code=ABC123&role=STUDENT'),
      '/login?next=${Uri.encodeComponent('/join?code=ABC123&role=STUDENT')}',
    );
  });

  test('unassigned users without invite still land on onboarding', () {
    expect(
      resolvePostAuthPath(
        needsOnboarding: true,
        next: null,
        landingPath: '/dashboard',
      ),
      '/onboarding',
    );
  });
}
