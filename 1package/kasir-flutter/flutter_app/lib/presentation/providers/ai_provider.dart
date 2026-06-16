import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:uuid/uuid.dart';
import '../../data/datasources/remote/api_service.dart';
import '../../data/models/chat_message.dart';
import '../../data/local/hive_service.dart';
import 'dashboard_provider.dart';

class AIState {
  final List<ChatMessage> messages;
  final bool isLoading;
  final String? error;

  AIState({
    this.messages = const [],
    this.isLoading = false,
    this.error,
  });

  AIState copyWith({
    List<ChatMessage>? messages,
    bool? isLoading,
    String? error,
  }) {
    return AIState(
      messages: messages ?? this.messages,
      isLoading: isLoading ?? this.isLoading,
      error: error,
    );
  }
}

class AINotifier extends StateNotifier<AIState> {
  final ApiService _apiService;
  final Ref _ref;

  AINotifier(this._apiService, this._ref) : super(AIState()) {
    _loadChatHistory();
  }

  Future<void> _loadChatHistory() async {
    try {
      final history = HiveService.getChatHistory();
      if (history.isNotEmpty) {
        final messages = history
            .map((json) => ChatMessage.fromJson(json))
            .toList();
        state = state.copyWith(messages: messages);
      }
    } catch (e) {
      // Ignore errors loading history
    }
  }

  Future<void> sendMessage(String text) async {
    if (text.trim().isEmpty) return;

    // Add user message
    final userMessage = ChatMessage(
      id: const Uuid().v4(),
      text: text.trim(),
      isUser: true,
      timestamp: DateTime.now(),
    );

    state = state.copyWith(
      messages: [...state.messages, userMessage],
      isLoading: true,
      error: null,
    );

    await _saveChatHistory();

    try {
      // Get business context
      final dashboardState = _ref.read(dashboardProvider);
      final context = _buildBusinessContext(dashboardState.data);

      // Call AI API
      final response = await _apiService.chatWithAI(
        message: text,
        context: context,
      );

      // Add AI response
      final aiMessage = ChatMessage(
        id: const Uuid().v4(),
        text: response['answer'] as String? ?? response['message'] as String? ?? 'Tidak ada respons',
        isUser: false,
        timestamp: DateTime.now(),
      );

      state = state.copyWith(
        messages: [...state.messages, aiMessage],
        isLoading: false,
      );

      await _saveChatHistory();
    } catch (e) {
      // Add error message
      final errorMessage = ChatMessage(
        id: const Uuid().v4(),
        text: 'Maaf, terjadi kesalahan. Silakan coba lagi.',
        isUser: false,
        timestamp: DateTime.now(),
        error: e.toString(),
      );

      state = state.copyWith(
        messages: [...state.messages, errorMessage],
        isLoading: false,
        error: e.toString(),
      );

      await _saveChatHistory();
    }
  }

  String _buildBusinessContext(dynamic dashboardData) {
    if (dashboardData == null) {
      return 'Tidak ada data bisnis tersedia.';
    }

    return '''
Data Bisnis Saat Ini:
- Total Omset: Rp ${dashboardData.totalOmset}
- Total Transaksi: ${dashboardData.totalTransaksi}
- Rata-rata Transaksi: Rp ${dashboardData.rataRataTransaksi}
- Total Produk: ${dashboardData.totalProduk}

Produk Terlaris:
${dashboardData.topProducts.take(3).map((p) => '- ${p.nama}: ${p.terjual} terjual').join('\n')}
''';
  }

  Future<void> clearHistory() async {
    state = state.copyWith(messages: []);
    await HiveService.clearChatHistory();
  }

  Future<void> _saveChatHistory() async {
    try {
      final history = state.messages.map((m) => m.toJson()).toList();
      await HiveService.saveChatHistory(history);
    } catch (e) {
      // Ignore save errors
    }
  }

  void useQuickPrompt(String prompt) {
    sendMessage(prompt);
  }
}

final aiProvider = StateNotifierProvider<AINotifier, AIState>((ref) {
  final apiService = ref.watch(apiServiceProvider);
  return AINotifier(apiService, ref);
});
