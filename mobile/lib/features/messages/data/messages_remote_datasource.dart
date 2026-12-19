import 'package:dio/dio.dart';

import '../../../core/network/api_client.dart';
import '../../../core/network/api_json.dart';

final class MessagesRemoteDatasource {
  MessagesRemoteDatasource(this._client);

  final ApiClient _client;

  Future<List<Map<String, dynamic>>> circleThread(String circleId) async {
    return _getAllMaps('/api/v1/messages/circle/$circleId');
  }

  Future<Map<String, dynamic>> send({
    required String senderId,
    required String receiverId,
    required String circleId,
    required String content,
  }) async {
    try {
      final response = await _client.dio.post<Map<String, dynamic>>(
        '/api/v1/messages',
        data: {
          'senderId': senderId,
          'receiverId': receiverId,
          'circleId': circleId,
          'content': content,
        },
      );
      return parseMap(response.data);
    } on DioException catch (e) {
      throw mapDioFailure(e);
    }
  }

  Future<List<Map<String, dynamic>>> mine() async {
    return _getAllMaps('/api/v1/messages/mine');
  }

  Future<List<Map<String, dynamic>>> _getAllMaps(String path) async {
    try {
      const size = 100;
      final all = <Map<String, dynamic>>[];
      var page = 0;
      while (page < 50) {
        final response = await _client.dio.get<Map<String, dynamic>>(
          path,
          queryParameters: {'page': page, 'size': size},
        );
        final items = parseMapList(response.data);
        all.addAll(items);
        if (pageIsLast(response.data, itemCount: items.length, size: size)) {
          break;
        }
        page++;
      }
      return all;
    } on DioException catch (e) {
      throw mapDioFailure(e);
    }
  }

  Future<void> markRead(String id) async {
    try {
      final response = await _client.dio.put<Map<String, dynamic>>(
        '/api/v1/messages/$id/read',
      );
      ensureSuccess(response.data);
    } on DioException catch (e) {
      throw mapDioFailure(e);
    }
  }
}
