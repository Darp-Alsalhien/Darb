import 'dart:ui' show Tristate;

import 'package:darb_mobile/app/app.dart';
import 'package:darb_mobile/app/di.dart';
import 'package:darb_mobile/core/network/api_client.dart';
import 'package:darb_mobile/features/attendance/domain/entities/attendance_create_input.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../visual/fake_api.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  tearDown(() async {
    await getIt.reset(dispose: false);
  });

  testWidgets('roster status changes in one tap', (tester) async {
    FlutterSecureStorage.setMockInitialValues({
      'darb.locale': 'en',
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
    GoRouter.of(context).go('/attendance/roster?circleId=c1');
    await _settle(tester);

    final present = find.byKey(
      const ValueKey('roster-status-e2-${AttendanceStatus.present}'),
    );
    final absent = find.byKey(
      const ValueKey('roster-status-e2-${AttendanceStatus.absent}'),
    );
    expect(present, findsOneWidget);
    expect(absent, findsOneWidget);
    // Nothing is chosen for the teacher until they say so.
    expect(
      tester.getSemantics(present).flagsCollection.isSelected,
      Tristate.isFalse,
    );
    await tester.tap(find.text('Mark all present'));
    await tester.pump();
    expect(tester.getSemantics(present).label, contains('Present'));
    expect(
      tester.getSemantics(present).flagsCollection.isSelected,
      Tristate.isTrue,
    );

    await tester.tap(absent);
    await tester.pump();

    expect(tester.getSemantics(absent).label, contains('Absent'));
    expect(
      tester.getSemantics(absent).flagsCollection.isSelected,
      Tristate.isTrue,
    );
    expect(
      tester.getSemantics(present).flagsCollection.isSelected,
      Tristate.isFalse,
    );
  });
}

Future<void> _settle(WidgetTester tester) async {
  for (var i = 0; i < 24; i++) {
    await tester.pump(const Duration(milliseconds: 100));
  }
}
