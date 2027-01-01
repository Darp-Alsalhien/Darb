import 'dart:io';
import 'dart:ui' as ui;

import 'package:darb_mobile/app/app.dart';
import 'package:darb_mobile/app/di.dart';
import 'package:darb_mobile/core/network/api_client.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import 'fake_api.dart';

/// Pumps the real app (router, theme, l10n) against [FakeApi] on every route
/// and fails on any layout overflow or build error.
///
/// Env, all optional:
///   DARB_SHOTS=/abs/dir     also write PNGs there (uses the macOS system font)
///   DARB_ONLY=login,home    run only screens whose name contains one of these
///   DARB_LOCALES=en,ar,de   default: en,de,ar (PNG runs: one locale at a time)
///   DARB_SIZES=se,max       default: se,max   (se 320x568, pro 402x874, max 440x956,
///                           setall/protall: same widths, 1500 high, to see long pages)
///   DARB_THEMES=light,dark  default: light,dark
///   DARB_TEXT_SCALE=1.3     default: 1.0
///   DARB_FONTS=/abs/dir     body font stand-ins for PNG runs
typedef Screen = ({
  String name,
  String role,
  String path,
  bool empty,
  bool fail,
  FakeStudent student,
});

Screen _s(
  String name,
  String role,
  String path, {
  bool empty = false,
  bool fail = false,
  FakeStudent student = FakeStudent.active,
}) => (
  name: name,
  role: role,
  path: path,
  empty: empty,
  fail: fail,
  student: student,
);

final _screens = <Screen>[
  _s('login', '', '/login'),
  _s('register', '', '/register'),
  _s('onboarding_admin', 'NEW:MOSQUE_ADMIN', '/onboarding'),
  _s('onboarding_student', 'NEW:STUDENT', '/onboarding'),
  _s('join', 'NEW:STUDENT', '/join'),
  _s('password', 'TEACHER', '/settings/password'),
  _s('forbidden', 'STUDENT', '/forbidden'),
  _s('home_teacher', 'TEACHER', '/home'),
  _s('home_student', 'STUDENT', '/home'),
  _s('home_parent', 'PARENT', '/home'),
  _s('home_new', 'STUDENT', '/home', student: FakeStudent.fresh),
  _s('home_nocircle', 'STUDENT', '/home', student: FakeStudent.noCircle),
  _s('journey', 'STUDENT', '/journey'),
  _s('journey_new', 'STUDENT', '/journey', student: FakeStudent.fresh),
  _s('recitation_student', 'STUDENT', '/progress/new'),
  _s('home_admin', 'MOSQUE_ADMIN', '/home'),
  _s('home_super', 'SUPER_ADMIN', '/home'),
  _s('more_admin', 'MOSQUE_ADMIN', '/more'),
  _s('more_student', 'STUDENT', '/more'),
  _s('profile', 'TEACHER', '/settings/profile'),
  _s('language', 'TEACHER', '/settings/language'),
  _s('admin', 'MOSQUE_ADMIN', '/admin'),
  _s('admin_super', 'SUPER_ADMIN', '/admin'),
  _s('list_circles', 'TEACHER', '/circles'),
  _s('list_students', 'MOSQUE_ADMIN', '/students'),
  _s('list_attendance', 'TEACHER', '/attendance'),
  _s('list_progress_student', 'STUDENT', '/dashboard'),
  _s('list_progress_parent', 'PARENT', '/dashboard'),
  _s('list_payments', 'MOSQUE_ADMIN', '/payments'),
  _s('list_messages', 'STUDENT', '/messages'),
  _s('list_notifications', 'MOSQUE_ADMIN', '/notifications'),
  _s('list_achievements', 'STUDENT', '/achievements'),
  _s('detail_achievement', 'STUDENT', '/achievements/w1'),
  _s('list_mosques_super', 'SUPER_ADMIN', '/mosques'),
  _s('list_teachers_super', 'SUPER_ADMIN', '/teachers'),
  _s('list_empty', 'TEACHER', '/circles', empty: true),
  _s('list_error', 'TEACHER', '/circles', fail: true),
  _s('detail_circle', 'MOSQUE_ADMIN', '/circles/c1'),
  _s('detail_student', 'MOSQUE_ADMIN', '/students/s1'),
  _s('detail_attendance_parent', 'PARENT', '/attendance/a3'),
  _s('detail_progress', 'TEACHER', '/dashboard/h1'),
  _s('list_enrollments', 'MOSQUE_ADMIN', '/enrollments'),
  _s('detail_enrollment', 'MOSQUE_ADMIN', '/enrollments/e1'),
  _s('detail_payment', 'MOSQUE_ADMIN', '/payments/y3'),
  _s('detail_mosque', 'SUPER_ADMIN', '/mosques/m1'),
  _s('detail_error', 'TEACHER', '/circles/c1', fail: true),
  _s('chat', 'STUDENT', '/messages/circle/c1'),
  _s('chat_teacher', 'TEACHER', '/messages/circle/c1'),
  _s('chat_empty', 'TEACHER', '/messages/circle/c1', empty: true),
  _s('roster', 'TEACHER', '/attendance/roster?circleId=c1'),
  _s('roster_empty', 'TEACHER', '/attendance/roster', empty: true),
  _s('attendance_new', 'TEACHER', '/attendance/new'),
  _s('attendance_edit', 'TEACHER', '/attendance/a1/edit'),
  _s('attendance_excuse', 'PARENT', '/attendance/a3/excuse'),
  _s('memorization_new', 'TEACHER', '/progress/new'),
  _s('memorization_edit', 'TEACHER', '/dashboard/h1/edit'),
  _s('goals_teacher', 'TEACHER', '/goals/student/s1'),
  _s('goals_student', 'STUDENT', '/goals/student/s1'),
  _s('goals_empty', 'STUDENT', '/goals/student/s1', empty: true),
  _s('achievement_new', 'TEACHER', '/achievements/new'),
  _s('circle_new', 'MOSQUE_ADMIN', '/circles/new'),
  _s('circle_edit', 'MOSQUE_ADMIN', '/circles/c1/edit'),
  _s('student_new', 'MOSQUE_ADMIN', '/students/new'),
  _s('teacher_new', 'MOSQUE_ADMIN', '/teachers/new'),
  _s('parent_link_new', 'MOSQUE_ADMIN', '/parent-students/new'),
  _s('mosque_admin_new', 'SUPER_ADMIN', '/mosque-admins/new'),
  _s('student_edit', 'MOSQUE_ADMIN', '/students/s1/edit'),
  _s('teacher_edit', 'MOSQUE_ADMIN', '/teachers/t1/edit'),
  _s('payment_new', 'MOSQUE_ADMIN', '/payments/new'),
  _s('payment_edit', 'MOSQUE_ADMIN', '/payments/y3/edit'),
  _s('enrollment_new', 'MOSQUE_ADMIN', '/enrollments/new'),
  _s('mosque_new', 'SUPER_ADMIN', '/mosques/new'),
  _s('report_new', 'MOSQUE_ADMIN', '/reports/new'),
  _s('notification_new', 'MOSQUE_ADMIN', '/notifications/new'),
];

const _sizes = {
  'se': Size(320, 568),
  'pro': Size(402, 874),
  'max': Size(440, 956),
  'setall': Size(320, 1500),
  'protall': Size(402, 1500),
  'phone': Size(390, 844),
  'phonelong': Size(390, 2900),
  'phonetall': Size(390, 6200),
  'narrow': Size(320, 844),
};

List<String> _env(String key, String fallback) =>
    (Platform.environment[key] ?? fallback)
        .split(',')
        .map((s) => s.trim())
        .where((s) => s.isNotEmpty)
        .toList();

final _shots = Platform.environment['DARB_SHOTS'];

void main() {
  final only = _env('DARB_ONLY', '');
  final locales = _env('DARB_LOCALES', _shots == null ? 'en,de,ar' : 'en');
  final sizes = _env('DARB_SIZES', 'se,max');
  final themes = _env('DARB_THEMES', 'light,dark');
  final scale = double.parse(_env('DARB_TEXT_SCALE', '1.0').first);

  setUpAll(() async {
    await _loadFonts(locales.first);
  });

  for (final screen in _screens) {
    if (only.isNotEmpty && !only.any(screen.name.contains)) continue;
    testWidgets('screen ${screen.name}', (tester) async {
      debugDefaultTargetPlatformOverride = TargetPlatform.iOS;
      debugDisableShadows = false;
      WidgetsApp.debugAllowBannerOverride = false;
      final problems = <String>[];
      final record = FlutterError.onError;
      // DARB_VERBOSE=1 prints which widget failed and where it is.
      if (Platform.environment['DARB_VERBOSE'] != null) {
        FlutterError.onError = (details) {
          stdout.writeln(details.toString());
          record?.call(details);
        };
      }
      for (final locale in locales) {
        for (final size in sizes) {
          for (final theme in themes) {
            final id = '${screen.name}-$locale-$size-$theme';
            await _render(tester, screen, locale, _sizes[size]!, theme, scale, id);
            Object? error;
            while ((error = tester.takeException()) != null) {
              problems.add('$id: ${'$error'.split('\n').first}');
            }
            await tester.pumpWidget(const SizedBox());
            await tester.pump(const Duration(seconds: 1));
            await getIt.reset(dispose: false);
          }
        }
      }
      debugDefaultTargetPlatformOverride = null;
      debugDisableShadows = true;
      WidgetsApp.debugAllowBannerOverride = true;
      FlutterError.onError = record;
      expect(problems, isEmpty, reason: problems.join('\n'));
    });
  }
}

Future<void> _render(
  WidgetTester tester,
  Screen screen,
  String locale,
  Size size,
  String theme,
  double scale,
  String id,
) async {
  final isNew = screen.role.startsWith('NEW:');
  final role = isNew ? screen.role.substring(4) : screen.role;
  tester.view
    ..devicePixelRatio = 2
    ..physicalSize = size * 2
    ..padding = FakeViewPadding(
      top: size.height > 600 ? 118 : 40,
      bottom: size.height > 600 ? 68 : 0,
    )
    ..viewPadding = FakeViewPadding(
      top: size.height > 600 ? 118 : 40,
      bottom: size.height > 600 ? 68 : 0,
    );
  tester.platformDispatcher
    ..platformBrightnessTestValue =
        theme == 'dark' ? Brightness.dark : Brightness.light
    ..textScaleFactorTestValue = scale
    ..localesTestValue = [Locale(locale)];
  addTearDown(() {
    tester.view.reset();
    tester.platformDispatcher.clearAllTestValues();
  });

  FlutterSecureStorage.setMockInitialValues({
    'darb.locale': locale,
    if (role.isNotEmpty) ...{
      'darb.access_token': 'a',
      'darb.refresh_token': 'r',
      'darb.auth_session':
          '{"accessToken":"a","refreshToken":"r","tokenType":"Bearer",'
              '"expiresIn":3600,"userId":"${role == 'TEACHER' ? 'ut1' : 'us1'}",'
              '"fullName":"${locale == 'ar' ? 'مريم الخطيب' : 'Maryam Al-Khatib'}",'
              '"role":"$role","email":"maryam@example.org"}',
    },
  });
  await configureDependencies();
  getIt<ApiClient>().dio.httpClientAdapter = FakeApi(
    role: isNew ? 'NEW' : role,
    empty: screen.empty,
    fail: screen.fail,
    student: screen.student,
  );

  final boundary = GlobalKey();
  await tester.pumpWidget(
    RepaintBoundary(key: boundary, child: const DarbApp()),
  );
  await _settle(tester);
  final context = tester.element(find.byType(Navigator).last);
  GoRouter.of(context).go(screen.path);
  await _settle(tester);

  final dir = _shots;
  if (dir != null) {
    await tester.runAsync(() async {
      final render =
          boundary.currentContext!.findRenderObject()! as RenderRepaintBoundary;
      final image = await render.toImage(pixelRatio: 2);
      final data = await image.toByteData(format: ui.ImageByteFormat.png);
      File('$dir/$id.png')
        ..createSync(recursive: true)
        ..writeAsBytesSync(data!.buffer.asUint8List());
      image.dispose();
    });
  }
}

/// Screens have endless ambient motion, so pumpAndSettle would never return.
Future<void> _settle(WidgetTester tester) async {
  for (var i = 0; i < 24; i++) {
    await tester.pump(const Duration(milliseconds: 100));
  }
}

const _arabicFont = '/usr/share/fonts/truetype/dejavu/DejaVuSans.ttf';

Future<void> _loadFonts(String locale) async {
  Future<void> load(String family, List<String> paths) async {
    final files = paths.map(File.new).where((f) => f.existsSync()).toList();
    if (files.isEmpty) return;
    final loader = FontLoader(family);
    for (final file in files) {
      loader.addFont(
        Future.value(ByteData.sublistView(file.readAsBytesSync())),
      );
    }
    await loader.load();
  }

  final flutterRoot = Platform.environment['FLUTTER_ROOT'] ??
      File(Platform.resolvedExecutable).parent.parent.parent.parent.parent.path;
  await load('MaterialIcons', [
    '$flutterRoot/bin/cache/artifacts/material_fonts/MaterialIcons-Regular.otf',
  ]);
  await load('Cormorant', ['assets/fonts/Cormorant-wght.ttf']);
  await load('NotoNaskhArabic', ['assets/fonts/NotoNaskhArabic-wght.ttf']);
  // There is no iOS text stack in tests: stand in for the system font. Roboto
  // ships with the SDK, so layout checks see real widths on any host.
  final roboto = [
    for (final w in ['Regular', 'Medium', 'Bold'])
      '$flutterRoot/bin/cache/artifacts/material_fonts/Roboto-$w.ttf',
  ];
  final fonts = Platform.environment['DARB_FONTS'] ?? '';
  final body = _shots == null
      ? roboto
      : locale == 'ar' && fonts.isNotEmpty
          ? [
              for (final w in ['Regular', 'SemiBold', 'Bold'])
                '$fonts/PlexAr-$w.ttf',
            ]
          : locale == 'ar' && File(_arabicFont).existsSync()
      // Linux has no system Arabic face in tests; this one has Latin too.
      ? [_arabicFont]
      : File('/System/Library/Fonts/SFNS.ttf').existsSync()
          ? ['/System/Library/Fonts/SFNS.ttf']
          : roboto;
  for (final family in const [
    'CupertinoSystemText',
    'CupertinoSystemDisplay',
    '.AppleSystemUIFont',
    '.SF UI Text',
    '.SF UI Display',
    'Roboto',
  ]) {
    await load(family, body);
  }
}
