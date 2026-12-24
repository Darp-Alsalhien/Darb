import 'package:darb_mobile/app/app.dart';
import 'package:darb_mobile/app/di.dart';
import 'package:darb_mobile/core/network/api_client.dart';
import 'package:darb_mobile/core/ui/darb_mark.dart';
import 'package:darb_mobile/features/auth/presentation/widgets/lantern_sky_background.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../visual/fake_api.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  Future<void> pumpLogin(WidgetTester tester) async {
    FlutterSecureStorage.setMockInitialValues({'darb.locale': 'en'});
    await configureDependencies();
    getIt<ApiClient>().dio.httpClientAdapter = FakeApi(role: '');
    await tester.pumpWidget(const DarbApp());
    for (var i = 0; i < 24; i++) {
      await tester.pump(const Duration(milliseconds: 100));
    }
  }

  tearDown(() async {
    await getIt.reset(dispose: false);
  });

  testWidgets('login announces Darb exactly once', (tester) async {
    final handle = tester.ensureSemantics();
    await pumpLogin(tester);

    expect(find.text('Darb'), findsOneWidget);

    expect(find.bySemanticsLabel('Darb'), findsOneWidget);

    final labels = <String>[];
    void collect(PipelineOwner owner) {
      final root = owner.semanticsOwner?.rootSemanticsNode;
      if (root != null) {
        void walk(SemanticsNode node) {
          final label = node.label.trim();
          if (label.isNotEmpty) labels.add(label);
          node.visitChildren((child) {
            walk(child);
            return true;
          });
        }

        walk(root);
      }
      owner.visitChildren(collect);
    }

    collect(tester.binding.rootPipelineOwner);
    final darbNodes = labels.where((label) => label == 'Darb').toList();
    expect(
      darbNodes,
      hasLength(1),
      reason: 'Darb must be announced once. Labels: $labels',
    );
    handle.dispose();
  });

  testWidgets('login glow is centred on the mark', (tester) async {
    await pumpLogin(tester);

    final glow = tester.getRect(find.byKey(const Key('login-emblem-glow')));
    final mark = tester.getRect(find.byType(DarbMark));
    expect(find.byType(LanternGlow), findsOneWidget);
    expect(glow.center.dx, closeTo(mark.center.dx, 0.5));
    expect(glow.center.dy, closeTo(mark.center.dy, 0.5));
  });
}
