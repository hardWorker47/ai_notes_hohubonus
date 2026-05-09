import 'dart:io';

import 'package:dio/dio.dart';

import '../../core/errors.dart';

abstract class NotesRemoteDataSource {
  Future<String> generateSummary(String input);
}

class AnthropicRemoteDataSource implements NotesRemoteDataSource {
  AnthropicRemoteDataSource(this._dio, {String? apiKey})
      : _apiKey = apiKey ?? const String.fromEnvironment('ANTHROPIC_API_KEY');

  final Dio _dio;
  final String _apiKey;

  static const _endpoint = 'https://api.anthropic.com/v1/messages';
  static const _model = 'claude-sonnet-4-20250514';

  @override
  Future<String> generateSummary(String input) async {
    if (_apiKey.isEmpty) {
      // Fallback: deterministic mock summary so the app is runnable without a key
      return _mockSummary(input);
    }

    try {
      final response = await _dio.post(
        _endpoint,
        options: Options(
          headers: {
            'x-api-key': _apiKey,
            'anthropic-version': '2023-06-01',
            'content-type': 'application/json',
          },
        ),
        data: {
          'model': _model,
          'max_tokens': 256,
          'messages': [
            {
              'role': 'user',
              'content': 'Summarize the following text in 1-2 short sentences. '
                  'Be concise and factual:\n\n$input',
            },
          ],
        },
      );

      final content = response.data['content'] as List?;
      if (content == null || content.isEmpty) {
        throw const ApiException('Empty response from API');
      }
      final first = content.first as Map;
      final text = first['text'] as String?;
      if (text == null || text.isEmpty) {
        throw const ApiException('No text in response');
      }
      return text;
    } on DioException catch (e) {
      if (e.type == DioExceptionType.connectionTimeout ||
          e.type == DioExceptionType.connectionError ||
          e.type == DioExceptionType.receiveTimeout ||
          e.error is SocketException) {
        throw NetworkException('No internet connection: ${e.message}');
      }
      throw ApiException(
        'API error: ${e.response?.data ?? e.message}',
        statusCode: e.response?.statusCode,
      );
    } on NotesException {
      rethrow;
    } catch (e) {
      throw UnknownException('Unknown error: $e');
    }
  }

  Future<String> _mockSummary(String input) async {
    await Future.delayed(const Duration(milliseconds: 800));
    final words = input.trim().split(RegExp(r'\s+'));
    final preview = words.take(8).join(' ');
    return 'Summary (mock, no API key set): ${input.length} chars, '
        '~${words.length} words. Preview: "$preview${words.length > 8 ? '…' : ''}".';
  }
}
