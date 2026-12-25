import 'package:darb_mobile/app/app.dart';
import 'package:darb_mobile/app/di.dart';
import 'package:darb_mobile/core/network/api_client.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:intl/intl.dart';

import '../../visual/fake_api.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  tearDown(() async {
    DateFormat.useNativeDigitsByDefaultFor('ar', true);
    await getIt.reset(dispose: false);
  });

  testWidgets('DarbApp formats Arabic dates with Western digits', (
    tester,
  ) async {
    FlutterSecureStorage.setMockInitialValues({'darb.locale': 'ar'});
    await configureDependencies();
    getIt<ApiClient>().dio.httpClientAdapter = FakeApi(role: '');
    await tester.pumpWidget(const DarbApp());
    for (var i = 0; i < 24; i++) {
      await tester.pump(const Duration(milliseconds: 100));
    }

    expect(DateFormat.shouldUseNativeDigitsByDefaultFor('ar'), isFalse);
    final formatted = DateFormat.yMMMd('ar').format(DateTime(2026, 12, 20));
    expect(
      RegExp(r'[\u0660-\u0669]').hasMatch(formatted),
      isFalse,
      reason: formatted,
    );
  });
}
