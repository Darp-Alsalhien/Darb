import 'package:darb_mobile/core/error/failure.dart';
import 'package:darb_mobile/core/network/all_pages.dart';
import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';

/// A fake server: serves [rows] in pages of the requested size, sorted as given.
Dio _fakeServer(
  List<Map<String, dynamic>> rows,
  List<Map<String, dynamic>> requested, {
  bool neverLast = false,
  bool duplicateFirst = false,
}) {
  final dio = Dio(BaseOptions(baseUrl: 'http://test.invalid'));
  dio.interceptors.add(
    InterceptorsWrapper(
      onRequest: (options, handler) {
        requested.add(Map<String, dynamic>.from(options.queryParameters));
        final page = options.queryParameters['page'] as int;
        final size = options.queryParameters['size'] as int;
        // With duplicateFirst, every page after the first starts one row early, so one row
        // comes back twice and no row is lost.
        final offset = duplicateFirst && page > 0 ? page * size - 1 : page * size;
        final content = rows.skip(offset).take(size).toList();
        final last = !neverLast && offset + size >= rows.length;
        handler.resolve(
          Response<Map<String, dynamic>>(
            requestOptions: options,
            data: {
              'success': true,
              'message': 'ok',
              'data': {
                'content': content,
                'pageNumber': page,
                'pageSize': size,
                'totalElements': rows.length,
                'totalPages': (rows.length / size).ceil(),
                'last': last,
              },
            },
          ),
        );
      },
    ),
  );
  return dio;
}

void main() {
  final rows = [for (var i = 0; i < 7; i++) {'id': 'row-$i', 'n': i}];

  test('reads every page once and returns all rows in order', () async {
    final requested = <Map<String, dynamic>>[];
    final result = await fetchAllPageMaps(
      _fakeServer(rows, requested),
      '/api/v1/test',
      size: 3,
    );
    expect(result.map((r) => r['id']).toList(), rows.map((r) => r['id']).toList());
    expect(requested, hasLength(3), reason: 'pages of 3 for 7 rows');
  });

  test('id is the last sort key and the caller sort comes first', () async {
    final requested = <Map<String, dynamic>>[];
    await fetchAllPageMaps(
      _fakeServer(rows, requested),
      '/api/v1/test',
      size: 3,
      query: const {'sort': 'sessionDate,desc'},
    );
    expect(requested.first['sort'], ['sessionDate,desc', 'id,asc']);
  });

  test('a row that comes twice is kept once', () async {
    final requested = <Map<String, dynamic>>[];
    final result = await fetchAllPageMaps(
      _fakeServer(rows, requested, duplicateFirst: true),
      '/api/v1/test',
      size: 3,
    );
    expect(result, hasLength(7));
    expect(result.map((r) => r['id']).toSet(), hasLength(7));
  });

  test('throws instead of returning a partial list when the list never ends', () async {
    final requested = <Map<String, dynamic>>[];
    await expectLater(
      fetchAllPageMaps(
        _fakeServer(rows, requested, neverLast: true),
        '/api/v1/test',
        size: 7,
      ),
      throwsA(isA<ServerFailure>()),
    );
  });
}
