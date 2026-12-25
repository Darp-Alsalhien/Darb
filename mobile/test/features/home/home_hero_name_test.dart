import 'dart:async';

import 'package:darb_mobile/app/di.dart';
import 'package:darb_mobile/app/theme/app_theme.dart';
import 'package:darb_mobile/app/theme/app_theme_id.dart';
import 'package:darb_mobile/core/network/api_client.dart';
import 'package:darb_mobile/features/auth/domain/entities/auth_session.dart';
import 'package:darb_mobile/features/auth/presentation/session/auth_session_cubit.dart';
import 'package:darb_mobile/features/home/presentation/home_page.dart';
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

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  tearDown(() async {
    await getIt.reset(dispose: false);
  });

  for (final locale in const [Locale('en'), Locale('ar')]) {
    testWidgets(
      'home hero shows the full mixed mosque name in ${locale.languageCode}',
      (tester) async {
        FlutterSecureStorage.setMockInitialValues({
          'darb.locale': locale.languageCode,
          'darb.access_token': 'a',
          'darb.refresh_token': 'r',
        });
        await configureDependencies();
        getIt<ApiClient>().dio.httpClientAdapter = FakeApi(role: 'TEACHER');
        getIt<AuthSessionCubit>().onLoggedIn(
          const AuthSession(
            accessToken: 'a',
            refreshToken: 'r',
            tokenType: 'Bearer',
            expiresIn: 3600,
            userId: 'ut1',
            fullName: 'Maryam Al-Khatib',
            role: 'TEACHER',
            email: 'maryam@example.org',
          ),
        );
        unawaited(getIt<WorkspaceCubit>().load());
        tester.view
          ..devicePixelRatio = 1
          ..physicalSize = const Size(320, 640);
        tester.platformDispatcher
          ..textScaleFactorTestValue = 1.3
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
              ],
              child: const HomePage(),
            ),
          ),
        );
        await _settle(tester);

        const mosque = 'مسجد النور · Al-Noor Mosque';
        final finder = find.text(mosque);
        expect(finder, findsOneWidget);
        final widget = tester.widget<Text>(finder);
        expect(widget.maxLines, isNull);
        expect(widget.overflow, isNot(TextOverflow.ellipsis));
        final paragraph = tester.renderObject<RenderParagraph>(finder);
        expect(paragraph.didExceedMaxLines, isFalse);
        expect(paragraph.size.height, greaterThan(30));
        expect(tester.takeException(), isNull);
      },
    );
  }
}
