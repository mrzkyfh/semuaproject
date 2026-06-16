import 'dart:io';
import 'package:dio/dio.dart';

void main() async {
  stdout.writeln('🔍 Testing Cerebras API Connection...\n');

  final dio = Dio(
    BaseOptions(
      baseUrl: 'https://api.cerebras.ai/v1',
      connectTimeout: const Duration(seconds: 10),
      receiveTimeout: const Duration(seconds: 10),
      headers: {
        'Content-Type': 'application/json',
        'Authorization':
            'Bearer csk-m66dfwpwv6xknm548hjhy4tn5ttrh6n584fwd94cyyy823kx',
      },
    ),
  );

  try {
    stdout.writeln('📤 Sending request to Cerebras API...');

    final response = await dio.post<Map<String, dynamic>>(
      '/chat/completions',
      data: {
        'model': 'gpt-oss-120b',
        'messages': [
          {'role': 'user', 'content': 'Hello, say hi back in one word'},
        ],
        'max_completion_tokens': 10,
      },
    );

    stdout.writeln('✅ SUCCESS! Connected to Cerebras API\n');
    stdout.writeln('Response: ${response.data}\n');
  } on DioException catch (e) {
    stderr.writeln('❌ Dio Error:\n');
    stderr.writeln('   Status Code: ${e.response?.statusCode}');
    stderr.writeln('   Message: ${e.message}');
    stderr.writeln('   Response: ${e.response?.data}');
  } catch (e) {
    stderr.writeln('❌ Unexpected Error: $e');
  }

  exit(0);
}

void exit(int code) {
  // Just for demonstration
}
