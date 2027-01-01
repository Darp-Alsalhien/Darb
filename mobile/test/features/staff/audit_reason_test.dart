import 'package:darb_mobile/app/di.dart';
import 'package:darb_mobile/core/network/api_client.dart';
import 'package:darb_mobile/core/ui/lantern_form.dart';
import 'package:darb_mobile/features/auth/domain/repositories/auth_repository.dart';
import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import 'fake_staff.dart';
import 'open_staff.dart';

const _arabic = 'تصحيح خطأ في سجل الحضور';
const _other = 'The teacher marked the wrong student';
const _roster = '/attendance/roster?circleId=c1';

Finder _status(String enrollment, String status) =>
    find.byKey(ValueKey('roster-status-$enrollment-$status'));

final _dialog = find.byType(AlertDialog);

final _field = find.descendant(of: _dialog, matching: find.byType(TextField));

Future<void> _answer(WidgetTester tester, String reason) async {
  expect(_dialog, findsOneWidget);
  await tester.enterText(_field, reason);
  await tapAndSettle(tester, find.text('Continue'));
}

/// No request that must not carry a reason does.
void _expectNoLeak(FakeStaff api) {
  for (final r in api.requests.where((r) => r.method == 'GET')) {
    expect(r.headers, isNot(contains('X-Audit-Reason')), reason: r.path);
    expect(r.body, isNull, reason: r.path);
  }
}

bool _carries(Sent r) =>
    r.headers.containsKey('X-Audit-Reason') ||
    (r.body is Map && (r.body! as Map).containsKey('auditReason'));

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  tearDown(() async => getIt.reset(dispose: false));

  testWidgets('two saves ask twice and send two different reasons', (
    tester,
  ) async {
    final api = await openStaff(
      tester,
      FakeStaff(role: 'SUPER_ADMIN'),
      path: _roster,
    );
    // Two changes in one save are one question.
    await tapAndSettle(tester, _status('e5', 'LATE'));
    await tapAndSettle(tester, _status('e2', 'PRESENT'));
    await tapAndSettle(tester, find.text('Save 2 changes'));
    await _answer(tester, _arabic);
    expect(_dialog, findsNothing);
    expect(api.writes.map((w) => w.method), ['POST', 'PUT']);
    expect(api.writes[1].body, {'status': 'LATE', 'auditReason': _arabic});
    // A new record needs no reason.
    expect(_carries(api.writes[0]), isFalse);

    await tapAndSettle(tester, _status('e5', 'ABSENT'));
    await tapAndSettle(tester, find.text('Save 1 change'));
    await _answer(tester, _other);
    expect(api.writes.last.body, {'status': 'ABSENT', 'auditReason': _other});
    _expectNoLeak(api);
  });

  testWidgets('the dialog explains what is wrong and keeps the text', (
    tester,
  ) async {
    final api = await openStaff(
      tester,
      FakeStaff(role: 'SUPER_ADMIN'),
      path: _roster,
    );
    await tapAndSettle(tester, _status('e5', 'LATE'));
    await tapAndSettle(tester, find.text('Save 1 change'));
    await _answer(tester, '   short   ');
    expect(find.text('Write at least 8 characters.'), findsOneWidget);
    expect(
      tester.widget<TextField>(_field).controller!.text,
      contains('short'),
    );
    await _answer(tester, 'x' * 501);
    expect(find.text('Use no more than 500 characters.'), findsOneWidget);
    expect(api.writes, isEmpty);
    await _answer(tester, '  ${'x' * 500}  ');
    expect((api.writes.single.body! as Map)['auditReason'], 'x' * 500);
  });

  testWidgets('nothing is left over after cancel or failure', (tester) async {
    final api = await openStaff(
      tester,
      FakeStaff(role: 'SUPER_ADMIN'),
      path: _roster,
    );
    await tapAndSettle(tester, _status('e5', 'LATE'));
    await tapAndSettle(tester, find.text('Save 1 change'));
    await tester.enterText(_field, _other);
    await tapAndSettle(tester, find.text('Cancel'));
    expect(api.writes, isEmpty);
    expect(find.text('Save 1 change'), findsOneWidget);

    // Asked again, with an empty field, and the save fails.
    api.failing.add('PUT attendance');
    await tapAndSettle(tester, find.text('Save 1 change'));
    expect(tester.widget<TextField>(_field).controller!.text, isEmpty);
    await _answer(tester, _other);
    expect(find.textContaining('Not saved: 1'), findsOneWidget);

    api.failing.clear();
    // Direct calls finish only while the test clock moves.
    Future<void> send(Future<Object?> call) async {
      call.ignore();
      await settle(tester);
    }

    await send(
      getIt<ApiClient>().dio.post<dynamic>(
        '/api/v1/messages',
        data: {'content': 'x'},
      ),
    );
    expect(api.writes.last.path, 'messages');
    expect(_carries(api.writes.last), isFalse);
    await tapAndSettle(tester, find.text('Save 1 change'));
    expect(tester.widget<TextField>(_field).controller!.text, isEmpty);
    await _answer(tester, _arabic);
    expect((api.writes.last.body! as Map)['auditReason'], _arabic);

    // Sign-in and token refresh.
    final refresh = getIt<Dio>(instanceName: 'refreshDio');
    refresh.httpClientAdapter = api;
    await send(
      refresh.post<dynamic>(
        '/api/v1/auth/refresh',
        data: {'refreshToken': 'r'},
      ),
    );
    expect(api.writes.last.path, 'auth/refresh');
    expect(_carries(api.writes.last), isFalse);
    // The fake answers without a session; only the request matters.
    await send(
      getIt<AuthRepository>().login(email: 'a@b.c', password: 'secret12'),
    );
    expect(api.writes.last.path, 'auth/login');
    expect(_carries(api.writes.last), isFalse);
    _expectNoLeak(api);
  });

  testWidgets('DELETE sends the Arabic reason percent-encoded', (tester) async {
    for (final (path, request) in [
      ('/parent-students/ps1', 'parent-students/ps1'),
      ('/mosque-admins/ma1', 'mosque-admins/ma1'),
    ]) {
      final api = await openStaff(
        tester,
        FakeStaff(role: 'SUPER_ADMIN'),
        path: path,
      );
      await tapAndSettle(tester, find.text('Delete'));
      await tapAndSettle(
        tester,
        find.descendant(of: _dialog, matching: find.byType(FilledButton)),
      );
      await _answer(tester, _arabic);
      final sent = api.writes.single;
      expect((sent.method, sent.path), ('DELETE', request));
      expect(sent.body, isNull);
      final header = sent.headers['X-Audit-Reason'] as String;
      expect(header, startsWith("UTF-8''%D8%AA"));
      expect(header.codeUnits.every((c) => c > 32 && c < 127), isTrue);
      expect(Uri.decodeComponent(header.substring(7)), _arabic);
      _expectNoLeak(api);
    }
  });

  testWidgets('POST and PUT of admins, parent links and records ask', (
    tester,
  ) async {
    Future<void> check(
      String path,
      Future<void> Function() save,
      String method,
      String request,
    ) async {
      final api = await openStaff(
        tester,
        FakeStaff(role: 'SUPER_ADMIN'),
        path: path,
      );
      await save();
      await _answer(tester, _arabic);
      final sent = api.writes.singleWhere((w) => w.path != 'users/search');
      expect((sent.method, sent.path), (method, request), reason: path);
      expect((sent.body! as Map)['auditReason'], _arabic, reason: path);
      expect(sent.headers, isNot(contains('X-Audit-Reason')), reason: path);
    }

    Future<void> saveChanges() =>
        tapAndSettle(tester, find.text('Save changes'));
    Future<void> create() async {
      await tester.enterText(find.byType(TextField).first, 'Omar');
      await tapAndSettle(tester, find.text('Search'));
      await saveChanges();
    }

    await check(
      '/parent-students/ps1/edit',
      saveChanges,
      'PUT',
      'parent-students/ps1',
    );
    await check(
      '/mosque-admins/ma1/edit',
      saveChanges,
      'PUT',
      'mosque-admins/ma1',
    );
    await check('/parent-students/new', create, 'POST', 'parent-students');
    await check('/mosque-admins/new', create, 'POST', 'mosque-admins');
    await check(
      '/admin',
      () => tapAndSettle(tester, find.text('Approve').last),
      'PUT',
      'enrollments/e8',
    );
    await check('/attendance/a4/edit', saveChanges, 'PUT', 'attendance/a4');
  });

  testWidgets('no other save asks a super admin', (tester) async {
    final api = await openStaff(
      tester,
      FakeStaff(role: 'SUPER_ADMIN'),
      path: '/students/s1/edit',
    );
    await tapAndSettle(tester, find.text('Save changes'));
    expect(_dialog, findsNothing);
    await goTo(tester, _roster);
    await tapAndSettle(tester, _status('e2', 'PRESENT'));
    await tapAndSettle(tester, find.text('Save 1 change'));
    expect(_dialog, findsNothing);
    expect(api.writes.map((w) => (w.method, w.path)), [
      ('PUT', 'students/s1'),
      ('POST', 'attendance'),
    ]);
    expect(api.writes.where(_carries), isEmpty);
  });

  testWidgets('a new record from the single form is not asked about', (
    tester,
  ) async {
    final api = await openStaff(
      tester,
      FakeStaff(role: 'SUPER_ADMIN'),
      path: '/attendance/new',
    );
    await tapAndSettle(tester, find.byType(LanternSubmitButton));
    expect(_dialog, findsNothing);
    expect(api.writes.map((w) => (w.method, w.path)), [('POST', 'attendance')]);
    expect(api.writes.where(_carries), isEmpty);
  });

  for (final role in ['TEACHER', 'MOSQUE_ADMIN']) {
    testWidgets('$role is never asked and never sends a reason', (
      tester,
    ) async {
      final api = await openStaff(tester, FakeStaff(role: role), path: _roster);
      await tapAndSettle(tester, _status('e5', 'LATE'));
      await tapAndSettle(tester, find.text('Save 1 change'));
      expect(_dialog, findsNothing);
      expect(api.writes.single.method, 'PUT');
      expect(api.writes.where(_carries), isEmpty);
    });
  }
}
