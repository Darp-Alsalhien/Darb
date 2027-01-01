import 'dart:io';
import 'dart:ui' as ui;

import 'package:darb_mobile/app/theme/app_theme.dart';
import 'package:darb_mobile/app/theme/app_theme_id.dart';
import 'package:darb_mobile/l10n/app_localizations.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

/// Where to write PNGs; nothing is written when unset.
final shotsDir = Platform.environment['DARB_SHOTS'];

final _boundary = GlobalKey();
var _fontsLoaded = false;

/// Test fonts have no glyph fallback, so real ones are loaded for pictures.
Future<void> _loadFonts() async {
  if (_fontsLoaded || shotsDir == null) return;
  _fontsLoaded = true;
  final root =
      Platform.environment['FLUTTER_ROOT'] ??
      File(Platform.resolvedExecutable).parent.parent.parent.parent.parent.path;
  final material = '$root/bin/cache/artifacts/material_fonts';
  const dejavu = '/usr/share/fonts/truetype/dejavu/DejaVuSans.ttf';
  Future<void> load(String family, List<String> paths) async {
    final loader = FontLoader(family);
    for (final file in paths.map(File.new).where((f) => f.existsSync())) {
      loader.addFont(
        Future.value(ByteData.sublistView(file.readAsBytesSync())),
      );
    }
    await loader.load();
  }

  await load('MaterialIcons', ['$material/MaterialIcons-Regular.otf']);
  await load('Roboto', [
    '$material/Roboto-Regular.ttf',
    '$material/Roboto-Medium.ttf',
    '$material/Roboto-Bold.ttf',
  ]);
  await load('Cormorant', ['assets/fonts/Cormorant-wght.ttf']);
  await load('NotoNaskhArabic', ['assets/fonts/NotoNaskhArabic-wght.ttf']);
  await load('DejaVu', [dejavu]);
}

/// [child] on a themed, localized page, scrolling if taller than [size].
Future<void> pumpShot(
  WidgetTester tester, {
  required Widget child,
  String locale = 'en',
  Size size = const Size(390, 844),
  double textScale = 1,
  bool dark = true,
  bool still = false,
  bool page = true,
  bool settle = true,
}) async {
  await tester.runAsync(_loadFonts);
  tester.view
    ..devicePixelRatio = 2
    ..physicalSize = size * 2;
  addTearDown(tester.view.reset);
  final theme = AppTheme.build(
    dark ? AppThemeId.sanctuaryNight : AppThemeId.sanctuaryDay,
  );
  await tester.pumpWidget(
    RepaintBoundary(
      key: _boundary,
      child: MaterialApp(
        debugShowCheckedModeBanner: false,
        theme: locale == 'ar' && shotsDir != null
            ? theme.copyWith(
                textTheme: theme.textTheme.apply(
                  fontFamilyFallback: ['DejaVu'],
                ),
              )
            : theme,
        locale: Locale(locale),
        supportedLocales: AppLocalizations.supportedLocales,
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        builder: (context, inner) => MediaQuery(
          data: MediaQuery.of(context).copyWith(
            textScaler: TextScaler.linear(textScale),
            disableAnimations: still,
          ),
          child: inner!,
        ),
        home: page
            ? Scaffold(
                body: SingleChildScrollView(
                  padding: const EdgeInsets.all(16),
                  child: child,
                ),
              )
            : child,
      ),
    ),
  );
  if (!settle) return;
  await tester.runAsync(
    () => Future<void>.delayed(const Duration(milliseconds: 100)),
  );
  await tester.pump(const Duration(milliseconds: 1200));
  await tester.pump(const Duration(milliseconds: 100));
}

Future<void> saveShot(WidgetTester tester, String name) async {
  final dir = shotsDir;
  if (dir == null) return;
  await tester.runAsync(() async {
    final render =
        _boundary.currentContext!.findRenderObject()! as RenderRepaintBoundary;
    final image = await render.toImage(pixelRatio: 2);
    final data = await image.toByteData(format: ui.ImageByteFormat.png);
    File('$dir/$name.png')
      ..createSync(recursive: true)
      ..writeAsBytesSync(data!.buffer.asUint8List());
    image.dispose();
  });
}
