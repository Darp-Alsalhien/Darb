import 'package:darb_mobile/app/di.dart';
import 'package:darb_mobile/core/l10n/enum_labels.dart';
import 'package:darb_mobile/core/ui/darb_card.dart';
import 'package:darb_mobile/core/ui/darb_status.dart';
import 'package:darb_mobile/features/attendance/domain/entities/attendance_create_input.dart';
import 'package:darb_mobile/features/staff/data/staff_repository.dart';
import 'package:darb_mobile/features/staff/presentation/staff_widgets.dart';
import 'package:darb_mobile/l10n/app_localizations.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import 'fake_staff.dart';
import 'open_staff.dart';

Finder _status(String enrollment, String status) =>
    find.byKey(ValueKey('roster-status-$enrollment-$status'));

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  tearDown(() async => getIt.reset(dispose: false));

  group('teacher home', () {
    testWidgets('shows today, what waits, the week and a kind word', (
      tester,
    ) async {
      await openStaff(tester, FakeStaff());
      expect(find.text('Finish attendance'), findsOneWidget);
      expect(find.text('Take attendance'), findsOneWidget);
      expect(find.text('1 of 5 recorded'), findsOneWidget);
      expect(find.text('Waiting for you'), findsOneWidget);
      expect(find.byKey(const ValueKey('waiting-h1')), findsOneWidget);
      expect(find.byKey(const ValueKey('waiting-h3')), findsNothing);
      expect(find.textContaining('146'), findsWidgets);
      expect(find.textContaining('Absences: 2'), findsOneWidget);
      expect(tester.takeException(), isNull);
    });

    testWidgets('grades with one tap and can correct it', (tester) async {
      final api = await openStaff(tester, FakeStaff());
      final card = find.byKey(const ValueKey('waiting-h1'));
      await tapAndSettle(
        tester,
        find.descendant(of: card, matching: find.text('Excellent')),
      );
      expect(api.writes.single.path, 'memorization/h1');
      expect(api.writes.single.body, {'grade': 'EXCELLENT'});
      expect(find.text('Graded: Excellent'), findsOneWidget);

      await tapAndSettle(tester, find.text('Change grade'));
      await tapAndSettle(
        tester,
        find.descendant(of: card, matching: find.text('Good')),
      );
      expect(api.writes.last.body, {'grade': 'GOOD'});
      expect(find.text('Graded: Good'), findsOneWidget);
    });

    testWidgets('a failed grade puts the recitation back', (tester) async {
      final api = await openStaff(
        tester,
        FakeStaff()..failing.add('PUT memorization'),
      );
      final card = find.byKey(const ValueKey('waiting-h1'));
      await tapAndSettle(
        tester,
        find.descendant(of: card, matching: find.text('Excellent')),
      );
      expect(api.writes, hasLength(1));
      expect(
        find.text('The grade was not saved. Please try again.'),
        findsOneWidget,
      );
      expect(find.textContaining('Graded:'), findsNothing);
      expect(
        find.descendant(of: card, matching: find.byType(OutlinedButton)),
        findsNWidgets(5),
      );
    });

    testWidgets('one failed section leaves the rest of the page', (
      tester,
    ) async {
      final api = await openStaff(
        tester,
        FakeStaff()..failing.add('memorization/circle'),
      );
      expect(find.text('Retry'), findsOneWidget);
      expect(find.text('Finish attendance'), findsOneWidget);
      expect(find.textContaining('146'), findsWidgets);
      expect(find.textContaining('Absences: 2'), findsOneWidget);

      api.failing.clear();
      await tapAndSettle(tester, find.text('Retry'));
      expect(find.byKey(const ValueKey('waiting-h1')), findsOneWidget);
      expect(find.text('Retry'), findsNothing);
    });
  });

  group('admin home', () {
    testWidgets('mosque admin decides from home', (tester) async {
      final api = await openStaff(tester, FakeStaff(role: 'MOSQUE_ADMIN'));
      expect(find.text('Samira Haddad'), findsOneWidget);
      expect(find.text('Lukas Bergmann'), findsOneWidget);
      expect(find.byType(AlertDialog), findsNothing);
      await tapAndSettle(tester, find.text('Approve').last);
      expect(find.byType(AlertDialog), findsNothing);
      expect(api.writes.single.path, 'enrollments/e8');
      expect(api.writes.single.body, {'status': 'ACTIVE'});
    });

    testWidgets('a failed number leaves decisions and circles', (tester) async {
      await openStaff(
        tester,
        FakeStaff(role: 'MOSQUE_ADMIN')..failing.add('payments'),
      );
      expect(find.text('Retry'), findsOneWidget);
      expect(find.text('Samira Haddad'), findsOneWidget);
      expect(find.text('Al-Fajr circle'), findsWidgets);
      expect(tester.takeException(), isNull);
    });
  });

  group('attendance state', () {
    for (final role in ['TEACHER', 'MOSQUE_ADMIN']) {
      testWidgets('$role: half done does not look done', (tester) async {
        await openStaff(tester, FakeStaff(role: role));
        final pill = find.ancestor(
          of: find.text('1 of 5 recorded'),
          matching: find.byType(StatusPill),
        );
        expect(tester.widget<StatusPill>(pill).tone, StatusTone.warning);
        expect(tester.widget<StatusPill>(pill).icon, isNot(Icons.check));
        expect(find.text('Finish attendance'), findsOneWidget);
        expect(find.text('View or change'), findsNothing);
      });

      testWidgets('$role: a finished circle goes quiet', (tester) async {
        await openStaff(tester, FakeStaff(role: role)..allRecorded = true);
        final pill = find.ancestor(
          of: find.text('Recorded: 5 of 5'),
          matching: find.byType(StatusPill),
        );
        expect(tester.widget<StatusPill>(pill).tone, StatusTone.success);
        expect(tester.widget<StatusPill>(pill).icon, Icons.check);
        expect(
          find.widgetWithText(TextButton, 'View or change'),
          findsOneWidget,
        );
        expect(find.text('Finish attendance'), findsNothing);
        await tapAndSettle(tester, find.text('View or change'));
        expect(_status('e1', 'PRESENT'), findsOneWidget);
      });
    }

    test('only active students of the circle count', () {
      const active = [
        StaffEnrollment(
          id: 'e1',
          studentId: 's1',
          studentName: 'A',
          circleId: 'c1',
          circleName: 'C',
          status: 'ACTIVE',
        ),
      ];
      const records = [
        RosterRecord(
          id: 'a',
          enrollmentId: 'e1',
          date: '2026-12-31',
          status: 'PRESENT',
        ),
        RosterRecord(
          id: 'b',
          enrollmentId: 'e1',
          date: '2026-12-31',
          status: 'LATE',
        ),
        RosterRecord(
          id: 'c',
          enrollmentId: 'gone',
          date: '2026-12-31',
          status: 'PRESENT',
        ),
      ];
      expect(recordedOn('2026-12-31', 'c1', active, records), 1);
      expect(recordedOn('2026-12-30', 'c1', active, records), 0);
      expect(recordedOn('2026-12-31', 'c1', active, null), isNull);
    });
  });

  group('number tiles', () {
    Finder tile(String label) =>
        find.ancestor(of: find.text(label), matching: find.byType(DarbCard));

    for (final width in [390.0, 320.0]) {
      testWidgets('two by two at $width', (tester) async {
        await openStaff(
          tester,
          FakeStaff(role: 'SUPER_ADMIN'),
          size: Size(width, 6000),
        );
        final students = tester.getTopLeft(tile('Students').first);
        final circles = tester.getTopLeft(tile('Circles').first);
        final pending = tester.getTopLeft(tile('Pending enrollments').first);
        expect(circles.dy, students.dy);
        expect(circles.dx, greaterThan(students.dx));
        expect(pending.dy, greaterThan(students.dy));
        expect(tester.takeException(), isNull);
      });
    }

    testWidgets('one column with large text', (tester) async {
      await openStaff(
        tester,
        FakeStaff(role: 'MOSQUE_ADMIN'),
        size: const Size(320, 9000),
        textScale: 1.6,
      );
      final students = tester.getTopLeft(tile('Students').first);
      final circles = tester.getTopLeft(tile('Circles').first);
      expect(circles.dx, students.dx);
      expect(circles.dy, greaterThan(students.dy));
    });

    for (final (label, path) in [
      ('Students', '/students'),
      ('Circles', '/circles'),
      ('Pending enrollments', '/enrollments'),
      ('Overdue payments', '/payments'),
    ]) {
      testWidgets('$label opens $path', (tester) async {
        await openStaff(tester, FakeStaff(role: 'MOSQUE_ADMIN'));
        await tapAndSettle(tester, tile(label).first);
        final context = tester.element(find.byType(Navigator).last);
        expect(GoRouter.of(context).state.uri.path, path);
      });
    }
  });

  group('roster buttons', () {
    for (final (locale, width, scale) in [
      ('en', 390.0, 1.0),
      ('de', 390.0, 1.0),
      ('ar', 390.0, 1.0),
      ('de', 320.0, 1.0),
      ('de', 320.0, 1.6),
      ('ar', 320.0, 1.6),
    ]) {
      testWidgets('are labelled: $locale $width x$scale', (tester) async {
        await openStaff(
          tester,
          FakeStaff(),
          path: '/attendance/roster?circleId=c1',
          locale: locale,
          size: Size(width, 9000),
          textScale: scale,
        );
        await tapAndSettle(tester, _status('e2', 'EXCUSED'));
        final l10n = AppLocalizations.of(tester.element(_status('e2', 'LATE')));
        for (final status in AttendanceStatus.values) {
          final mark = _status('e2', status);
          final label = find.descendant(
            of: mark,
            matching: find.text(statusLabel(l10n, status)),
          );
          expect(label, findsOneWidget);
          // The word stays on one line.
          final paragraph = tester.renderObject<RenderParagraph>(
            find.descendant(of: label, matching: find.byType(RichText)),
          );
          expect(
            paragraph.size.height,
            lessThan(paragraph.getMinIntrinsicHeight(double.infinity) * 1.5),
            reason: status,
          );
          expect(tester.getSize(mark).height, greaterThanOrEqualTo(48));
          expect(tester.getSize(mark).width, greaterThanOrEqualTo(48));
          // Selected by border and weight, not by colour alone.
          final selected = status == 'EXCUSED';
          final shape =
              tester
                      .widget<Material>(
                        find.descendant(
                          of: mark,
                          matching: find.byType(Material),
                        ),
                      )
                      .shape!
                  as RoundedRectangleBorder;
          expect(shape.side.color == Colors.transparent, !selected);
          expect(
            tester.widget<Text>(label).style!.fontWeight,
            selected ? FontWeight.w700 : FontWeight.w500,
          );
        }
        expect(tester.takeException(), isNull);
      });
    }
  });

  group('roster', () {
    const path = '/attendance/roster?circleId=c1';

    testWidgets('all present, exceptions, and only changes are saved', (
      tester,
    ) async {
      final api = await openStaff(tester, FakeStaff(), path: path);
      expect(find.text('No changes to save'), findsOneWidget);
      await tapAndSettle(tester, find.text('Mark all present'));
      // The family's excuse is left for a decision.
      expect(find.text('Save 4 changes'), findsOneWidget);
      await tapAndSettle(tester, _status('e2', 'ABSENT'));
      await tapAndSettle(tester, find.text('Save 4 changes'));
      expect(api.writes.map((w) => (w.method, w.path)), [
        for (var i = 0; i < 4; i++) ('POST', 'attendance'),
      ]);
      expect(find.text('No changes to save'), findsOneWidget);
      expect(find.text('Saved: 4'), findsOneWidget);
    });

    testWidgets('targets are at least 48 px on a narrow phone', (tester) async {
      await openStaff(
        tester,
        FakeStaff(),
        path: path,
        size: const Size(320, 3000),
      );
      final size = tester.getSize(_status('e1', 'ABSENT'));
      expect(size.width, greaterThanOrEqualTo(48));
      expect(size.height, greaterThanOrEqualTo(48));
    });

    testWidgets('a failed row stays marked and is tried again', (tester) async {
      final api = await openStaff(
        tester,
        FakeStaff()..failing.add('POST attendance'),
        path: path,
      );
      await tapAndSettle(tester, _status('e2', 'LATE'));
      await tapAndSettle(tester, _status('e3', 'ABSENT'));
      await tapAndSettle(tester, find.text('Save 2 changes'));
      expect(
        find.text('Not saved. Press save to try again.'),
        findsNWidgets(2),
      );
      expect(find.text('Save 2 changes'), findsOneWidget);

      api.failing.clear();
      await tapAndSettle(tester, find.text('Save 2 changes'));
      expect(find.text('Saved: 2'), findsOneWidget);
      expect(find.text('No changes to save'), findsOneWidget);
    });

    testWidgets('only the row that failed stays unsaved', (tester) async {
      final api = await openStaff(
        tester,
        FakeStaff()..failing.add('PUT attendance'),
        path: path,
      );
      await tapAndSettle(tester, _status('e2', 'LATE'));
      await tapAndSettle(tester, _status('e5', 'ABSENT'));
      await tapAndSettle(tester, find.text('Save 2 changes'));
      expect(find.text('Not saved. Press save to try again.'), findsOneWidget);
      expect(find.textContaining('Not saved: 1'), findsOneWidget);
      expect(find.text('Save 1 change'), findsOneWidget);

      api
        ..failing.clear()
        ..requests.clear();
      await tapAndSettle(tester, find.text('Save 1 change'));
      expect(api.writes.single.path, 'attendance/a4');
      expect(find.text('No changes to save'), findsOneWidget);
    });

    testWidgets('warns before back or a tab drops unsaved marks', (
      tester,
    ) async {
      await openStaff(tester, FakeStaff());
      await tapAndSettle(tester, find.text('Finish attendance'));
      await tapAndSettle(tester, _status('e2', 'LATE'));

      await tapAndSettle(tester, find.byType(BackButtonIcon));
      expect(find.text('Leave without saving?'), findsOneWidget);
      await tapAndSettle(tester, find.text('Stay'));
      expect(find.text('Save 1 change'), findsOneWidget);

      await tester.binding.handlePopRoute();
      await settle(tester);
      expect(find.text('Leave without saving?'), findsOneWidget);
      await tapAndSettle(tester, find.text('Stay'));

      await tapAndSettle(tester, find.bySemanticsLabel('Home').last);
      expect(find.text('Leave without saving?'), findsOneWidget);
      await tapAndSettle(tester, find.text('Discard'));
      expect(find.text('Waiting for you'), findsOneWidget);
    });

    testWidgets('a date without a session is explained', (tester) async {
      await openStaff(
        tester,
        FakeStaff(),
        path: '/attendance/roster?circleId=c2',
      );
      expect(find.textContaining('does not usually meet'), findsOneWidget);
    });

    testWidgets('a family excuse is shown and confirmed', (tester) async {
      final api = await openStaff(tester, FakeStaff(), path: path);
      expect(find.text('The family sent an excuse'), findsOneWidget);
      await tapAndSettle(tester, find.text('Confirm excuse'));
      expect(api.writes.single.path, 'attendance/a4');
      expect(api.writes.single.body, {'status': 'EXCUSED'});
    });
  });

  group('student detail', () {
    testWidgets('shows the student and awards with the treasure', (
      tester,
    ) async {
      await openStaff(tester, FakeStaff(), path: '/students/s1');
      expect(find.text('Latest recitations'), findsOneWidget);
      expect(find.text('Waiting for a grade'), findsNWidgets(2));
      expect(find.text('Unknown status'), findsNothing);
      expect(find.text('Beautiful recitation'), findsOneWidget);
      await tapAndSettle(tester, find.text('Give an award'));
      expect(find.text('Award achievement'), findsWidgets);
      expect(tester.takeException(), isNull);
    });
  });

  group('lists', () {
    testWidgets('staff search and filter at the bottom', (tester) async {
      await openStaff(tester, FakeStaff(), path: '/dashboard');
      expect(find.text('Yusuf Rahman'), findsOneWidget);
      await tapAndSettle(
        tester,
        find.widgetWithText(ChoiceChip, 'Waiting for a grade'),
      );
      expect(find.text('Maximilian-Ibrahim von Hohenberg'), findsNothing);
      await tester.enterText(find.byType(TextField), 'yusuf');
      await settle(tester);
      expect(find.text('Yusuf Rahman'), findsOneWidget);
      expect(find.text('عبد الرحمن الحسيني'), findsNothing);
    });

    for (final role in ['TEACHER', 'MOSQUE_ADMIN', 'STUDENT', 'PARENT']) {
      for (final path in ['/attendance', '/dashboard', '/messages']) {
        testWidgets('$role opens $path without a refusal', (tester) async {
          final api = await openStaff(
            tester,
            FakeStaff(role: role),
            path: path,
          );
          expect(find.text('Could not load'), findsNothing);
          expect(find.text('Forbidden'), findsNothing);
          expect(api.requests.where((r) => r.path == 'attendance'), [
            if (path == '/attendance' &&
                (role == 'TEACHER' || role == 'MOSQUE_ADMIN'))
              anything,
          ]);
          expect(tester.takeException(), isNull);
        });
      }
    }

    testWidgets('an excuse is offered for absences only', (tester) async {
      await openStaff(
        tester,
        FakeStaff(role: 'STUDENT'),
        path: '/attendance/a3',
      );
      expect(find.textContaining('xcuse'), findsNothing);
      await goTo(tester, '/attendance');
      await goTo(tester, '/attendance/a1');
      expect(find.textContaining('xcuse'), findsWidgets);
    });
  });
}
