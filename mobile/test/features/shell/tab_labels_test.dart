import 'dart:io';

import 'package:darb_mobile/app/app.dart';
import 'package:darb_mobile/app/di.dart';
import 'package:darb_mobile/core/network/api_client.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../visual/fake_api.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  setUpAll(_loadFonts);

  tearDown(() async {
    await getIt.reset(dispose: false);
  });

  testWidgets('German tab labels share one font size at 320pt and 1.3x text', (
    tester,
  ) async {
    debugDefaultTargetPlatformOverride = TargetPlatform.iOS;
    debugDisableShadows = false;
    WidgetsApp.debugAllowBannerOverride = false;
    addTearDown(() {
      debugDefaultTargetPlatformOverride = null;
      debugDisableShadows = true;
      WidgetsApp.debugAllowBannerOverride = true;
    });

    const size = Size(320, 568);
    tester.view
      ..devicePixelRatio = 2
      ..physicalSize = size * 2
      ..padding = const FakeViewPadding(top: 40)
      ..viewPadding = const FakeViewPadding(top: 40);
    tester.platformDispatcher
      ..platformBrightnessTestValue = Brightness.light
      ..textScaleFactorTestValue = 1.3
      ..localesTestValue = [const Locale('de')];
    addTearDown(() {
      tester.view.reset();
      tester.platformDispatcher.clearAllTestValues();
    });

    FlutterSecureStorage.setMockInitialValues({
      'darb.locale': 'de',
      'darb.access_token': 'a',
      'darb.refresh_token': 'r',
      'darb.auth_session':
          '{"accessToken":"a","refreshToken":"r","tokenType":"Bearer",'
          '"expiresIn":3600,"userId":"ut1","fullName":"Maryam Al-Khatib",'
          '"role":"TEACHER","email":"maryam@example.org"}',
    });
    await configureDependencies();
    getIt<ApiClient>().dio.httpClientAdapter = FakeApi(role: 'TEACHER');

    await tester.pumpWidget(const DarbApp());
    await _settle(tester);
    final context = tester.element(find.byType(Navigator).last);
    GoRouter.of(context).go('/home');
    await _settle(tester);

    final scaffold = tester
        .widgetList<Scaffold>(find.byType(Scaffold))
        .firstWhere((s) => s.bottomNavigationBar != null);
    final bar = find.byWidget(scaffold.bottomNavigationBar!);
    expect(bar, findsOneWidget);

    final labels = tester
        .widgetList<Text>(find.descendant(of: bar, matching: find.byType(Text)))
        .toList();
    expect(labels.map((text) => text.data), contains('Anwesenheit'));
    expect(labels.map((text) => text.data), contains('Kreise'));
    expect(labels.length, greaterThanOrEqualTo(3));

    final sizes = labels.map((text) => text.style?.fontSize).toSet();
    expect(
      sizes,
      hasLength(1),
      reason:
          'tab label font sizes: ${labels.map((t) => '${t.data}=${t.style?.fontSize}').join(', ')}',
    );
    expect(labels.first.style?.fontSize, isNotNull);
    expect(labels.first.style!.fontSize!, greaterThanOrEqualTo(9));
    expect(
      labels.every((text) => text.textScaler == TextScaler.noScaling),
      isTrue,
    );
  });
}

Future<void> _settle(WidgetTester tester) async {
  for (var i = 0; i < 24; i++) {
    await tester.pump(const Duration(milliseconds: 100));
  }
}

Future<void> _loadFonts() async {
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

  final flutterRoot =
      Platform.environment['FLUTTER_ROOT'] ??
      File(Platform.resolvedExecutable).parent.parent.parent.parent.parent.path;
  await load('MaterialIcons', [
    '$flutterRoot/bin/cache/artifacts/material_fonts/MaterialIcons-Regular.otf',
  ]);
  await load('Cormorant', ['assets/fonts/Cormorant-wght.ttf']);
  await load('NotoNaskhArabic', ['assets/fonts/NotoNaskhArabic-wght.ttf']);
  final roboto = [
    for (final w in ['Regular', 'Medium', 'Bold'])
      '$flutterRoot/bin/cache/artifacts/material_fonts/Roboto-$w.ttf',
  ];
  for (final family in const [
    'CupertinoSystemText',
    'CupertinoSystemDisplay',
    '.AppleSystemUIFont',
    '.SF UI Text',
    '.SF UI Display',
    'Roboto',
  ]) {
    await load(family, roboto);
  }
}
