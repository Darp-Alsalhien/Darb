import 'package:darb_mobile/app/theme/app_theme.dart';
import 'package:darb_mobile/app/theme/app_theme_id.dart';
import 'package:darb_mobile/core/ui/darb_avatar.dart';
import 'package:darb_mobile/core/ui/darb_fields.dart';
import 'package:darb_mobile/core/ui/darb_list.dart';
import 'package:darb_mobile/core/ui/darb_status.dart';
import 'package:darb_mobile/core/ui/entity_picker_field.dart';
import 'package:darb_mobile/features/auth/domain/entities/auth_session.dart';
import 'package:darb_mobile/features/auth/domain/repositories/auth_repository.dart';
import 'package:darb_mobile/features/auth/presentation/session/auth_session_cubit.dart';
import 'package:darb_mobile/features/lookups/domain/entities/lookup_option.dart';
import 'package:darb_mobile/features/shell/presentation/app_shell.dart';
import 'package:darb_mobile/l10n/app_localizations.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:mocktail/mocktail.dart';

class _MockAuthRepository extends Mock implements AuthRepository {}

Widget _app({required Widget home}) {
  return MaterialApp(
    theme: AppTheme.build(AppThemeId.sanctuaryDay),
    localizationsDelegates: AppLocalizations.localizationsDelegates,
    supportedLocales: AppLocalizations.supportedLocales,
    home: Scaffold(body: home),
  );
}

List<SemanticsNode> _nodes(WidgetTester tester) {
  final roots = <SemanticsNode>[];
  void collect(PipelineOwner owner) {
    final root = owner.semanticsOwner?.rootSemanticsNode;
    if (root != null) roots.add(root);
    owner.visitChildren(collect);
  }

  collect(tester.binding.rootPipelineOwner);
  final out = <SemanticsNode>[];
  void walk(SemanticsNode node) {
    out.add(node);
    node.visitChildren((child) {
      walk(child);
      return true;
    });
  }

  for (final root in roots) {
    walk(root);
  }
  return out;
}

int _occurrences(String haystack, String needle) {
  if (needle.isEmpty) return 0;
  var count = 0;
  var start = 0;
  while (true) {
    final index = haystack.indexOf(needle, start);
    if (index < 0) return count;
    count++;
    start = index + needle.length;
  }
}

void _expectOnce(WidgetTester tester, String text) {
  final hits = _nodes(tester)
      .map((node) => '${node.label} ${node.value} ${node.hint}')
      .where((blob) => blob.contains(text))
      .toList();
  expect(hits, hasLength(1), reason: 'expected "$text" in exactly one node');
  expect(_occurrences(hits.single, text), 1);
}

void main() {
  testWidgets('DarbTile announces title and subtitle once', (tester) async {
    final handle = tester.ensureSemantics();
    await tester.pumpWidget(
      _app(
        home: DarbTile(
          leading: const DarbAvatar(name: 'Amina Yusuf'),
          title: 'Amina Yusuf',
          subtitle: 'Hifz circle',
          trailing: const StatusPill(
            label: 'Present',
            tone: StatusTone.success,
          ),
          onTap: () {},
        ),
      ),
    );

    _expectOnce(tester, 'Amina Yusuf');
    _expectOnce(tester, 'Hifz circle');
    _expectOnce(tester, 'Present');
    handle.dispose();
  });

  testWidgets('static DarbTile is plain text, not a disabled control',
      (tester) async {
    final handle = tester.ensureSemantics();
    await tester.pumpWidget(
      _app(
        home: const DarbTile(
          title: 'Mosque name',
          subtitle: 'Al Noor',
        ),
      ),
    );

    final node = tester.getSemantics(find.text('Mosque name'));
    final data = node.getSemanticsData();
    expect(data.flagsCollection.isButton, isFalse);
    expect(data.flagsCollection.isEnabled.toBoolOrNull(), isNot(false));
    handle.dispose();
  });

  testWidgets('DarbTile switch stays separately reachable', (tester) async {
    final handle = tester.ensureSemantics();
    var enabled = false;
    await tester.pumpWidget(
      _app(
        home: DarbTile(
          title: 'Reminders',
          trailing: Switch(
            value: enabled,
            onChanged: (value) => enabled = value,
          ),
        ),
      ),
    );

    _expectOnce(tester, 'Reminders');
    final switchNode = tester.getSemantics(find.byType(Switch));
    expect(switchNode.getSemanticsData().hasAction(SemanticsAction.tap), isTrue);
    handle.dispose();
  });

  testWidgets('StatusPill label is announced once', (tester) async {
    final handle = tester.ensureSemantics();
    await tester.pumpWidget(
      _app(
        home: const StatusPill(label: 'Late', tone: StatusTone.warning),
      ),
    );
    _expectOnce(tester, 'Late');
    handle.dispose();
  });

  testWidgets('DarbChoiceField chip labels are announced once', (tester) async {
    final handle = tester.ensureSemantics();
    await tester.pumpWidget(
      _app(
        home: DarbChoiceField<String>(
          label: 'Status',
          values: const ['PRESENT', 'LATE'],
          labelOf: (value) => value == 'PRESENT' ? 'Present' : 'Late',
          selected: 'PRESENT',
          onChanged: (_) {},
        ),
      ),
    );
    _expectOnce(tester, 'Present');
    _expectOnce(tester, 'Late');
    handle.dispose();
  });

  testWidgets('picker fields expose button, label, value and error',
      (tester) async {
    final handle = tester.ensureSemantics();
    final date = TextEditingController(text: '2026-12-24');
    final time = TextEditingController(text: '16:30');
    addTearDown(date.dispose);
    addTearDown(time.dispose);
    final formKey = GlobalKey<FormState>();
    await tester.pumpWidget(
      _app(
        home: Form(
          key: formKey,
          child: Column(
            children: [
              DarbDateField(
                controller: date,
                label: 'Session date',
              ),
              DarbTimeField(
                controller: time,
                label: 'Start time',
              ),
            ],
          ),
        ),
      ),
    );

    final node = tester.getSemantics(find.bySemanticsLabel('Session date'));
    final data = node.getSemanticsData();
    expect(data.flagsCollection.isButton, isTrue);
    expect(node.label, 'Session date');
    expect(node.value, isNotEmpty);
    expect(_occurrences('${node.label} ${node.value}', 'Session date'), 1);

    final timeNode = tester.getSemantics(find.bySemanticsLabel('Start time'));
    expect(timeNode.getSemanticsData().flagsCollection.isButton, isTrue);
    expect(timeNode.label, 'Start time');
    expect(timeNode.value, contains('16:30'));

    date.text = 'not-a-date';
    expect(formKey.currentState!.validate(), isFalse);
    await tester.pump();
    final invalid = tester.getSemantics(find.bySemanticsLabel('Session date'));
    expect(
      invalid.getSemanticsData().validationResult,
      SemanticsValidationResult.invalid,
    );
    handle.dispose();
  });

  testWidgets('EntityPickerField exposes button label and value',
      (tester) async {
    final handle = tester.ensureSemantics();
    await tester.pumpWidget(
      _app(
        home: EntityPickerField(
          label: 'Student',
          options: const [
            LookupOption(id: '1', label: 'Amina', subtitle: 'ACTIVE'),
          ],
          value: '1',
          onChanged: (_) {},
        ),
      ),
    );
    final node = tester.getSemantics(find.bySemanticsLabel('Student'));
    expect(node.getSemanticsData().flagsCollection.isButton, isTrue);
    expect(node.label, 'Student');
    expect(node.value, contains('Amina'));
    handle.dispose();
  });

  testWidgets('tab bar labels are announced once', (tester) async {
    final handle = tester.ensureSemantics();
    final repository = _MockAuthRepository();
    final cubit = AuthSessionCubit(repository)
      ..onLoggedIn(
        const AuthSession(
          accessToken: 'a',
          refreshToken: 'r',
          tokenType: 'Bearer',
          expiresIn: 900,
          userId: 'u1',
          fullName: 'Ahmed',
          role: 'TEACHER',
          email: 'a@darb.app',
        ),
      );
    addTearDown(cubit.close);

    final router = GoRouter(
      initialLocation: '/home',
      routes: [
        ShellRoute(
          builder: (context, state, child) => BlocProvider.value(
            value: cubit,
            child: AppShell(child: child),
          ),
          routes: [
            GoRoute(
              path: '/home',
              builder: (context, state) => const SizedBox.shrink(),
            ),
            GoRoute(
              path: '/circles',
              builder: (context, state) => const SizedBox.shrink(),
            ),
            GoRoute(
              path: '/attendance',
              builder: (context, state) => const SizedBox.shrink(),
            ),
            GoRoute(
              path: '/dashboard',
              builder: (context, state) => const SizedBox.shrink(),
            ),
            GoRoute(
              path: '/more',
              builder: (context, state) => const SizedBox.shrink(),
            ),
          ],
        ),
      ],
    );
    addTearDown(router.dispose);

    await tester.pumpWidget(
      MaterialApp.router(
        theme: AppTheme.build(AppThemeId.sanctuaryDay),
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        routerConfig: router,
      ),
    );
    await tester.pumpAndSettle();

    _expectOnce(tester, 'Home');
    _expectOnce(tester, 'More');
    handle.dispose();
  });
}
