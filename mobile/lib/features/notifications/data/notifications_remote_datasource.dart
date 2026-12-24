import 'package:dio/dio.dart';

import '../../../core/network/api_client.dart';
import '../../../core/network/api_json.dart';

final class NotificationsRemoteDatasource {
  NotificationsRemoteDatasource(this._client);

  final ApiClient _client;

  Future<void> markRead(String id) async {
    try {
      final response = await _client.dio.put<Map<String, dynamic>>(
        '/api/v1/notifications/$id/read',
      );
      ensureSuccess(response.data);
    } on DioException catch (e) {
      throw mapDioFailure(e);
    }
  }

  Future<void> send({
    required String mosqueId,
    required String recipientUserId,
    required String senderUserId,
    required String title,
    required String body,
  }) async {
    try {
      final response = await _client.dio.post<Map<String, dynamic>>(
        '/api/v1/notifications',
        data: {
          'mosqueId': mosqueId,
          'recipientUserId': recipientUserId,
          'senderUserId': senderUserId,
          'title': title,
          'body': body,
          'channel': 'IN_APP',
          'status': 'SENT',
        },
      );
      ensureSuccess(response.data);
    } on DioException catch (e) {
      throw mapDioFailure(e);
    }
  }
}
