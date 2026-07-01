import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:fluenta/core/theme/app_colors.dart';
import 'package:fluenta/core/theme/app_palette.dart';
import 'package:fluenta/shared/widgets/message_bubble.dart';
import 'package:fluenta/shared/widgets/rive_character.dart';
import '../data/cerebras_service.dart';

class ChatScreen extends StatefulWidget {
  const ChatScreen({super.key});

  @override
  State<ChatScreen> createState() => _ChatScreenState();
}

class ChatMessage {
  final String text;
  final bool isUser;

  ChatMessage({required this.text, required this.isUser});
}

class _ChatScreenState extends State<ChatScreen> {
  final TextEditingController _textController = TextEditingController();
  final ScrollController _scrollController = ScrollController();
  final CerebrasService _aiService = CerebrasService();

  static const _translateGreeting =
      'Halo! Aku Fluenta 👋\nKetik kalimat bahasa Indonesia kamu, nanti aku terjemahin ke bahasa Inggris plus kasih tips belajarnya. Yuk mulai! 🚀';
  static const _conversationGreeting =
      "Hi! I'm Fluenta 👋\nLet's practice English together — tell me about your day! (Tenang, aku bakal kasih koreksi kalau ada yang keliru.)";

  final List<ChatMessage> _messages = [
    ChatMessage(text: _translateGreeting, isUser: false),
  ];

  bool _isLoading = false;
  bool _conversationMode = false;
  String _currentAnimation = 'idle';

  @override
  void dispose() {
    _textController.dispose();
    _scrollController.dispose();
    super.dispose();
  }

  void _switchMode(bool conversation) {
    if (conversation == _conversationMode) return;
    setState(() {
      _conversationMode = conversation;
      _messages
        ..clear()
        ..add(
          ChatMessage(
            text: conversation ? _conversationGreeting : _translateGreeting,
            isUser: false,
          ),
        );
    });
  }

  void _sendMessage() async {
    final text = _textController.text.trim();
    if (text.isEmpty) return;

    // Konteks percakapan: ambil riwayat SEBELUM menambah pesan user saat ini.
    final history = _conversationMode
        ? _messages
              .map(
                (m) => {
                  'role': m.isUser ? 'user' : 'assistant',
                  'content': m.text,
                },
              )
              .toList()
        : <Map<String, String>>[];

    setState(() {
      _messages.add(ChatMessage(text: text, isUser: true));
      _isLoading = true;
      _currentAnimation = 'hands_up'; // Animasi saat user kirim pesan
    });
    _textController.clear();
    _scrollToBottom();

    // Tunggu sebentar untuk animasi hands_up, lalu ganti ke loading animation
    await Future.delayed(const Duration(milliseconds: 500));
    if (mounted) {
      setState(() {
        _currentAnimation = 'Look_down_right'; // Animasi saat AI loading
      });
    }

    final response = _conversationMode
        ? await _aiService.sendConversation(text, history)
        : await _aiService.sendMessage(text);

    setState(() {
      _messages.add(ChatMessage(text: response, isUser: false));
      _isLoading = false;
      _currentAnimation = 'success'; // Animasi saat AI selesai
    });
    _scrollToBottom();

    // Kembali ke idle setelah 2 detik
    Future.delayed(const Duration(seconds: 2), () {
      if (mounted) {
        setState(() {
          _currentAnimation = 'idle';
        });
      }
    });
  }

  void _scrollToBottom() {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (_scrollController.hasClients) {
        _scrollController.animateTo(
          _scrollController.position.maxScrollExtent,
          duration: const Duration(milliseconds: 300),
          curve: Curves.easeOut,
        );
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        leading: IconButton(
          icon: Icon(
            Icons.arrow_back_ios_new_rounded,
            color: context.colors.textSecondary,
          ),
          onPressed: () {
            if (context.canPop()) { context.pop(); } else { context.go('/home'); }
          },
        ),
        title: Text(
          _conversationMode ? 'Ngobrol Bahasa Inggris' : 'AI Penerjemah',
          style: TextStyle(
            fontWeight: FontWeight.bold,
            color: context.colors.textPrimary,
          ),
        ),
        centerTitle: true,
      ),
      body: SafeArea(
        child: Column(
          children: [
            _buildModeToggle(),
            // Rive Character
            Padding(
              padding: const EdgeInsets.symmetric(vertical: 12.0),
              child: RiveCharacter(
                riveAssetPath:
                    'assets/animations/fluenta_character/4771-9633-login-teddy.riv',
                width: 180,
                height: 180,
                animationName: _currentAnimation,
              ),
            ),
            Expanded(
              child: ListView.builder(
                controller: _scrollController,
                padding: const EdgeInsets.only(top: 16.0, bottom: 16.0),
                itemCount: _messages.length,
                itemBuilder: (context, index) {
                  final msg = _messages[index];
                  return MessageBubble(text: msg.text, isUser: msg.isUser);
                },
              ),
            ),
            if (_isLoading)
              const Padding(
                padding: EdgeInsets.all(8.0),
                child: CircularProgressIndicator(color: AppColors.primary),
              ),
            _buildMessageInput(),
          ],
        ),
      ),
    );
  }

  Widget _buildModeToggle() {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      child: Container(
        padding: const EdgeInsets.all(4),
        decoration: BoxDecoration(
          color: context.colors.surfaceMuted,
          borderRadius: BorderRadius.circular(24),
          border: Border.all(color: context.colors.border),
        ),
        child: Row(
          children: [
            _buildModeSegment('Terjemah', !_conversationMode, () => _switchMode(false)),
            _buildModeSegment('Ngobrol', _conversationMode, () => _switchMode(true)),
          ],
        ),
      ),
    );
  }

  Widget _buildModeSegment(String label, bool selected, VoidCallback onTap) {
    return Expanded(
      child: GestureDetector(
        onTap: onTap,
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 150),
          padding: const EdgeInsets.symmetric(vertical: 10),
          decoration: BoxDecoration(
            color: selected ? AppColors.primary : Colors.transparent,
            borderRadius: BorderRadius.circular(20),
          ),
          child: Text(
            label,
            textAlign: TextAlign.center,
            style: TextStyle(
              fontWeight: FontWeight.w700,
              color: selected ? AppColors.textInverse : context.colors.textSecondary,
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildMessageInput() {
    return Container(
      padding: const EdgeInsets.all(16.0),
      decoration: BoxDecoration(
        color: context.colors.surface,
        border: Border(
          top: BorderSide(color: context.colors.borderStrong, width: 2),
        ),
      ),
      child: Row(
        children: [
          Expanded(
            child: TextField(
              controller: _textController,
              decoration: InputDecoration(
                hintText: _conversationMode
                    ? 'Type in English to chat...'
                    : 'Ketik kalimat untuk diterjemahkan...',
                contentPadding: const EdgeInsets.symmetric(
                  horizontal: 20,
                  vertical: 14,
                ),
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(24),
                  borderSide: BorderSide(
                    color: context.colors.borderStrong,
                    width: 2,
                  ),
                ),
              ),
              onSubmitted: (_) => _sendMessage(),
            ),
          ),
          const SizedBox(width: 8),
          Semantics(
            button: true,
            enabled: !_isLoading,
            label: 'Kirim pesan',
            child: GestureDetector(
              onTap: _isLoading ? null : _sendMessage,
              child: Container(
                padding: const EdgeInsets.all(14),
                decoration: BoxDecoration(
                  color: _isLoading
                      ? context.colors.borderStrong
                      : AppColors.primary,
                  shape: BoxShape.circle,
                ),
                child: const Icon(Icons.send_rounded, color: Colors.white),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
