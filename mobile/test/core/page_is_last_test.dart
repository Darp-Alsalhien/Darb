import 'package:darb_mobile/core/network/api_json.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('unpaged list payloads are treated as the last page', () {
    final raw = {
      'success': true,
      'message': 'ok',
      'data': List.generate(100, (i) => {'id': 'row-$i'}),
    };

    expect(
      pageIsLast(raw, itemCount: 100, size: 100),
      isTrue,
    );
  });

  test('paged payloads still honor the last flag', () {
    final raw = {
      'success': true,
      'message': 'ok',
      'data': {
        'content': List.generate(100, (i) => {'id': 'row-$i'}),
        'last': false,
      },
    };

    expect(
      pageIsLast(raw, itemCount: 100, size: 100),
      isFalse,
    );
  });
}
