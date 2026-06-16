import 'package:dio/dio.dart';

void main() async {
  print('🔍 Testing Cerebras API Connection...\n');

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
    print('📤 Sending request to Cerebras API...');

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

    print('✅ SUCCESS! Connected to Cerebras API\n');
    print('Response: ${response.data}\n');
  } on DioException catch (e) {
    print('❌ Dio Error:\n');
    print('   Status Code: ${e.response?.statusCode}');
    print('   Message: ${e.message}');
    print('   Response: ${e.response?.data}');
  } catch (e) {
    print('❌ Unexpected Error: $e');
  }

  exit(0);
}

void exit(int code) {
  // Just for demonstration
}
