import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:fluenta/core/theme/app_colors.dart';
import 'package:fluenta/core/theme/app_spacing.dart';
import 'package:fluenta/core/theme/app_palette.dart';
import 'package:fluenta/core/theme/app_typography.dart';
import 'package:fluenta/shared/widgets/primary_button.dart';
import 'package:fluenta/shared/widgets/rive_character.dart';
import 'package:fluenta/core/services/supabase_service.dart';
import '../data/auth_service.dart';
import 'auth_providers.dart';

class LoginScreen extends ConsumerStatefulWidget {
  const LoginScreen({super.key});

  @override
  ConsumerState<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends ConsumerState<LoginScreen> {
  final _emailController = TextEditingController();
  final _passwordController = TextEditingController();
  final _emailFocusNode = FocusNode();
  final _passwordFocusNode = FocusNode();
  bool _isPasswordVisible = false;
  bool _isLoading = false;
  String? _animationName;
  String? _stateMachineName = 'Login Machine';
  Map<String, dynamic> _riveInputs = {'isHandsUp': false, 'numLook': 0.0};

  @override
  void initState() {
    super.initState();
    _emailFocusNode.addListener(_updateInputAnimation);
    _passwordFocusNode.addListener(_updateInputAnimation);
  }

  @override
  void dispose() {
    _emailController.dispose();
    _passwordController.dispose();
    _emailFocusNode.removeListener(_updateInputAnimation);
    _passwordFocusNode.removeListener(_updateInputAnimation);
    _emailFocusNode.dispose();
    _passwordFocusNode.dispose();
    super.dispose();
  }

  void _updateInputAnimation() {
    if (_emailFocusNode.hasFocus) {
      setState(() {
        _stateMachineName = null;
        _animationName = 'Look_down_right';
        _riveInputs = {};
      });
    } else if (_passwordFocusNode.hasFocus) {
      setState(() {
        _stateMachineName = 'Login Machine';
        _animationName = null;
        _riveInputs = {'isHandsUp': true, 'numLook': 0.0, 'isChecking': false};
      });
    } else if (!_isLoading) {
      setState(() {
        _stateMachineName = 'Login Machine';
        _animationName = null;
        _riveInputs = {
          'isHandsUp': false,
          'numLook': 0.0,
          'isChecking': false,
        };
      });
    }
  }

  bool _isValidEmail(String email) {
    return RegExp(r'^[\w\-.]+@[\w\-]+\.[a-zA-Z]{2,}$').hasMatch(email);
  }

  Future<void> _handleForgotPassword() async {
    // Pre-fill dari field email yang sudah diisi.
    final controller = TextEditingController(text: _emailController.text.trim());

    final email = await showDialog<String>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Reset Kata Sandi'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'Masukkan email akunmu. Kami akan mengirim tautan untuk mengatur ulang kata sandi.',
            ),
            const SizedBox(height: AppSpacing.md),
            TextField(
              controller: controller,
              keyboardType: TextInputType.emailAddress,
              autofocus: true,
              decoration: const InputDecoration(
                hintText: 'halo@contoh.com',
                border: OutlineInputBorder(),
              ),
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: const Text('Batal'),
          ),
          TextButton(
            onPressed: () => Navigator.pop(ctx, controller.text.trim()),
            child: const Text('Kirim'),
          ),
        ],
      ),
    );

    controller.dispose(); // Dispose setelah dialog tertutup.

    if (email == null || email.isEmpty) return;

    if (!_isValidEmail(email)) {
      if (!mounted) return;
      _snack('Format email tidak valid.');
      return;
    }

    try {
      await ref.read(authServiceProvider).resetPassword(email);
      if (!mounted) return;
      _snack(
        'Jika email terdaftar, tautan reset telah dikirim. Cek inbox kamu.',
        success: true,
      );
    } catch (e) {
      if (!mounted) return;
      _snack(AuthService.friendlyError(e));
    }
  }

  Future<void> _handleLogin() async {
    final email = _emailController.text.trim();
    final password = _passwordController.text.trim();

    if (email.isEmpty || password.isEmpty) {
      _snack('Masukkan email dan kata sandi.');
      return;
    }
    if (!_isValidEmail(email)) {
      _snack('Format email tidak valid.');
      return;
    }

    setState(() {
      _isLoading = true;
      _stateMachineName = 'Login Machine';
      _animationName = null;
      _riveInputs = {'isHandsUp': false, 'numLook': 0.0, 'isChecking': true};
    });

    try {
      final authService = ref.read(authServiceProvider);
      await authService.signIn(email, password);

      if (!mounted) return;
      setState(() {
        _riveInputs = {
          'isHandsUp': false,
          'numLook': 0.0,
          'isChecking': false,
          'trigSuccess': true,
        };
      });
      await Future.delayed(const Duration(milliseconds: 400));
      if (!mounted) return;

      final userId = authService.currentUser?.id;
      final onboardingDone = userId == null
          ? true
          : await SupabaseService.isOnboardingDone(userId);
      if (!mounted) return;
      context.go(onboardingDone ? '/home' : '/onboarding');
    } catch (e) {
      if (!mounted) return;
      setState(() {
        _isLoading = false;
        _riveInputs = {
          'isHandsUp': false,
          'numLook': 0.0,
          'isChecking': false,
          'trigFail': true,
        };
      });
      _snack(AuthService.friendlyError(e));
      Future.delayed(const Duration(seconds: 2), () {
        if (!mounted) return;
        setState(() {
          _riveInputs = {
            'isHandsUp': false,
            'numLook': 0.0,
            'isChecking': false,
          };
        });
      });
    } finally {
      if (mounted && _isLoading) setState(() => _isLoading = false);
    }
  }

  void _snack(String msg, {bool success = false}) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(msg),
        backgroundColor: success ? Colors.green.shade700 : null,
        duration: const Duration(seconds: 4),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: context.colors.background,
      body: SafeArea(
        child: Center(
          child: SingleChildScrollView(
            padding: const EdgeInsets.symmetric(
              horizontal: AppSpacing.xl,
              vertical: AppSpacing.xxl,
            ),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                // Logo
                Container(
                  width: 100,
                  height: 100,
                  decoration: BoxDecoration(
                    color: context.colors.surface,
                    borderRadius: BorderRadius.circular(24),
                    boxShadow: [
                      BoxShadow(
                        color: AppColors.primary.withValues(alpha: 0.1),
                        blurRadius: 20,
                        offset: const Offset(0, 8),
                      ),
                    ],
                  ),
                  child: Center(
                    child: Text(
                      'F',
                      style: AppTypography.display.copyWith(
                        fontSize: 48,
                        fontWeight: FontWeight.w900,
                        color: AppColors.primary,
                      ),
                    ),
                  ),
                ),
                const SizedBox(height: AppSpacing.xxl),
                Text(
                  'Fluenta',
                  style: AppTypography.display.copyWith(
                    fontWeight: FontWeight.w900,
                    color: AppColors.primary,
                    letterSpacing: -1,
                  ),
                ),
                const SizedBox(height: AppSpacing.sm),
                Text(
                  'Kuasai bahasa dengan AI',
                  style: AppTypography.body.copyWith(
                    color: context.colors.textSecondary,
                  ),
                ),
                const SizedBox(height: AppSpacing.xl),
                RiveCharacter(
                  riveAssetPath:
                      'assets/animations/fluenta_character/4771-9633-login-teddy.riv',
                  width: 220,
                  height: 220,
                  stateMachineName: _stateMachineName,
                  stateMachineInputs: _riveInputs,
                  animationName: _animationName,
                ),
                const SizedBox(height: AppSpacing.xxl),

                // Form
                Container(
                  padding: const EdgeInsets.all(28),
                  decoration: BoxDecoration(
                    color: context.colors.surface,
                    borderRadius: BorderRadius.circular(32),
                    border: Border.all(color: context.colors.border),
                    boxShadow: [
                      BoxShadow(
                        color: Colors.black.withValues(alpha: 0.03),
                        blurRadius: 20,
                        offset: const Offset(0, 10),
                      ),
                    ],
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      Text(
                        'Alamat Email',
                        style: AppTypography.bodySm.copyWith(
                          fontWeight: FontWeight.w600,
                          color: context.colors.textPrimary,
                        ),
                      ),
                      const SizedBox(height: AppSpacing.xs),
                      TextField(
                        controller: _emailController,
                        focusNode: _emailFocusNode,
                        keyboardType: TextInputType.emailAddress,
                        textInputAction: TextInputAction.next,
                        decoration: _inputDecoration(
                          'halo@contoh.com',
                          Icons.email_outlined,
                        ),
                      ),
                      const SizedBox(height: AppSpacing.xl),
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Text(
                            'Kata Sandi',
                            style: AppTypography.bodySm.copyWith(
                              fontWeight: FontWeight.w600,
                              color: context.colors.textPrimary,
                            ),
                          ),
                          GestureDetector(
                            onTap: _handleForgotPassword,
                            child: Text(
                              'Lupa?',
                              style: AppTypography.bodySm.copyWith(
                                fontWeight: FontWeight.w600,
                                color: AppColors.primary,
                              ),
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: AppSpacing.xs),
                      TextField(
                        controller: _passwordController,
                        focusNode: _passwordFocusNode,
                        obscureText: !_isPasswordVisible,
                        textInputAction: TextInputAction.done,
                        onSubmitted: (_) =>
                            _isLoading ? null : _handleLogin(),
                        decoration: _inputDecoration(
                          '••••••••',
                          Icons.lock_outline_rounded,
                        ).copyWith(
                          suffixIcon: IconButton(
                            icon: Icon(
                              _isPasswordVisible
                                  ? Icons.visibility_off
                                  : Icons.visibility,
                              color: context.colors.textSecondary,
                              size: 20,
                            ),
                            onPressed: () => setState(
                              () => _isPasswordVisible = !_isPasswordVisible,
                            ),
                          ),
                        ),
                      ),
                      const SizedBox(height: AppSpacing.xxl),
                      PrimaryButton(
                        text: 'Masuk',
                        isLoading: _isLoading,
                        onPressed: _isLoading ? null : _handleLogin,
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: AppSpacing.xxl),
                Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Text(
                      'Belum punya akun? ',
                      style: AppTypography.body.copyWith(
                        color: context.colors.textSecondary,
                      ),
                    ),
                    GestureDetector(
                      onTap: () => context.push('/register'),
                      child: Text(
                        'Daftar Sekarang',
                        style: AppTypography.body.copyWith(
                          fontWeight: FontWeight.bold,
                          color: AppColors.primary,
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: AppSpacing.xl),
                GestureDetector(
                  onTap: () => context.push('/admin-login'),
                  child: Text(
                    'Login Admin',
                    style: AppTypography.bodySm.copyWith(
                      color: context.colors.textSecondary,
                      decoration: TextDecoration.underline,
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  InputDecoration _inputDecoration(String hint, IconData icon) {
    return InputDecoration(
      hintText: hint,
      prefixIcon: Icon(icon, color: context.colors.textSecondary, size: 20),
      filled: true,
      fillColor: context.colors.surfaceMuted,
      hintStyle: AppTypography.body.copyWith(
        color: context.colors.textSecondary.withValues(alpha: 0.5),
      ),
      contentPadding: const EdgeInsets.symmetric(
        horizontal: AppSpacing.lg,
        vertical: 18,
      ),
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(20),
        borderSide: BorderSide(color: context.colors.border),
      ),
      enabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(20),
        borderSide: BorderSide(color: context.colors.border),
      ),
      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(20),
        borderSide: const BorderSide(color: AppColors.primary, width: 2),
      ),
    );
  }
}
