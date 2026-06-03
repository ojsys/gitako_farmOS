import 'package:dio/dio.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'api_client.dart';

/// Server-side notifications (M8): the in-app feed + daily-digest preference.
/// Delivery is in-app (polled by this client) plus SMS for critical alerts —
/// there is no push service. Notifications are server-owned operational records,
/// so they live on the API rather than in the offline sync set.
class NotificationDto {
  NotificationDto({
    required this.id,
    required this.type,
    required this.title,
    required this.body,
    required this.isRead,
    required this.createdAt,
    this.data = const {},
  });

  final String id;
  final String type;
  final String title;
  final String body;
  final bool isRead;
  final String createdAt;
  final Map<String, dynamic> data;

  factory NotificationDto.fromJson(Map<String, dynamic> j) => NotificationDto(
        id: j['id'] as String,
        type: j['type'] as String? ?? 'custom',
        title: j['title'] as String? ?? '',
        body: j['body'] as String? ?? '',
        isRead: j['is_read'] as bool? ?? false,
        createdAt: j['created_at'] as String? ?? DateTime.now().toIso8601String(),
        data: (j['data'] as Map?)?.cast<String, dynamic>() ?? const {},
      );
}

class NotificationsApi {
  NotificationsApi(this._dio);

  final Dio _dio;

  Future<List<NotificationDto>> list({bool unreadOnly = false}) async {
    final resp = await _dio.get(
      '/api/notifications/',
      queryParameters: unreadOnly ? {'unread': 'true'} : null,
    );
    final data = resp.data;
    final rows = (data is Map && data.containsKey('results')) ? data['results'] : data;
    return [
      for (final raw in (rows as List).cast<Map<String, dynamic>>())
        NotificationDto.fromJson(raw),
    ];
  }

  Future<int> unreadCount() async {
    final resp = await _dio.get('/api/notifications/unread-count/');
    return (resp.data as Map)['unread'] as int? ?? 0;
  }

  Future<void> markAllRead() => _dio.post('/api/notifications/mark-all-read/');

  Future<void> markRead(String id) => _dio.post('/api/notifications/$id/read/');

  Future<Map<String, dynamic>> getDigestPreference() async {
    final resp = await _dio.get('/api/notifications/digest-preference');
    return (resp.data as Map).cast<String, dynamic>();
  }

  Future<void> setDigestPreference({bool? enabled, int? sendHour}) => _dio.patch(
        '/api/notifications/digest-preference',
        data: {
          if (enabled != null) 'enabled': enabled,
          if (sendHour != null) 'send_hour': sendHour,
        },
      );
}

final notificationsApiProvider =
    Provider<NotificationsApi>((ref) => NotificationsApi(ref.watch(dioProvider)));

/// The notification feed for the signed-in user.
final notificationsProvider = FutureProvider<List<NotificationDto>>((ref) {
  return ref.watch(notificationsApiProvider).list();
});

/// Unread badge count, refreshed when the feed is invalidated.
final unreadCountProvider = FutureProvider<int>((ref) {
  return ref.watch(notificationsApiProvider).unreadCount();
});

/// Daily-digest preference ({enabled, send_hour, ...}).
final digestPreferenceProvider = FutureProvider<Map<String, dynamic>>((ref) {
  return ref.watch(notificationsApiProvider).getDigestPreference();
});
