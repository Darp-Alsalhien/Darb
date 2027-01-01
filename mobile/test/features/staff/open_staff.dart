import 'package:darb_mobile/app/app.dart';
import 'package:darb_mobile/app/di.dart';
import 'package:darb_mobile/core/network/api_client.dart';
import 'package:darb_mobile/features/staff/presentation/staff_widgets.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../family/open_family.dart';
import 'fake_staff.dart';

export '../family/open_family.dart' show loadFonts, save, settle, shotsDir;

/// The real app, signed in with [api]'s role.
Future<FakeStaff> openStaff(
  WidgetTester tester,
  FakeStaff api, {
  String? path,
  String locale = 'en',
  Size size = const Size(390, 6000),
  double textScale = 1,
  bool dark = false,
}) async {
  staffClock = () => DateTime(2026, 12, 31, 12);
  tester.view
    ..devicePixelRatio = 1
    ..physicalSize = size;
  tester.platformDispatcher
    ..localesTestValue = [Locale(locale)]
    ..textScaleFactorTestValue = textScale
    ..platformBrightnessTestValue = dark ? Brightness.dark : Brightness.light;
  addTearDown(() {
    staffClock = DateTime.now;
    tester.view.reset();
    tester.platformDispatcher.clearAllTestValues();
  });
  FlutterSecureStorage.setMockInitialValues({
    'darb.locale': locale,
    'darb.access_token': 'a',
    'darb.refresh_token': 'r',
    'darb.auth_session':
        '{"accessToken":"a","refreshToken":"r","tokenType":"Bearer",'
        '"expiresIn":3600,"userId":"u9",'
        '"fullName":"${locale == 'ar' ? 'مريم الخطيب' : 'Maryam Al-Khatib'}",'
        '"role":"${api.role}","email":"maryam@example.org"}',
  });
  await getIt.reset(dispose: false);
  await configureDependencies();
  getIt<ApiClient>().dio.httpClientAdapter = api;
  await tester.pumpWidget(
    RepaintBoundary(key: boundary, child: const DarbApp()),
  );
  await settle(tester);
  if (path != null) await goTo(tester, path);
  return api;
}

Future<void> goTo(WidgetTester tester, String path) async {
  GoRouter.of(tester.element(find.byType(Navigator).last)).go(path);
  await settle(tester);
}

Future<void> tapAndSettle(WidgetTester tester, Finder finder) async {
  await tester.ensureVisible(finder);
  await tester.pump();
  await tester.tap(finder);
  await settle(tester);
}
