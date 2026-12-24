import 'dart:async';
import 'dart:convert';
import 'dart:typed_data';

import 'package:darb_mobile/app/di.dart';
import 'package:darb_mobile/app/theme/app_theme.dart';
import 'package:darb_mobile/app/theme/app_theme_id.dart';
import 'package:darb_mobile/core/network/api_client.dart';
import 'package:darb_mobile/core/ui/darb_status.dart';
import 'package:darb_mobile/features/auth/domain/entities/auth_session.dart';
import 'package:darb_mobile/features/auth/presentation/session/auth_session_cubit.dart';
import 'package:darb_mobile/features/goals/presentation/student_goals_page.dart';
import 'package:darb_mobile/features/workspace/presentation/mosque_context_cubit.dart';
import 'package:darb_mobile/features/workspace/presentation/workspace_cubit.dart';
import 'package:darb_mobile/l10n/app_localizations.dart';
import 'package:dio/dio.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import '../../visual/fake_api.dart';

class _GoalsApi implements HttpClientAdapter {
  _GoalsApi(this._inner, this._goals);

  final HttpClientAdapter _inner;
  final List<Map<String, dynamic>> _goals;

  @override
  Future<ResponseBody> fetch(
    RequestOptions options,
    Stream<Uint8List>? requestStream,
    Future<void>? cancelFuture,
  ) {
    if (options.path == '/api/v1/goals/student/s1') {
      return Future.value(
        ResponseBody.fromString(
          jsonEncode({'success': true, 'message': 'ok', 'data': _goals}),
          200,
          headers: {
            Headers.contentTypeHeader: [Headers.jsonContentType],
          },
        ),
      );
    }
    return _inner.fetch(options, requestStream, cancelFuture);
  }

  @override
  void close({bool force = false}) => _inner.close(force: force);
}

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

  testWidgets('goal status pill is omitted for empty statuses and unknown '
      'status still says Unknown status', (tester) async {
    FlutterSecureStorage.setMockInitialValues({
      'darb.locale': 'en',
      'darb.access_token': 'a',
      'darb.refresh_token': 'r',
    });
    await configureDependencies();
    getIt<ApiClient>().dio.httpClientAdapter = _GoalsApi(
      FakeApi(role: 'TEACHER'),
      [
        {'id': 'g1', 'title': 'Null status goal', 'status': null},
        {'id': 'g2', 'title': 'Empty status goal', 'status': ''},
        {'id': 'g3', 'title': 'Spaces status goal', 'status': '   '},
        {'id': 'g4', 'title': 'Unknown status goal', 'status': 'ON_HOLD'},
        {'id': 'g5', 'title': 'Completed status goal', 'status': 'COMPLETED'},
        {'id': 'g6', 'title': 'Progress status goal', 'status': 'IN_PROGRESS'},
      ],
    );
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
      ..physicalSize = const Size(320, 3000);
    tester.platformDispatcher
      ..textScaleFactorTestValue = 1.3
      ..localesTestValue = [const Locale('en')];
    addTearDown(() {
      tester.view.reset();
      tester.platformDispatcher.clearAllTestValues();
    });

    await tester.pumpWidget(
      MaterialApp(
        locale: const Locale('en'),
        theme: AppTheme.build(
          AppThemeId.sanctuaryDay,
          locale: const Locale('en'),
        ),
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        home: MultiBlocProvider(
          providers: [
            BlocProvider.value(value: getIt<AuthSessionCubit>()),
            BlocProvider.value(value: getIt<WorkspaceCubit>()),
            BlocProvider.value(value: getIt<MosqueContextCubit>()),
          ],
          child: const StudentGoalsPage(studentId: 's1'),
        ),
      ),
    );
    await _settle(tester);

    expect(find.text('Unknown status'), findsOneWidget);
    expect(find.byType(StatusPill), findsNWidgets(3));

    for (final title in [
      'Null status goal',
      'Empty status goal',
      'Spaces status goal',
    ]) {
      final tile = find
          .ancestor(of: find.text(title), matching: find.byType(Column))
          .first;
      expect(
        find.descendant(of: tile, matching: find.byType(StatusPill)),
        findsNothing,
      );
      expect(
        find.descendant(of: tile, matching: find.byType(Wrap)),
        findsNothing,
      );
    }

    final completedTile = find
        .ancestor(
          of: find.text('Completed status goal'),
          matching: find.byType(Column),
        )
        .first;
    expect(
      find.descendant(of: completedTile, matching: find.text('Completed')),
      findsOneWidget,
    );

    final unknownTile = find
        .ancestor(
          of: find.text('Unknown status goal'),
          matching: find.byType(Column),
        )
        .first;
    expect(
      find.descendant(of: unknownTile, matching: find.byType(StatusPill)),
      findsOneWidget,
    );
    expect(
      find.descendant(of: unknownTile, matching: find.text('Unknown status')),
      findsOneWidget,
    );
    expect(tester.takeException(), isNull);
  });
}
