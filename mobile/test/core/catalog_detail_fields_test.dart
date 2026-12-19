import 'package:darb_mobile/core/l10n/catalog_detail_fields.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('hides resource UUID fields but keeps nationalId visible', () {
    expect(hideCatalogDetailField('id', 'abc'), isTrue);
    expect(hideCatalogDetailField('studentId', 'abc'), isTrue);
    expect(
      hideCatalogDetailField(
        'nationalId',
        '1234567890',
      ),
      isFalse,
    );
  });

  test('hides UUID-looking values even when the key is not an id field', () {
    expect(
      hideCatalogDetailField(
        'recordedBy',
        '11111111-1111-1111-1111-111111111111',
      ),
      isTrue,
    );
  });
}
