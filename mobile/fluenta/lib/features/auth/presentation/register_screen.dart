import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../../../core/theme/app_palette.dart';
import '../../../../core/theme/app_typography.dart';
import '../../../../shared/widgets/primary_button.dart';
import '../data/auth_service.dart';
import 'auth_providers.dart';

class RegisterScreen extends ConsumerStatefulWidget {
  const RegisterScreen({super.key});

  @override
  ConsumerState<RegisterScreen> createState() => _RegisterScreenState();
}

class _RegisterScreenState extends ConsumerState<RegisterScreen> {
  final _nameController = TextEditingController();
  final _emailController = TextEditingController();
  final _passwordController = TextEditingController();
  bool _isLoading = false;
  bool _obscure = true;
  int _currentStep = 0;

  @override
  void dispose() {
    _nameController.dispose();
    _emailController.dispose();
    _passwordController.dispose();
    super.dispose();
  }

  bool _isValidEmail(String email) {
    return RegExp(r'^[\w\-.]+@[\w\-]+\.[a-zA-Z]{2,}$').hasMatch(email);
  }

  void _snack(String msg, {bool success = false}) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(msg),
        backgroundColor: success ? Colors.green.shade700 : null,
        duration: Duration(seconds: success ? 6 : 4),
      ),
    );
  }

  Future<void> _handleRegister() async {
    if (_passwordController.text.trim().length < 6) {
      _snack('Kata sandi minimal 6 karakter.');
      return;
    }

    setState(() => _isLoading = true);
    try {
      final authService = ref.read(authServiceProvider);
      await authService.signUp(
        _emailController.text.trim(),
        _passwordController.text.trim(),
        fullName: _nameController.text.trim(),
      );
      if (mounted) context.go('/onboarding');
    } catch (e) {
      if (!mounted) return;
      final msg = e.toString().replaceFirst('Exception: ', '');
      final isConfirm = msg.contains('Cek email');
      _snack(isConfirm ? msg : AuthService.friendlyError(e),
          success: isConfirm);
      if (isConfirm) {
        await Future.delayed(const Duration(seconds: 2));
        if (mounted) context.go('/login');
      }
    } finally {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  void _nextStep() {
    // Validasi per langkah sebelum lanjut.
    if (_currentStep == 0) {
      if (_nameController.text.trim().isEmpty) {
        _snack('Masukkan nama kamu.');
        return;
      }
    } else if (_currentStep == 1) {
      final email = _emailController.text.trim();
      if (email.isEmpty) {
        _snack('Masukkan email kamu.');
        return;
      }
      if (!_isValidEmail(email)) {
        _snack('Format email tidak valid.');
        return;
      }
    }

    if (_currentStep < 2) {
      setState(() => _currentStep++);
    } else {
      _handleRegister();
    }
  }

  void _prevStep() {
    if (_currentStep > 0) {
      setState(() => _currentStep--);
    } else {
      if (context.canPop()) {
        context.pop();
      } else {
        context.go('/login');
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    const titles = ['Siapa nama kamu?', 'Apa email kamu?', 'Buat kata sandi'];
    const icons = [
      Icons.person_outline,
      Icons.email_outlined,
      Icons.lock_outline,
    ];

    return Scaffold(
      backgroundColor: context.colors.background,
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        leading: IconButton(
          icon: const Icon(
            Icons.arrow_back_ios_new_rounded,
            color: AppColors.primary,
          ),
          onPressed: _prevStep,
        ),
        title: ClipRRect(
          borderRadius: BorderRadius.circular(10),
          child: LinearProgressIndicator(
            value: (_currentStep + 1) / 3,
            backgroundColor: AppColors.primary.withValues(alpha: 0.1),
            valueColor: const AlwaysStoppedAnimation<Color>(AppColors.primary),
            minHeight: 10,
          ),
        ),
      ),
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.symmetric(
            horizontal: AppSpacing.xl,
            vertical: AppSpacing.xxl,
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              const SizedBox(height: AppSpacing.lg),
              Text(
                titles[_currentStep],
                style: AppTypography.display.copyWith(
                  fontSize: 28,
                  fontWeight: FontWeight.w900,
                  letterSpacing: -0.5,
                ),
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: AppSpacing.sm),
              Text(
                'Langkah ${_currentStep + 1} dari 3',
                style: AppTypography.bodySm.copyWith(
                  fontWeight: FontWeight.w600,
                  color: AppColors.primary,
                ),
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 48),

              // Input
              Container(
                padding: const EdgeInsets.all(4),
                decoration: BoxDecoration(
                  color: context.colors.surface,
                  borderRadius: BorderRadius.circular(24),
                  boxShadow: [
                    BoxShadow(
                      color: AppColors.primary.withValues(alpha: 0.05),
                      blurRadius: 20,
                      offset: const Offset(0, 8),
                    ),
                  ],
                ),
                child: TextField(
                  controller: _currentStep == 0
                      ? _nameController
                      : _currentStep == 1
                      ? _emailController
                      : _passwordController,
                  obscureText: _currentStep == 2 && _obscure,
                  autofocus: true,
                  keyboardType: _currentStep == 1
                      ? TextInputType.emailAddress
                      : TextInputType.text,
                  textInputAction: _currentStep < 2
                      ? TextInputAction.next
                      : TextInputAction.done,
                  onSubmitted: (_) => _nextStep(),
                  style: AppTypography.titleMd.copyWith(
                    fontWeight: FontWeight.w500,
                  ),
                  decoration: InputDecoration(
                    prefixIcon: Icon(icons[_currentStep],
                        color: AppColors.primary),
                    hintText: _currentStep == 0
                        ? 'Nama Lengkap'
                        : _currentStep == 1
                        ? 'Alamat email'
                        : 'Minimal 6 karakter',
                    border: InputBorder.none,
                    contentPadding: const EdgeInsets.symmetric(
                      horizontal: AppSpacing.lg,
                      vertical: AppSpacing.lg,
                    ),
                    // Tombol show/hide password di step 2
                    suffixIcon: _currentStep == 2
                        ? IconButton(
                            icon: Icon(
                              _obscure
                                  ? Icons.visibility_off
                                  : Icons.visibility,
                              color: context.colors.textSecondary,
                              size: 20,
                            ),
                            onPressed: () =>
                                setState(() => _obscure = !_obscure),
                          )
                        : null,
                  ),
                ),
              ),

              const Spacer(),

              PrimaryButton(
                text: _currentStep == 2 ? 'Buat Akun' : 'Lanjutkan',
                isLoading: _isLoading,
                onPressed: _isLoading ? null : _nextStep,
              ),
              if (_currentStep == 0) ...[
                const SizedBox(height: AppSpacing.lg),
                Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Text(
                      'Sudah punya akun? ',
                      style: AppTypography.bodySm.copyWith(
                        color: context.colors.textSecondary,
                      ),
                    ),
                    GestureDetector(
                      onTap: () => context.go('/login'),
                      child: Text(
                        'Masuk',
                        style: AppTypography.bodySm.copyWith(
                          fontWeight: FontWeight.bold,
                          color: AppColors.primary,
                        ),
                      ),
                    ),
                  ],
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }
}
