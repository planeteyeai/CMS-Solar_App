import 'dart:async';
import 'dart:convert';
import 'dart:typed_data';

import 'package:http/http.dart' as http;

import '../config/api_config.dart';
import '../models/site_task.dart';

class AiException implements Exception {
  final String message;
  const AiException(this.message);
  @override
  String toString() => message;
}

/// Estimates task progress from site photos via CMS AI Gateway (FastAPI).
class AiService {
  AiService._();

  static Future<TaskAnalysis> analyzeTask({
    required List<Uint8List> images,
    required SiteTask task,
    required String accessToken,
    String projectName = '',
    bool storeImagesOnServer = false,
  }) async {
    if (images.isEmpty) {
      throw const AiException('Add at least one photo to analyse.');
    }
    if (accessToken.isEmpty) {
      throw const AiException('You must be logged in to run AI analysis.');
    }

    if (AiConfig.isConfigured) {
      return _analyzeClientSide(
        images: images,
        task: task,
        projectName: projectName,
      );
    }

    return _analyzeViaGateway(
      images: images,
      task: task,
      accessToken: accessToken,
      projectName: projectName,
      storeImagesOnServer: storeImagesOnServer,
    );
  }

  static Future<TaskAnalysis> _analyzeViaGateway({
    required List<Uint8List> images,
    required SiteTask task,
    required String accessToken,
    required String projectName,
    required bool storeImagesOnServer,
  }) async {
    final body = jsonEncode({
      'mode': 'site_task',
      'store': storeImagesOnServer,
      'site_task': {
        'task_name': task.name,
        'task_description': task.description,
        'previous_progress': task.progress,
        'project_name': projectName,
        'project_id': task.projectId,
        'task_id': task.id,
      },
      'images': [
        for (final b in images)
          {
            'mime_type': 'image/jpeg',
            'data_base64': base64Encode(b),
          },
      ],
    });

    http.Response res;
    try {
      res = await http
          .post(
            Uri.parse(ApiConfig.aiAnalyzeUrl),
            headers: ApiConfig.authHeaders(accessToken),
            body: body,
          )
          .timeout(const Duration(seconds: 120));
    } on TimeoutException {
      throw const AiException('The analysis took too long. Please try again.');
    } catch (_) {
      throw const AiException(
          'Could not reach the AI gateway. Check AI_GATEWAY_URL and your network.');
    }

    if (res.statusCode == 401) {
      throw const AiException('Session expired. Please log in again.');
    }
    if (res.statusCode == 429) {
      throw const AiException('The analysis service is busy. Try again in a minute.');
    }
    if (res.statusCode != 200) {
      String detail = '';
      try {
        final decoded = jsonDecode(utf8.decode(res.bodyBytes));
        detail = decoded['detail']?.toString() ?? decoded['error']?.toString() ?? '';
      } catch (_) {}
      throw AiException(
          detail.isNotEmpty ? detail : 'Analysis failed (${res.statusCode}).');
    }

    try {
      final envelope = jsonDecode(utf8.decode(res.bodyBytes)) as Map<String, dynamic>;
      final parsed = envelope['analysis'];
      if (parsed is! Map<String, dynamic>) throw const FormatException();
      return TaskAnalysis.fromAi(parsed);
    } catch (_) {
      throw const AiException(
          'The analysis result was unreadable. Please retake the photos.');
    }
  }

  /// Deprecated local Gemini call — only when ALLOW_CLIENT_GEMINI=true.
  static Future<TaskAnalysis> _analyzeClientSide({
    required List<Uint8List> images,
    required SiteTask task,
    required String projectName,
  }) async {
    final parts = <Map<String, dynamic>>[
      {
        'text': _legacyPrompt(
          taskName: task.name,
          taskDescription: task.description,
          previousProgress: task.progress,
          projectName: projectName,
          imageCount: images.length,
        ),
      },
      for (final b in images)
        {
          'inline_data': {'mime_type': 'image/jpeg', 'data': base64Encode(b)},
        },
    ];

    http.Response res;
    try {
      res = await http
          .post(
            Uri.parse(AiConfig.endpoint),
            headers: {
              'Content-Type': 'application/json',
              'x-goog-api-key': AiConfig.apiKey,
            },
            body: jsonEncode({
              'contents': [
                {'parts': parts}
              ],
              'generationConfig': {
                'temperature': 0.2,
                'responseMimeType': 'application/json',
                'responseSchema': _responseSchema,
              },
            }),
          )
          .timeout(const Duration(seconds: 90));
    } on TimeoutException {
      throw const AiException('The analysis took too long. Please try again.');
    } catch (_) {
      throw const AiException('Could not reach the analysis service. Check your internet.');
    }

    if (res.statusCode != 200) {
      throw AiException('Analysis failed (${res.statusCode}).');
    }

    final data = jsonDecode(utf8.decode(res.bodyBytes));
    final text = data['candidates'][0]['content']['parts'][0]['text'] as String;
    final cleaned =
        text.replaceAll(RegExp(r'^```(?:json)?\s*|\s*```$'), '').trim();
    final parsed = jsonDecode(cleaned);
    if (parsed is! Map<String, dynamic>) throw const FormatException();
    return TaskAnalysis.fromAi(parsed);
  }

  static String _legacyPrompt({
    required String taskName,
    required String taskDescription,
    required double previousProgress,
    required String projectName,
    required int imageCount,
  }) =>
      'Project: $projectName Task: $taskName Scope: $taskDescription '
      'Progress: ${previousProgress.round()}% Photos: $imageCount. '
      'Return site-task analysis JSON.';

  static const Map<String, dynamic> _responseSchema = {
    'type': 'OBJECT',
    'properties': {
      'progress_percent': {'type': 'NUMBER'},
      'summary': {'type': 'STRING'},
      'observations': {
        'type': 'ARRAY',
        'items': {'type': 'STRING'},
      },
      'quantities': {
        'type': 'ARRAY',
        'items': {
          'type': 'OBJECT',
          'properties': {
            'item': {'type': 'STRING'},
            'number': {'type': 'STRING'},
            'size': {'type': 'STRING'},
            'material': {'type': 'STRING'},
            'quantity': {'type': 'STRING'},
            'unit': {'type': 'STRING'},
          },
        },
      },
    },
  };
}