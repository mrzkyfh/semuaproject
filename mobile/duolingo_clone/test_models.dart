import 'dart:io';
import 'package:dio/dio.dart';

Future<void> testModel(String modelName) async {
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
    await dio.post<Map<String, dynamic>>(
      '/chat/completions',
      data: {
        'model': modelName,
        'messages': [
          {'role': 'user', 'content': 'Hi'},
        ],
        'max_completion_tokens': 5,
      },
    );
    stdout.writeln('✅ Model "$modelName" WORKS!');
    return;
  } on DioException catch (e) {
    stderr.writeln(
      '❌ Model "$modelName" - ${e.response?.data?['message'] ?? e.message}',
    );
  }
}

void main() async {
  stdout.writeln('🔍 Testing Cerebras Available Models...\n');

  final models = [
    'claude-3.5-sonnet',
    'claude-3-sonnet',
    'mixtral-8x7b-instruct',
    'llama2-70b',
    'gpt-4',
    'gpt-3.5-turbo',
  ];

  for (final model in models) {
    await testModel(model);
    await Future.delayed(Duration(milliseconds: 500));
  }

  stdout.writeln('\n✅ Test selesai!');
}
