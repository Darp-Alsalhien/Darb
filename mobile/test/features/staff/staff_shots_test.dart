import 'package:darb_mobile/app/di.dart';
import 'package:darb_mobile/l10n/app_localizations.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import 'fake_staff.dart';
import 'open_staff.dart';

/// The staff screens in every language, width and theme. An overflow fails the
/// test; PNGs are written when DARB_SHOTS names a folder.
const _variants = [
  (name: 'en-390-light', locale: 'en', width: 390.0, scale: 1.0, dark: false),
  (name: 'ar-390-dark', locale: 'ar', width: 390.0, scale: 1.0, dark: true),
  (name: 'de-320-light', locale: 'de', width: 320.0, scale: 1.0, dark: false),
  (name: 'ar-320-x16', locale: 'ar', width: 320.0, scale: 1.6, dark: false),
  (name: 'de-320-x16-dark', locale: 'de', width: 320.0, scale: 1.6, dark: true),
];

typedef _Screen = ({
  String name,
  String role,
  String path,
  double height,
  String? failing,
  Future<void> Function(WidgetTester tester, AppLocalizations l10n)? act,
});

_Screen _screen(
  String name,
  String path, {
  String role = 'TEACHER',
  double height = 844,
  String? failing,
  Future<void> Function(WidgetTester tester, AppLocalizations l10n)? act,
}) => (
  name: name,
  role: role,
  path: path,
  height: height,
  failing: failing,
  act: act,
);

const _roster = '/attendance/roster?circleId=c1';

Future<void> _change(WidgetTester tester) async {
  for (final (e, status) in [('e1', 'PRESENT'), ('e2', 'LATE')]) {
    await tapAndSettle(
      tester,
      find.byKey(ValueKey('roster-status-$e-$status')),
    );
  }
}

/// The fifth row is below the fold, and with large text not built yet.
Future<void> _markFamilyExcused(WidgetTester tester) async {
  final mark = find.byKey(const ValueKey('roster-status-e5-LATE'));
  await tester.scrollUntilVisible(
    mark,
    200,
    scrollable: find
        .byWidgetPredicate(
          (w) => w is Scrollable && w.axisDirection == AxisDirection.down,
        )
        .first,
  );
  await tapAndSettle(tester, mark);
}

final _screens = <_Screen>[
  _screen('teacher_home', '/home', height: 2600),
  _screen('admin_home', '/home', role: 'MOSQUE_ADMIN', height: 2400),
  _screen('super_home', '/home', role: 'SUPER_ADMIN', height: 2400),
  _screen('teacher_done', '/home', height: 1400),
  _screen('admin_done', '/home', role: 'MOSQUE_ADMIN', height: 1700),
  _screen('roster_clean', _roster),
  _screen('roster_whole', _roster, height: 2600, act: (t, l) => _change(t)),
  _screen('roster_changed', _roster, act: (t, l) => _change(t)),
  _screen(
    'roster_failed',
    _roster,
    failing: 'POST attendance',
    act: (t, l) async {
      await _change(t);
      await tapAndSettle(t, find.text(l.staffSaveCount(2)));
    },
  ),
  _screen(
    'audit_empty',
    _roster,
    role: 'SUPER_ADMIN',
    act: (t, l) async {
      await _markFamilyExcused(t);
      await tapAndSettle(t, find.text(l.staffSaveCount(1)));
    },
  ),
  _screen(
    'audit_short',
    _roster,
    role: 'SUPER_ADMIN',
    act: (t, l) async {
      await _markFamilyExcused(t);
      await tapAndSettle(t, find.text(l.staffSaveCount(1)));
      await t.enterText(
        find.descendant(
          of: find.byType(AlertDialog),
          matching: find.byType(TextField),
        ),
        l.localeName == 'ar' ? 'خطأ' : 'Typo',
      );
      await tapAndSettle(t, find.text(l.auditReasonSubmit));
    },
  ),
  _screen('student_detail', '/students/s1', height: 2800),
  _screen('award', '/achievements/new?studentId=s1&mosqueId=m1', height: 900),
  _screen('list_progress', '/dashboard'),
  _screen('list_attendance', '/attendance'),
];

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  setUpAll(loadFonts);
  tearDown(() async => getIt.reset(dispose: false));

  for (final v in _variants) {
    for (final s in _screens) {
      testWidgets('${s.name} ${v.name}', (tester) async {
        final api = FakeStaff(role: s.role);
        if (s.failing != null) api.failing.add(s.failing!);
        api.allRecorded = s.name.endsWith('_done');
        await openStaff(
          tester,
          api,
          path: s.path,
          locale: v.locale,
          size: Size(v.width, s.height),
          textScale: v.scale,
          dark: v.dark,
        );
        await s.act?.call(tester, lookupAppLocalizations(Locale(v.locale)));
        // Treasures are painted two per frame.
        await settle(tester);
        expect(tester.takeException(), isNull);
        await save(tester, '${s.name}-${v.name}');
      });
    }
  }
}
