import 'dart:io';
import 'package:dio/dio.dart';

void main() async {
  final dio = Dio(
    BaseOptions(
      baseUrl: 'https://api.cerebras.ai/v1',
      headers: {
        'Authorization':
            'Bearer csk-m66dfwpwv6xknm548hjhy4tn5ttrh6n584fwd94cyyy823kx',
      },
    ),
  );

  try {
    stdout.writeln('🔍 Fetching available models from Cerebras API...\n');

    final response = await dio.get('/models');

    stdout.writeln('✅ Available Models:');
    final models = response.data['data'] as List;
    for (var model in models) {
      stdout.writeln('   - ${model['id']}');
    }
  } catch (e) {
    stderr.writeln('Error getting models: $e');
  }
}
