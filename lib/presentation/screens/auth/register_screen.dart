import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:flutter_animate/flutter_animate.dart';
import '../../providers/auth_provider.dart';
import '../../../core/theme/app_theme.dart';

class RegisterScreen extends ConsumerStatefulWidget {
  const RegisterScreen({super.key});

  @override
  ConsumerState<RegisterScreen> createState() => _RegisterScreenState();
}

class _RegisterScreenState extends ConsumerState<RegisterScreen>
    with TickerProviderStateMixin {
  final _formKey = GlobalKey<FormState>();
  final _nameController = TextEditingController();
  final _emailController = TextEditingController();
  final _passwordController = TextEditingController();
  final _confirmPasswordController = TextEditingController();
  bool _isLoading = false;
  bool _obscurePassword = true;
  bool _obscureConfirmPassword = true;
  bool _isAdmin = false;

  late final AnimationController _bgCtrl;
  late final AnimationController _auroraCtrl;

  @override
  void initState() {
    super.initState();
    _bgCtrl     = AnimationController(vsync: this, duration: const Duration(seconds: 20))..repeat();
    _auroraCtrl = AnimationController(vsync: this, duration: const Duration(seconds: 8))..repeat();
  }

  @override
  void dispose() {
    _nameController.dispose();
    _emailController.dispose();
    _passwordController.dispose();
    _confirmPasswordController.dispose();
    _bgCtrl.dispose();
    _auroraCtrl.dispose();
    super.dispose();
  }

  Future<void> _handleRegister() async {
    if (!_formKey.currentState!.validate()) return;
    setState(() => _isLoading = true);
    try {
      await ref.read(currentUserProvider.notifier).signUp(
        email: _emailController.text.trim(),
        password: _passwordController.text,
        fullName: _nameController.text.trim(),
        role: _isAdmin ? 'admin' : 'customer',
      );
      if (mounted) context.go('/');
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(SnackBar(
          content: Row(
            children: [
              const Icon(Icons.error_outline, color: AppColors.neon, size: 18),
              const SizedBox(width: 10),
              Expanded(child: Text('Registration failed: ${e.toString()}',
                  style: const TextStyle(color: AppColors.textPrimary))),
            ],
          ),
          backgroundColor: AppColors.surface,
        ));
      }
    } finally {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final size = MediaQuery.of(context).size;

    return Scaffold(
      backgroundColor: AppColors.bg,
      body: Stack(
        children: [
          // ── Aurora bg ──────────────────────────────────────────
          AnimatedBuilder(
            animation: _auroraCtrl,
            builder: (_, __) => CustomPaint(
              painter: AuroraGlowPainter(_auroraCtrl.value), size: size),
          ),
          // ── Grid bg ────────────────────────────────────────────
          AnimatedBuilder(
            animation: _bgCtrl,
            builder: (_, __) => CustomPaint(
              painter: GridBgPainter(_bgCtrl.value), size: size),
          ),

          SafeArea(
            child: Column(
              children: [
                // ── Top bar with back button ───────────────────────
                Padding(
                  padding: const EdgeInsets.fromLTRB(8, 8, 20, 0),
                  child: Row(
                    children: [
                      // Back button
                      GestureDetector(
                        onTap: () {
                          if (context.canPop()) {
                            context.pop();
                          } else {
                            context.go('/login');
                          }
                        },
                        child: Container(
                          width: 42, height: 42,
                          decoration: BoxDecoration(
                            borderRadius: BorderRadius.circular(12),
                            border: Border.all(color: AppColors.glassBorder),
                            color: AppColors.surface,
                          ),
                          child: const Icon(Icons.arrow_back_ios_new_rounded,
                              color: AppColors.textSecondary, size: 18),
                        ),
                      ),
                      const SizedBox(width: 12),
                      // Brand
                      Container(
                        width: 32, height: 32,
                        decoration: BoxDecoration(
                          shape: BoxShape.circle,
                          gradient: AppColors.gradientNeon,
                          boxShadow: [BoxShadow(
                            color: AppColors.neon.withValues(alpha: 0.35),
                            blurRadius: 10,
                          )],
                        ),
                        child: const Icon(Icons.bolt_rounded, color: AppColors.bg, size: 16),
                      ),
                      const SizedBox(width: 8),
                      ShaderMask(
                        shaderCallback: (b) => AppColors.gradientNeon.createShader(b),
                        child: const Text('NOVA',
                          style: TextStyle(fontSize: 18, fontWeight: FontWeight.w900,
                              letterSpacing: 5, color: Colors.white)),
                      ),
                    ],
                  ),
                ).animate().fadeIn(duration: 400.ms),

                // ── Scrollable form ────────────────────────────────
                Expanded(
                  child: SingleChildScrollView(
                    physics: const BouncingScrollPhysics(),
                    padding: const EdgeInsets.fromLTRB(24, 28, 24, 24),
                    child: Form(
                      key: _formKey,
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          // ── Big NOVA Logo ───────────────────────────
                          Row(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              Container(
                                width: 64, height: 64,
                                decoration: BoxDecoration(
                                  shape: BoxShape.circle,
                                  gradient: AppColors.gradientNeon,
                                  boxShadow: [
                                    BoxShadow(
                                      color: AppColors.neon.withValues(alpha: 0.5),
                                      blurRadius: 28, spreadRadius: 4,
                                    ),
                                  ],
                                ),
                                child: const Icon(Icons.bolt_rounded,
                                    color: AppColors.bg, size: 32),
                              ),
                              const SizedBox(width: 14),
                              ShaderMask(
                                shaderCallback: (b) =>
                                    AppColors.gradientNeon.createShader(b),
                                child: const Text('NOVA',
                                  style: TextStyle(
                                    fontSize: 36,
                                    fontWeight: FontWeight.w900,
                                    letterSpacing: 8,
                                    color: Colors.white,
                                  )),
                              ),
                            ],
                          ).animate().fadeIn(delay: 100.ms).scale(),

                          const SizedBox(height: 24),

                          ShaderMask(
                            shaderCallback: (b) => AppColors.gradientNeon.createShader(b),
                            child: const Text('Create Account',
                              style: TextStyle(fontSize: 26, fontWeight: FontWeight.w900,
                                  color: Colors.white, letterSpacing: -0.5),
                              textAlign: TextAlign.center),
                          ).animate().fadeIn(delay: 200.ms),

                          const SizedBox(height: 6),

                          const Text('Sign up to start shopping',
                            style: TextStyle(color: AppColors.textSecondary, fontSize: 14),
                            textAlign: TextAlign.center,
                          ).animate().fadeIn(delay: 300.ms),

                          const SizedBox(height: 32),

                          // ── Full Name ──────────────────────────────
                          _NeonField(
                            controller: _nameController,
                            label: 'Full Name',
                            icon: Icons.person_outlined,
                            action: TextInputAction.next,
                            validator: (v) {
                              if (v == null || v.isEmpty) return 'Please enter your name';
                              return null;
                            },
                          ).animate().fadeIn(delay: 400.ms).slideX(begin: -0.1),

                          const SizedBox(height: 14),

                          // ── Email ──────────────────────────────────
                          _NeonField(
                            controller: _emailController,
                            label: 'Email',
                            icon: Icons.email_outlined,
                            keyboardType: TextInputType.emailAddress,
                            action: TextInputAction.next,
                            validator: (v) {
                              if (v == null || v.isEmpty) return 'Please enter your email';
                              if (!v.contains('@')) return 'Enter a valid email';
                              return null;
                            },
                          ).animate().fadeIn(delay: 500.ms).slideX(begin: -0.1),

                          const SizedBox(height: 14),

                          // ── Password ───────────────────────────────
                          _NeonField(
                            controller: _passwordController,
                            label: 'Password',
                            icon: Icons.lock_outlined,
                            obscureText: _obscurePassword,
                            action: TextInputAction.next,
                            suffixIcon: GestureDetector(
                              onTap: () => setState(() => _obscurePassword = !_obscurePassword),
                              child: Icon(
                                _obscurePassword
                                    ? Icons.visibility_outlined
                                    : Icons.visibility_off_outlined,
                                color: AppColors.textSecondary, size: 20,
                              ),
                            ),
                            validator: (v) {
                              if (v == null || v.isEmpty) return 'Please enter a password';
                              if (v.length < 6) return 'Password must be at least 6 characters';
                              return null;
                            },
                          ).animate().fadeIn(delay: 600.ms).slideX(begin: -0.1),

                          const SizedBox(height: 14),

                          // ── Confirm Password ───────────────────────
                          _NeonField(
                            controller: _confirmPasswordController,
                            label: 'Confirm Password',
                            icon: Icons.lock_outlined,
                            obscureText: _obscureConfirmPassword,
                            action: TextInputAction.done,
                            onFieldSubmitted: (_) => _handleRegister(),
                            suffixIcon: GestureDetector(
                              onTap: () => setState(
                                  () => _obscureConfirmPassword = !_obscureConfirmPassword),
                              child: Icon(
                                _obscureConfirmPassword
                                    ? Icons.visibility_outlined
                                    : Icons.visibility_off_outlined,
                                color: AppColors.textSecondary, size: 20,
                              ),
                            ),
                            validator: (v) {
                              if (v == null || v.isEmpty) return 'Please confirm your password';
                              if (v != _passwordController.text) return 'Passwords do not match';
                              return null;
                            },
                          ).animate().fadeIn(delay: 700.ms).slideX(begin: -0.1),

                          const SizedBox(height: 16),

                          // ── Admin toggle ───────────────────────────
                          GestureDetector(
                            onTap: () => setState(() => _isAdmin = !_isAdmin),
                            child: AnimatedContainer(
                              duration: const Duration(milliseconds: 200),
                              padding: const EdgeInsets.symmetric(
                                  horizontal: 16, vertical: 12),
                              decoration: BoxDecoration(
                                borderRadius: BorderRadius.circular(14),
                                border: Border.all(
                                  color: _isAdmin
                                      ? AppColors.neon.withValues(alpha: 0.5)
                                      : AppColors.glassBorder,
                                ),
                                color: _isAdmin
                                    ? AppColors.neon.withValues(alpha: 0.07)
                                    : AppColors.surface,
                              ),
                              child: Row(
                                children: [
                                  AnimatedContainer(
                                    duration: const Duration(milliseconds: 200),
                                    width: 22, height: 22,
                                    decoration: BoxDecoration(
                                      borderRadius: BorderRadius.circular(6),
                                      border: Border.all(
                                        color: _isAdmin
                                            ? AppColors.neon
                                            : AppColors.glassBorder,
                                        width: 1.5,
                                      ),
                                      color: _isAdmin ? AppColors.neon : Colors.transparent,
                                    ),
                                    child: _isAdmin
                                        ? const Icon(Icons.check_rounded,
                                            color: AppColors.bg, size: 14)
                                        : null,
                                  ),
                                  const SizedBox(width: 12),
                                  Column(
                                    crossAxisAlignment: CrossAxisAlignment.start,
                                    children: [
                                      Text('Register as Admin',
                                        style: TextStyle(
                                          color: _isAdmin
                                              ? AppColors.neon
                                              : AppColors.textSecondary,
                                          fontWeight: FontWeight.w600,
                                          fontSize: 13,
                                        )),
                                      const Text('Admins can manage products',
                                        style: TextStyle(
                                            color: AppColors.textMuted, fontSize: 11)),
                                    ],
                                  ),
                                ],
                              ),
                            ),
                          ).animate().fadeIn(delay: 800.ms),

                          const SizedBox(height: 28),

                          // ── Register Button ────────────────────────
                          GestureDetector(
                            onTap: _isLoading ? null : _handleRegister,
                            child: AnimatedContainer(
                              duration: const Duration(milliseconds: 200),
                              height: 52,
                              decoration: BoxDecoration(
                                borderRadius: BorderRadius.circular(14),
                                gradient: _isLoading ? null : AppColors.gradientNeon,
                                color: _isLoading ? AppColors.surface : null,
                                border: _isLoading
                                    ? Border.all(color: AppColors.glassBorder)
                                    : null,
                                boxShadow: _isLoading ? null : [
                                  BoxShadow(
                                    color: AppColors.neon.withValues(alpha: 0.35),
                                    blurRadius: 16, offset: const Offset(0, 4),
                                  ),
                                ],
                              ),
                              child: Center(
                                child: _isLoading
                                    ? const SizedBox(
                                        width: 22, height: 22,
                                        child: CircularProgressIndicator(
                                            color: AppColors.neon, strokeWidth: 2),
                                      )
                                    : const Text('Create Account',
                                        style: TextStyle(
                                          color: AppColors.bg,
                                          fontSize: 16,
                                          fontWeight: FontWeight.w800,
                                          letterSpacing: 0.5,
                                        )),
                              ),
                            ),
                          ).animate().fadeIn(delay: 900.ms).slideY(begin: 0.1),

                          const SizedBox(height: 20),

                          // ── Divider ────────────────────────────────
                          Row(
                            children: [
                              Expanded(child: Container(height: 1, color: AppColors.glassBorder)),
                              const Padding(
                                padding: EdgeInsets.symmetric(horizontal: 12),
                                child: Text('or', style: TextStyle(
                                    color: AppColors.textMuted, fontSize: 13)),
                              ),
                              Expanded(child: Container(height: 1, color: AppColors.glassBorder)),
                            ],
                          ).animate().fadeIn(delay: 1000.ms),

                          const SizedBox(height: 20),

                          // ── Login link ─────────────────────────────
                          GestureDetector(
                            onTap: () => context.go('/login'),
                            child: Container(
                              height: 52,
                              decoration: BoxDecoration(
                                borderRadius: BorderRadius.circular(14),
                                border: Border.all(color: AppColors.glassBorder),
                                color: AppColors.surface,
                              ),
                              child: const Center(
                                child: Row(
                                  mainAxisSize: MainAxisSize.min,
                                  children: [
                                    Text('Already have an account? ',
                                      style: TextStyle(color: AppColors.textSecondary,
                                          fontSize: 14)),
                                    Text('Sign In',
                                      style: TextStyle(color: AppColors.neon,
                                          fontSize: 14, fontWeight: FontWeight.w700)),
                                  ],
                                ),
                              ),
                            ),
                          ).animate().fadeIn(delay: 1100.ms),

                          const SizedBox(height: 24),
                        ],
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

// ─── Reusable Neon Text Field ─────────────────────────────────────────────────
class _NeonField extends StatelessWidget {
  final TextEditingController controller;
  final String label;
  final IconData icon;
  final bool obscureText;
  final TextInputType keyboardType;
  final TextInputAction action;
  final String? Function(String?)? validator;
  final void Function(String)? onFieldSubmitted;
  final Widget? suffixIcon;

  const _NeonField({
    required this.controller,
    required this.label,
    required this.icon,
    this.obscureText = false,
    this.keyboardType = TextInputType.text,
    this.action = TextInputAction.next,
    this.validator,
    this.onFieldSubmitted,
    this.suffixIcon,
  });

  @override
  Widget build(BuildContext context) {
    return TextFormField(
      controller: controller,
      obscureText: obscureText,
      keyboardType: keyboardType,
      textInputAction: action,
      onFieldSubmitted: onFieldSubmitted,
      validator: validator,
      style: const TextStyle(color: AppColors.textPrimary, fontSize: 14),
      decoration: InputDecoration(
        labelText: label,
        labelStyle: const TextStyle(color: AppColors.textSecondary, fontSize: 13),
        prefixIcon: Icon(icon, color: AppColors.neonDim, size: 20),
        suffixIcon: suffixIcon,
        filled: true,
        fillColor: AppColors.surface,
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(14),
          borderSide: const BorderSide(color: AppColors.glassBorder),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(14),
          borderSide: BorderSide(color: AppColors.neon.withValues(alpha: 0.6), width: 1.5),
        ),
        errorBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(14),
          borderSide: const BorderSide(color: AppColors.error),
        ),
        focusedErrorBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(14),
          borderSide: const BorderSide(color: AppColors.error, width: 1.5),
        ),
        errorStyle: const TextStyle(color: AppColors.error, fontSize: 11),
        contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
      ),
    );
  }
}