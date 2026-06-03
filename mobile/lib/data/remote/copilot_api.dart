import 'package:dio/dio.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'api_client.dart';

/// AI co-pilot (M12): conversational Q&A over farm data, photo disease/pest
/// diagnostics, and anomaly flags. Custom path() endpoints — no trailing slash.
class CopilotReply {
  CopilotReply({required this.reply, required this.usedTools, this.stub = false});
  final String reply;
  final List<String> usedTools;
  final bool stub;

  factory CopilotReply.fromJson(Map<String, dynamic> j) => CopilotReply(
        reply: j['reply'] as String? ?? '',
        usedTools: ((j['used_tools'] as List?) ?? const []).map((e) => e.toString()).toList(),
        stub: j['stub'] as bool? ?? false,
      );
}

class Anomaly {
  Anomaly({required this.type, required this.severity, required this.message});
  final String type;
  final String severity;
  final String message;

  factory Anomaly.fromJson(Map<String, dynamic> j) => Anomaly(
        type: j['type'] as String? ?? '',
        severity: j['severity'] as String? ?? 'low',
        message: j['message'] as String? ?? '',
      );
}

class CopilotApi {
  CopilotApi(this._dio);
  final Dio _dio;

  Future<CopilotReply> chat(String message) async {
    final resp = await _dio.post('/api/copilot/chat', data: {'message': message});
    return CopilotReply.fromJson(resp.data as Map<String, dynamic>);
  }

  Future<Map<String, dynamic>> diagnose({
    required String imageBase64,
    String mediaType = 'image/jpeg',
    String prompt = '',
  }) async {
    final resp = await _dio.post('/api/copilot/diagnose', data: {
      'image_base64': imageBase64,
      'media_type': mediaType,
      if (prompt.isNotEmpty) 'prompt': prompt,
    });
    return resp.data as Map<String, dynamic>;
  }

  Future<List<Anomaly>> anomalies() async {
    final resp = await _dio.get('/api/copilot/anomalies');
    final rows = (resp.data as Map)['anomalies'] as List? ?? const [];
    return [for (final r in rows.cast<Map<String, dynamic>>()) Anomaly.fromJson(r)];
  }
}

final copilotApiProvider = Provider<CopilotApi>((ref) => CopilotApi(ref.watch(dioProvider)));

final anomaliesProvider = FutureProvider<List<Anomaly>>((ref) {
  return ref.watch(copilotApiProvider).anomalies();
});
