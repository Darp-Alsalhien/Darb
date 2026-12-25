import 'package:darb_mobile/app/di.dart';
import 'package:darb_mobile/app/theme/app_theme.dart';
import 'package:darb_mobile/app/theme/app_theme_id.dart';
import 'package:darb_mobile/core/network/api_client.dart';
import 'package:darb_mobile/features/admin/presentation/admin_dashboard_page.dart';
import 'package:darb_mobile/features/auth/domain/entities/auth_session.dart';
import 'package:darb_mobile/features/auth/presentation/session/auth_session_cubit.dart';
import 'package:darb_mobile/features/workspace/presentation/mosque_context_cubit.dart';
import 'package:darb_mobile/features/workspace/presentation/workspace_cubit.dart';
import 'package:darb_mobile/l10n/app_localizations.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import '../../visual/fake_api.dart';

Future<void> _settle(WidgetTester tester) async {
  for (var i = 0; i < 24; i++) {
    await tester.pump(const Duration(milliseconds: 100));
  }
}

Future<void> _pump(
  WidgetTester tester, {
  required Locale locale,
  required double width,
  required double textScale,
}) async {
  FlutterSecureStorage.setMockInitialValues({
    'darb.locale': locale.languageCode,
    'darb.access_token': 'a',
    'darb.refresh_token': 'r',
  });
  await configureDependencies();
  getIt<ApiClient>().dio.httpClientAdapter = FakeApi(role: 'MOSQUE_ADMIN');
  getIt<AuthSessionCubit>().onLoggedIn(
    const AuthSession(
      accessToken: 'a',
      refreshToken: 'r',
      tokenType: 'Bearer',
      expiresIn: 3600,
      userId: 'u1',
      fullName: 'Samira Haddad',
      role: 'MOSQUE_ADMIN',
      email: 'samira@example.org',
    ),
  );
  tester.view
    ..devicePixelRatio = 1
    ..physicalSize = Size(width, 900);
  tester.platformDispatcher
    ..textScaleFactorTestValue = textScale
    ..localesTestValue = [locale];
  addTearDown(() {
    tester.view.reset();
    tester.platformDispatcher.clearAllTestValues();
  });
  await tester.pumpWidget(
    MaterialApp(
      locale: locale,
      theme: AppTheme.build(AppThemeId.sanctuaryDay, locale: locale),
      localizationsDelegates: AppLocalizations.localizationsDelegates,
      supportedLocales: AppLocalizations.supportedLocales,
      home: MultiBlocProvider(
        providers: [
          BlocProvider.value(value: getIt<AuthSessionCubit>()),
          BlocProvider.value(value: getIt<WorkspaceCubit>()),
          BlocProvider.value(value: getIt<MosqueContextCubit>()),
        ],
        child: const AdminDashboardPage(),
      ),
    ),
  );
  await _settle(tester);
}

int _lineCount(RenderParagraph paragraph) {
  final text = paragraph.text.toPlainText();
  if (text.isEmpty) return 0;
  final boxes = paragraph.getBoxesForSelection(
    TextSelection(baseOffset: 0, extentOffset: text.length),
  );
  return boxes.map((box) => box.top.round()).toSet().length;
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  tearDown(() async {
    await getIt.reset(dispose: false);
  });

  testWidgets('long German join-request labels stack with approve first', (
    tester,
  ) async {
    await _pump(tester, locale: const Locale('de'), width: 320, textScale: 1.3);

    final approve = find.text('Freigeben').first;
    final reject = find.text('Ablehnen').first;
    final approveRect = tester.getRect(approve);
    final rejectRect = tester.getRect(reject);
    expect(rejectRect.top, greaterThan(approveRect.bottom));

    for (final label in [approve, reject]) {
      final paragraph = tester.renderObject<RenderParagraph>(label);
      expect(_lineCount(paragraph), 1);
      expect(paragraph.didExceedMaxLines, isFalse);
    }
    expect(tester.takeException(), isNull);
  });

  testWidgets('short join-request labels stay side by side', (tester) async {
    await _pump(tester, locale: const Locale('en'), width: 430, textScale: 1.0);

    final approve = tester.getRect(find.text('Approve').first);
    final reject = tester.getRect(find.text('Reject').first);
    expect(reject.left, greaterThan(approve.right));
    expect(reject.center.dy, moreOrLessEquals(approve.center.dy, epsilon: 1));
    expect(
      _lineCount(
        tester.renderObject<RenderParagraph>(find.text('Approve').first),
      ),
      1,
    );
    expect(
      _lineCount(
        tester.renderObject<RenderParagraph>(find.text('Reject').first),
      ),
      1,
    );
    expect(tester.takeException(), isNull);
  });
}
