import 'package:darb_mobile/app/di.dart';
import 'package:darb_mobile/app/theme/app_theme.dart';
import 'package:darb_mobile/app/theme/app_theme_id.dart';
import 'package:darb_mobile/core/network/api_client.dart';
import 'package:darb_mobile/core/ui/darb_app_bar.dart';
import 'package:darb_mobile/features/attendance/presentation/roster/roster_circle_picker.dart';
import 'package:darb_mobile/features/auth/presentation/session/auth_session_cubit.dart';
import 'package:darb_mobile/features/join/presentation/join_page.dart';
import 'package:darb_mobile/features/lookups/domain/entities/lookup_option.dart';
import 'package:darb_mobile/features/payments/presentation/payment_form_page.dart';
import 'package:darb_mobile/features/workspace/presentation/mosque_context_cubit.dart';
import 'package:darb_mobile/features/workspace/presentation/workspace_cubit.dart';
import 'package:darb_mobile/l10n/app_localizations.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import '../visual/fake_api.dart';

Future<void> _pump(
  WidgetTester tester, {
  required Widget home,
  AppThemeId themeId = AppThemeId.sanctuaryDay,
  Locale locale = const Locale('en'),
  double width = 430,
  double height = 800,
  double textScale = 1.0,
  bool wrapInScaffold = true,
}) async {
  tester.view
    ..devicePixelRatio = 1
    ..physicalSize = Size(width, height);
  tester.platformDispatcher.textScaleFactorTestValue = textScale;
  addTearDown(tester.view.reset);
  addTearDown(tester.platformDispatcher.clearAllTestValues);

  await tester.pumpWidget(
    MaterialApp(
      locale: locale,
      theme: AppTheme.build(themeId, locale: locale),
      localizationsDelegates: AppLocalizations.localizationsDelegates,
      supportedLocales: AppLocalizations.supportedLocales,
      home: wrapInScaffold ? Scaffold(body: home) : home,
    ),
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

Future<void> _settle(WidgetTester tester) async {
  for (var i = 0; i < 24; i++) {
    await tester.pump(const Duration(milliseconds: 100));
  }
}

void _seedStorage() {
  FlutterSecureStorage.setMockInitialValues({
    'darb.locale': 'en',
    'darb.access_token': 'a',
    'darb.refresh_token': 'r',
  });
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  tearDown(() async {
    await getIt.reset(dispose: false);
  });

  testWidgets('RosterCirclePicker renders an outlined circle control', (
    tester,
  ) async {
    final handle = tester.ensureSemantics();
    const options = [
      LookupOption(id: 'c1', label: 'Al-Fajr circle'),
      LookupOption(id: 'c2', label: 'Evening circle'),
    ];
    LookupOption? picked;

    await _pump(
      tester,
      home: RosterCirclePicker(
        options: options,
        value: 'c1',
        onChanged: (option) => picked = option,
      ),
    );

    final decoratorFinder = find.descendant(
      of: find.byType(RosterCirclePicker),
      matching: find.byType(InputDecorator),
    );
    expect(decoratorFinder, findsOneWidget);
    final decorator = tester.widget<InputDecorator>(decoratorFinder);
    expect(decorator.decoration.labelText, 'Circle');

    final node = tester.getSemantics(find.byType(RosterCirclePicker));
    expect(node.label, 'Circle');
    expect(node.value, 'Al-Fajr circle');
    expect(node.getSemanticsData().flagsCollection.isButton, isTrue);
    _expectOnce(tester, 'Circle');
    _expectOnce(tester, 'Al-Fajr circle');

    await tester.tap(find.byType(RosterCirclePicker));
    await tester.pumpAndSettle();
    expect(find.text('Evening circle'), findsOneWidget);
    await tester.tap(find.text('Evening circle'));
    await tester.pumpAndSettle();

    expect(picked?.id, 'c2');
    handle.dispose();
  });

  testWidgets('Join page extends its sky behind a transparent DarbAppBar', (
    tester,
  ) async {
    _seedStorage();
    await configureDependencies();
    getIt<ApiClient>().dio.httpClientAdapter = FakeApi(role: 'NEW');

    await _pump(
      tester,
      width: 320,
      height: 568,
      textScale: 1.3,
      wrapInScaffold: false,
      home: BlocProvider.value(
        value: getIt<AuthSessionCubit>(),
        child: const JoinPage(),
      ),
    );
    await tester.pumpAndSettle();

    final page = find.byType(JoinPage);
    final scaffoldFinder = find.descendant(
      of: page,
      matching: find.byType(Scaffold),
    );
    expect(scaffoldFinder, findsOneWidget);
    final scaffold = tester.widget<Scaffold>(scaffoldFinder);
    expect(scaffold.extendBodyBehindAppBar, isTrue);
    expect(scaffold.appBar, isA<DarbAppBar>());

    final subtitle = find.descendant(
      of: page,
      matching: find.text('Enter your invite code'),
    );
    expect(subtitle, findsOneWidget);
    final appBarBottom = tester
        .getRect(
          find.descendant(
            of: scaffoldFinder,
            matching: find.byType(DarbAppBar),
          ),
        )
        .bottom;
    expect(tester.getRect(subtitle).top, greaterThanOrEqualTo(appBarBottom));
  });

  testWidgets(
    'Payment form amount field is an underline field with one label',
    (tester) async {
      _seedStorage();
      await configureDependencies();
      getIt<ApiClient>().dio.httpClientAdapter = FakeApi(role: 'MOSQUE_ADMIN');
      final handle = tester.ensureSemantics();

      await _pump(
        tester,
        wrapInScaffold: false,
        home: MultiBlocProvider(
          providers: [
            BlocProvider.value(value: getIt<WorkspaceCubit>()),
            BlocProvider.value(value: getIt<MosqueContextCubit>()),
          ],
          child: const PaymentFormPage(),
        ),
      );
      await _settle(tester);

      final amountFinder = find.byWidgetPredicate(
        (widget) => widget is TextField && widget.decoration?.hintText == '0',
      );
      expect(amountFinder, findsOneWidget);
      final amount = tester.widget<TextField>(amountFinder);
      expect(amount.decoration!.filled, isFalse);
      expect(amount.decoration!.enabledBorder, isA<UnderlineInputBorder>());
      expect(amount.decoration!.focusedBorder, isA<UnderlineInputBorder>());
      expect(amount.decoration!.border, isA<UnderlineInputBorder>());
      _expectOnce(tester, 'Amount');
      handle.dispose();
    },
  );
}
