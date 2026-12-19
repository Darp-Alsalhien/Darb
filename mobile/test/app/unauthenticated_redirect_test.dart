import 'package:darb_mobile/app/post_auth_redirect.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('logged-out join deep link keeps invite next', () {
    expect(
      unauthenticatedRedirect(
        location: '/join',
        uri: Uri.parse('/join?code=ABC123&role=STUDENT'),
      ),
      '/login?next=${Uri.encodeComponent('/join?code=ABC123&role=STUDENT')}',
    );
  });

  test('logged-out onboarding invite keeps invite next', () {
    expect(
      unauthenticatedRedirect(
        location: '/onboarding',
        uri: Uri.parse('/onboarding?code=ABC123&role=STUDENT'),
      ),
      '/login?next=${Uri.encodeComponent('/onboarding?code=ABC123&role=STUDENT')}',
    );
  });

  test('logged-out protected routes go to login', () {
    expect(
      unauthenticatedRedirect(
        location: '/home',
        uri: Uri.parse('/home'),
      ),
      '/login',
    );
  });

  test('login and register stay put while logged out', () {
    expect(
      unauthenticatedRedirect(location: '/login', uri: Uri.parse('/login')),
      isNull,
    );
    expect(
      unauthenticatedRedirect(
        location: '/register',
        uri: Uri.parse('/register'),
      ),
      isNull,
    );
  });
}
