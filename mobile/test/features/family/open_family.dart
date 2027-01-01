import 'dart:io';
import 'dart:ui' as ui;

import 'package:darb_mobile/app/app.dart';
import 'package:darb_mobile/app/di.dart';
import 'package:darb_mobile/core/network/api_client.dart';
import 'package:darb_mobile/features/family/presentation/family_cubit.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import 'fake_family.dart';

final boundary = GlobalKey();

/// The real app as a signed-in parent.
Future<FakeFamily> openFamily(
  WidgetTester tester,
  String path, {
  FakeFamily? api,
  String locale = 'en',
  Size size = const Size(390, 6000),
  double textScale = 1,
  bool dark = false,
}) async {
  familyClock = () => DateTime(2026, 12, 31, 12);
  tester.view
    ..devicePixelRatio = 1
    ..physicalSize = size;
  tester.platformDispatcher
    ..localesTestValue = [Locale(locale)]
    ..textScaleFactorTestValue = textScale
    ..platformBrightnessTestValue = dark ? Brightness.dark : Brightness.light;
  addTearDown(() {
    familyClock = DateTime.now;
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
        '"fullName":"${locale == 'ar' ? 'أمينة الهاشمي' : 'Amina Al-Hashimi'}",'
        '"role":"PARENT","email":"amina@example.org"}',
  });
  await configureDependencies();
  final fake = api ?? FakeFamily();
  getIt<ApiClient>().dio.httpClientAdapter = fake;
  await tester.pumpWidget(
    RepaintBoundary(key: boundary, child: const DarbApp()),
  );
  await settle(tester);
  GoRouter.of(tester.element(find.byType(Navigator).last)).go(path);
  await settle(tester);
  return fake;
}

/// Ambient motion never ends, so pumpAndSettle would not return.
Future<void> settle(WidgetTester tester) async {
  for (var i = 0; i < 24; i++) {
    await tester.pump(const Duration(milliseconds: 100));
  }
}

/// Writes PNGs only when DARB_SHOTS names a folder.
final shotsDir = Platform.environment['DARB_SHOTS'];

Future<void> loadFonts() async {
  if (shotsDir == null) return;
  final root =
      Platform.environment['FLUTTER_ROOT'] ??
      File(Platform.resolvedExecutable).parent.parent.parent.parent.parent.path;
  Future<void> load(String family, List<String> paths) async {
    final loader = FontLoader(family);
    for (final file in paths.map(File.new).where((f) => f.existsSync())) {
      loader.addFont(
        Future.value(ByteData.sublistView(file.readAsBytesSync())),
      );
    }
    await loader.load();
  }

  await load('MaterialIcons', [
    '$root/bin/cache/artifacts/material_fonts/MaterialIcons-Regular.otf',
  ]);
  await load('Cormorant', ['assets/fonts/Cormorant-wght.ttf']);
  await load('NotoNaskhArabic', ['assets/fonts/NotoNaskhArabic-wght.ttf']);
  // Stands in for the system font; it has Latin and Arabic.
  for (final family in const [
    'Roboto',
    'CupertinoSystemText',
    'CupertinoSystemDisplay',
    '.AppleSystemUIFont',
  ]) {
    await load(family, ['/usr/share/fonts/truetype/dejavu/DejaVuSans.ttf']);
  }
}

Future<void> save(WidgetTester tester, String name) async {
  final dir = shotsDir;
  if (dir == null) return;
  await tester.runAsync(() async {
    final render =
        boundary.currentContext!.findRenderObject()! as RenderRepaintBoundary;
    final image = await render.toImage(pixelRatio: 1.5);
    final data = await image.toByteData(format: ui.ImageByteFormat.png);
    File('$dir/$name.png')
      ..createSync(recursive: true)
      ..writeAsBytesSync(data!.buffer.asUint8List());
    image.dispose();
  });
}
