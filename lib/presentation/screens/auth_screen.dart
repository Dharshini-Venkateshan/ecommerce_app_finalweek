import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:flutter_animate/flutter_animate.dart';
import '../providers/auth_provider.dart';
import '../../core/theme/app_theme.dart';

// ═══════════════════════════════════════════════════════════════════
//  LOGIN SCREEN
// ═══════════════════════════════════════════════════════════════════
class LoginScreen extends ConsumerStatefulWidget {
  const LoginScreen({super.key});

  @override
  ConsumerState<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends ConsumerState<LoginScreen>
    with TickerProviderStateMixin {
  final _formKey            = GlobalKey<FormState>();
  final _emailController    = TextEditingController();
  final _passwordController = TextEditingController();
  bool _isLoading           = false;
  bool _obscurePassword     = true;

  late final AnimationController _bgCtrl;
  late final AnimationController _orbitCtrl;
  late final AnimationController _auroraCtrl;
  late final AnimationController _pulseCtrl;

  @override
  void initState() {
    super.initState();
    _bgCtrl     = AnimationController(vsync: this, duration: const Duration(seconds: 20))..repeat();
    _orbitCtrl  = AnimationController(vsync: this, duration: const Duration(seconds: 8))..repeat();
    _auroraCtrl = AnimationController(vsync: this, duration: const Duration(seconds: 6))..repeat();
    _pulseCtrl  = AnimationController(vsync: this, duration: const Duration(seconds: 2))..repeat(reverse: true);
  }

  @override
  void dispose() {
    _bgCtrl.dispose(); _orbitCtrl.dispose();
    _auroraCtrl.dispose(); _pulseCtrl.dispose();
    _emailController.dispose(); _passwordController.dispose();
    super.dispose();
  }

  Future<void> _handleLogin() async {
    if (!_formKey.currentState!.validate()) return;
    setState(() => _isLoading = true);
    try {
      await ref.read(currentUserProvider.notifier).signIn(
        email: _emailController.text.trim(),
        password: _passwordController.text,
      );
      if (mounted) context.go('/');
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(SnackBar(
          content: Text('Login failed: ${e.toString()}'),
          backgroundColor: AppColors.error,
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
          // ── Aurora glow ──────────────────────────────────────────
          AnimatedBuilder(
            animation: _auroraCtrl,
            builder: (_, __) => CustomPaint(
              painter: AuroraGlowPainter(_auroraCtrl.value),
              size: size,
            ),
          ),

          // ── Grid lines ───────────────────────────────────────────
          AnimatedBuilder(
            animation: _bgCtrl,
            builder: (_, __) => CustomPaint(
              painter: GridBgPainter(_bgCtrl.value),
              size: size,
            ),
          ),

          // ── Orbit ring behind logo ───────────────────────────────
          AnimatedBuilder(
            animation: _orbitCtrl,
            builder: (_, __) => SizedBox(
              width: size.width,
              height: size.height,
              child: CustomPaint(
                painter: OrbitRingPainter(
                  _orbitCtrl.value,
                  center: Offset(size.width / 2, size.height * 0.18),
                  radius: 58,
                ),
              ),
            ),
          ),

          // ── Content ──────────────────────────────────────────────
          SafeArea(
            child: Center(
              child: SingleChildScrollView(
                padding: const EdgeInsets.symmetric(horizontal: 28, vertical: 24),
                child: Form(
                  key: _formKey,
                  child: Column(
                    children: [
                      const SizedBox(height: 24),

                      // ── Pulsing NOVA logo ──────────────────────────
                      AnimatedBuilder(
                        animation: _pulseCtrl,
                        builder: (_, child) => Container(
                          width: 88,
                          height: 88,
                          decoration: BoxDecoration(
                            shape: BoxShape.circle,
                            gradient: AppColors.gradientNeon,
                            boxShadow: [
                              BoxShadow(
                                color: AppColors.neon.withValues(
                                    alpha: 0.25 + _pulseCtrl.value * 0.3),
                                blurRadius: 28 + _pulseCtrl.value * 18,
                                spreadRadius: 2,
                              ),
                            ],
                          ),
                          child: child,
                        ),
                        child: const Icon(Icons.bolt_rounded, color: AppColors.bg, size: 42),
                      )
                          .animate()
                          .scale(begin: const Offset(0.3, 0.3), duration: 700.ms, curve: Curves.elasticOut)
                          .fadeIn(duration: 400.ms),

                      const SizedBox(height: 18),

                      // ── App name ────────────────────────────────────
                      ShaderMask(
                        shaderCallback: (b) => AppColors.gradientNeon.createShader(b),
                        child: const Text('NOVA',
                          style: TextStyle(fontSize: 44, fontWeight: FontWeight.w900,
                              letterSpacing: 14, color: Colors.white),
                        ),
                      ).animate().fadeIn(delay: 200.ms).slideY(begin: 0.3, end: 0),

                      const SizedBox(height: 4),
                      const Text('NEXT-GEN COMMERCE',
                        style: TextStyle(color: AppColors.textMuted, fontSize: 11,
                            letterSpacing: 4, fontWeight: FontWeight.w600),
                      ).animate().fadeIn(delay: 350.ms),

                      const SizedBox(height: 40),

                      // ── Glass form card ─────────────────────────────
                      GlassCard(
                        padding: const EdgeInsets.all(28),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            const Text('Welcome back',
                              style: TextStyle(color: AppColors.textPrimary, fontSize: 24,
                                  fontWeight: FontWeight.w700, letterSpacing: -0.5)),
                            const SizedBox(height: 4),
                            const Text('Sign in to your account',
                              style: TextStyle(color: AppColors.textSecondary, fontSize: 14)),
                            const SizedBox(height: 28),

                            // Email
                            NeonTextField(
                              controller: _emailController,
                              label: 'Email address',
                              icon: Icons.alternate_email_rounded,
                              type: TextInputType.emailAddress,
                              action: TextInputAction.next,
                              validator: (v) {
                                if (v == null || v.isEmpty) return 'Email required';
                                if (!v.contains('@')) return 'Enter a valid email';
                                return null;
                              },
                            ).animate().fadeIn(delay: 500.ms).slideX(begin: -0.08),

                            const SizedBox(height: 16),

                            // Password
                            NeonTextField(
                              controller: _passwordController,
                              label: 'Password',
                              icon: Icons.lock_outline_rounded,
                              obscure: _obscurePassword,
                              action: TextInputAction.done,
                              onFieldSubmitted: (_) => _handleLogin(),
                              suffixIcon: IconButton(
                                icon: Icon(
                                  _obscurePassword
                                      ? Icons.visibility_outlined
                                      : Icons.visibility_off_outlined,
                                  color: AppColors.textSecondary, size: 20,
                                ),
                                onPressed: () =>
                                    setState(() => _obscurePassword = !_obscurePassword),
                              ),
                              validator: (v) {
                                if (v == null || v.isEmpty) return 'Password required';
                                if (v.length < 6) return 'Min 6 characters';
                                return null;
                              },
                            ).animate().fadeIn(delay: 600.ms).slideX(begin: -0.08),

                            const SizedBox(height: 28),

                            // Sign in button
                            SizedBox(
                              width: double.infinity,
                              child: NeonButton(
                                label: 'Sign In',
                                isLoading: _isLoading,
                                onTap: _isLoading ? null : _handleLogin,
                                icon: const Icon(Icons.arrow_forward_rounded,
                                    color: AppColors.bg, size: 18),
                              ),
                            ).animate().fadeIn(delay: 700.ms).slideY(begin: 0.2),
                          ],
                        ),
                      ).animate().fadeIn(delay: 400.ms).slideY(begin: 0.15),

                      const SizedBox(height: 28),

                      // Divider row
                      const Row(children: [
                        // ignore: unnecessary_const
                        const Expanded(child: Divider(color: AppColors.glassBorder)),
                        Padding(
                          padding: EdgeInsets.symmetric(horizontal: 12),
                          child: Text('or', style: TextStyle(
                              color: AppColors.textMuted, fontSize: 13)),
                        ),
                        // ignore: unnecessary_const
                        const Expanded(child: Divider(color: AppColors.glassBorder)),
                      ]).animate().fadeIn(delay: 800.ms),

                      const SizedBox(height: 20),

                      // ── Divider ─────────────────────────────────────
                      const Row(children: [
                        Expanded(child: Divider(color: AppColors.glassBorder)),
                        Padding(
                          padding: EdgeInsets.symmetric(horizontal: 12),
                          child: Text('or', style: TextStyle(
                              color: AppColors.textMuted, fontSize: 13)),
                        ),
                        Expanded(child: Divider(color: AppColors.glassBorder)),
                      ]).animate().fadeIn(delay: 800.ms),

                      const SizedBox(height: 16),

                      // ── Sign Up button ───────────────────────────────
                      SizedBox(
                        width: double.infinity,
                        child: GestureDetector(
                          onTap: () => context.go('/register'),
                          child: Container(
                            height: 54,
                            decoration: BoxDecoration(
                              borderRadius: BorderRadius.circular(14),
                              border: Border.all(color: AppColors.neon.withValues(alpha: 0.6), width: 1.5),
                              gradient: LinearGradient(colors: [
                                AppColors.neon.withValues(alpha: 0.08),
                                AppColors.neonDim.withValues(alpha: 0.04),
                              ]),
                            ),
                            child: const Row(
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: [
                                Icon(Icons.person_add_outlined,
                                    color: AppColors.neon, size: 18),
                                SizedBox(width: 10),
                                Text('Create New Account',
                                  style: TextStyle(
                                    color: AppColors.neon,
                                    fontWeight: FontWeight.w700,
                                    fontSize: 15,
                                    letterSpacing: 0.3,
                                  )),
                              ],
                            ),
                          ),
                        ),
                      ).animate().fadeIn(delay: 900.ms).slideY(begin: 0.2),

                      const SizedBox(height: 16),

                      // ── Already have account ─────────────────────────
                      Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          const Text("New to NOVA?  ",
                              style: TextStyle(color: AppColors.textMuted, fontSize: 13)),
                          GestureDetector(
                            onTap: () => context.go('/register'),
                            child: const Text('Sign up for free',
                              style: TextStyle(color: AppColors.neon,
                                  fontSize: 13, fontWeight: FontWeight.w600)),
                          ),
                        ],
                      ).animate().fadeIn(delay: 1000.ms),

                      const SizedBox(height: 24),
                    ],
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

// ═══════════════════════════════════════════════════════════════════
//  REGISTER SCREEN
// ═══════════════════════════════════════════════════════════════════
class RegisterScreen extends ConsumerStatefulWidget {
  const RegisterScreen({super.key});

  @override
  ConsumerState<RegisterScreen> createState() => _RegisterScreenState();
}

class _RegisterScreenState extends ConsumerState<RegisterScreen>
    with TickerProviderStateMixin {
  final _formKey                  = GlobalKey<FormState>();
  final _nameController           = TextEditingController();
  final _emailController          = TextEditingController();
  final _passwordController       = TextEditingController();
  final _confirmPasswordController = TextEditingController();
  bool _isLoading         = false;
  bool _obscurePassword   = true;
  bool _obscureConfirm    = true;
  bool _isAdmin           = false;

  late final AnimationController _bgCtrl;
  late final AnimationController _auroraCtrl;
  late final AnimationController _pulseCtrl;

  @override
  void initState() {
    super.initState();
    _bgCtrl     = AnimationController(vsync: this, duration: const Duration(seconds: 20))..repeat();
    _auroraCtrl = AnimationController(vsync: this, duration: const Duration(seconds: 7))..repeat();
    _pulseCtrl  = AnimationController(vsync: this, duration: const Duration(seconds: 2))..repeat(reverse: true);
  }

  @override
  void dispose() {
    _bgCtrl.dispose(); _auroraCtrl.dispose(); _pulseCtrl.dispose();
    _nameController.dispose(); _emailController.dispose();
    _passwordController.dispose(); _confirmPasswordController.dispose();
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
          content: Text('Registration failed: ${e.toString()}'),
          backgroundColor: AppColors.error,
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
          // Aurora
          AnimatedBuilder(
            animation: _auroraCtrl,
            builder: (_, __) => CustomPaint(
                painter: AuroraGlowPainter(_auroraCtrl.value), size: size),
          ),
          // Grid
          AnimatedBuilder(
            animation: _bgCtrl,
            builder: (_, __) => CustomPaint(
                painter: GridBgPainter(_bgCtrl.value), size: size),
          ),

          SafeArea(
            child: SingleChildScrollView(
              padding: const EdgeInsets.symmetric(horizontal: 28, vertical: 20),
              child: Form(
                key: _formKey,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // ── NOVA Logo Hero ───────────────────────────────
                    Center(
                      child: Column(
                        children: [
                          // Pulsing logo circle
                          AnimatedBuilder(
                            animation: _pulseCtrl,
                            builder: (_, child) => Container(
                              width: 80, height: 80,
                              decoration: BoxDecoration(
                                shape: BoxShape.circle,
                                gradient: AppColors.gradientNeon,
                                boxShadow: [BoxShadow(
                                  color: AppColors.neon.withValues(
                                      alpha: 0.25 + _pulseCtrl.value * 0.3),
                                  blurRadius: 28 + _pulseCtrl.value * 18,
                                  spreadRadius: 2,
                                )],
                              ),
                              child: child,
                            ),
                            child: const Icon(Icons.bolt_rounded, color: AppColors.bg, size: 40),
                          ).animate().scale(
                              begin: const Offset(0.3, 0.3),
                              duration: 700.ms,
                              curve: Curves.elasticOut)
                            .fadeIn(duration: 400.ms),

                          const SizedBox(height: 14),

                          // NOVA wordmark
                          ShaderMask(
                            shaderCallback: (b) => AppColors.gradientNeon.createShader(b),
                            child: const Text('NOVA',
                              style: TextStyle(fontSize: 40, fontWeight: FontWeight.w900,
                                  letterSpacing: 14, color: Colors.white),
                            ),
                          ).animate().fadeIn(delay: 200.ms).slideY(begin: 0.3, end: 0),

                          const SizedBox(height: 4),
                          const Text('NEXT-GEN COMMERCE',
                            style: TextStyle(color: AppColors.textMuted, fontSize: 10,
                                letterSpacing: 4, fontWeight: FontWeight.w600),
                          ).animate().fadeIn(delay: 300.ms),
                        ],
                      ),
                    ).animate().fadeIn(duration: 400.ms),

                    const SizedBox(height: 28),

                    // ── Welcome heading ──────────────────────────────
                    ShaderMask(
                      shaderCallback: (b) => AppColors.gradientNeon.createShader(b),
                      child: const Text('Welcome to NOVA',
                        style: TextStyle(fontSize: 30, fontWeight: FontWeight.w900,
                            letterSpacing: -0.5, color: Colors.white)),
                    ).animate().fadeIn(delay: 350.ms).slideX(begin: -0.1),
                    const SizedBox(height: 6),
                    const Text('Create your account and start shopping',
                      style: TextStyle(color: AppColors.textSecondary, fontSize: 14),
                    ).animate().fadeIn(delay: 420.ms),

                    // ── Back button (top-left) ───────────────────────
                    Padding(
                      padding: const EdgeInsets.only(top: 8),
                      child: GestureDetector(
                        onTap: () => context.go('/login'),
                        child: const Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Icon(Icons.arrow_back_ios_new_rounded,
                                color: AppColors.textMuted, size: 13),
                            SizedBox(width: 4),
                            Text('Back to Sign In',
                              style: TextStyle(color: AppColors.textMuted,
                                  fontSize: 13, fontWeight: FontWeight.w500)),
                          ],
                        ),
                      ).animate().fadeIn(delay: 500.ms),
                    ),

                    const SizedBox(height: 28),

                    // ── Form card ────────────────────────────────────
                    GlassCard(
                      padding: const EdgeInsets.all(24),
                      child: Column(
                        children: [
                          NeonTextField(
                            controller: _nameController,
                            label: 'Full name',
                            icon: Icons.person_outline_rounded,
                            action: TextInputAction.next,
                            validator: (v) => (v == null || v.isEmpty) ? 'Name required' : null,
                          ).animate().fadeIn(delay: 300.ms),

                          const SizedBox(height: 14),

                          NeonTextField(
                            controller: _emailController,
                            label: 'Email address',
                            icon: Icons.alternate_email_rounded,
                            type: TextInputType.emailAddress,
                            action: TextInputAction.next,
                            validator: (v) {
                              if (v == null || v.isEmpty) return 'Email required';
                              if (!v.contains('@')) return 'Enter valid email';
                              return null;
                            },
                          ).animate().fadeIn(delay: 380.ms),

                          const SizedBox(height: 14),

                          NeonTextField(
                            controller: _passwordController,
                            label: 'Password',
                            icon: Icons.lock_outline_rounded,
                            obscure: _obscurePassword,
                            action: TextInputAction.next,
                            suffixIcon: IconButton(
                              icon: Icon(
                                _obscurePassword
                                    ? Icons.visibility_outlined
                                    : Icons.visibility_off_outlined,
                                color: AppColors.textSecondary, size: 20,
                              ),
                              onPressed: () =>
                                  setState(() => _obscurePassword = !_obscurePassword),
                            ),
                            validator: (v) {
                              if (v == null || v.isEmpty) return 'Password required';
                              if (v.length < 6) return 'Min 6 characters';
                              return null;
                            },
                          ).animate().fadeIn(delay: 460.ms),

                          const SizedBox(height: 14),

                          NeonTextField(
                            controller: _confirmPasswordController,
                            label: 'Confirm password',
                            icon: Icons.lock_outline_rounded,
                            obscure: _obscureConfirm,
                            action: TextInputAction.done,
                            onFieldSubmitted: (_) => _handleRegister(),
                            suffixIcon: IconButton(
                              icon: Icon(
                                _obscureConfirm
                                    ? Icons.visibility_outlined
                                    : Icons.visibility_off_outlined,
                                color: AppColors.textSecondary, size: 20,
                              ),
                              onPressed: () =>
                                  setState(() => _obscureConfirm = !_obscureConfirm),
                            ),
                            validator: (v) {
                              if (v == null || v.isEmpty) return 'Confirm password';
                              if (v != _passwordController.text) return 'Passwords do not match';
                              return null;
                            },
                          ).animate().fadeIn(delay: 540.ms),

                          const SizedBox(height: 16),

                          // Admin toggle
                          GestureDetector(
                            onTap: () => setState(() => _isAdmin = !_isAdmin),
                            child: AnimatedContainer(
                              duration: const Duration(milliseconds: 200),
                              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                              decoration: BoxDecoration(
                                borderRadius: BorderRadius.circular(12),
                                border: Border.all(
                                  color: _isAdmin ? AppColors.neon : AppColors.glassBorder,
                                ),
                                color: _isAdmin ? AppColors.neonSubtle : Colors.transparent,
                              ),
                              child: Row(
                                children: [
                                  AnimatedContainer(
                                    duration: const Duration(milliseconds: 200),
                                    width: 22, height: 22,
                                    decoration: BoxDecoration(
                                      borderRadius: BorderRadius.circular(6),
                                      color: _isAdmin ? AppColors.neon : AppColors.surface,
                                      border: Border.all(
                                        color: _isAdmin ? AppColors.neon : AppColors.glassBorder,
                                      ),
                                    ),
                                    child: _isAdmin
                                        ? const Icon(Icons.check, color: AppColors.bg, size: 14)
                                        : null,
                                  ),
                                  const SizedBox(width: 12),
                                  const Expanded(
                                    child: Column(
                                      crossAxisAlignment: CrossAxisAlignment.start,
                                      children: [
                                        Text('Register as Admin',
                                          style: TextStyle(color: AppColors.textPrimary,
                                              fontWeight: FontWeight.w600, fontSize: 14)),
                                        Text('Grants product management access',
                                          style: TextStyle(color: AppColors.textSecondary, fontSize: 11)),
                                      ],
                                    ),
                                  ),
                                  Icon(Icons.shield_outlined,
                                    color: _isAdmin ? AppColors.neon : AppColors.textMuted, size: 18),
                                ],
                              ),
                            ),
                          ).animate().fadeIn(delay: 600.ms),
                        ],
                      ),
                    ).animate().fadeIn(delay: 240.ms).slideY(begin: 0.12),

                    const SizedBox(height: 20),

                    // Create account button
                    SizedBox(
                      width: double.infinity,
                      child: NeonButton(
                        label: 'Create Account',
                        isLoading: _isLoading,
                        onTap: _isLoading ? null : _handleRegister,
                        icon: const Icon(Icons.bolt_rounded, color: AppColors.bg, size: 18),
                      ),
                    ).animate().fadeIn(delay: 700.ms).slideY(begin: 0.15),

                    const SizedBox(height: 24),

                    const SizedBox(height: 16),

                    // ── Sign In button ───────────────────────────────
                    SizedBox(
                      width: double.infinity,
                      child: GestureDetector(
                        onTap: () => context.go('/login'),
                        child: Container(
                          height: 50,
                          decoration: BoxDecoration(
                            borderRadius: BorderRadius.circular(14),
                            border: Border.all(color: AppColors.glassBorder, width: 1.5),
                            color: AppColors.surface,
                          ),
                          child: const Row(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              Icon(Icons.login_rounded,
                                  color: AppColors.textSecondary, size: 17),
                              SizedBox(width: 8),
                              Text('Already have an account? Sign In',
                                style: TextStyle(
                                  color: AppColors.textSecondary,
                                  fontWeight: FontWeight.w600,
                                  fontSize: 14,
                                )),
                            ],
                          ),
                        ),
                      ),
                    ).animate().fadeIn(delay: 850.ms),

                    const SizedBox(height: 28),
                  ],
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

// ─── Small helper widget ─────────────────────────────────────────────────────
class _GlassIconButton extends StatelessWidget {
  final IconData icon;
  final VoidCallback onTap;
  const _GlassIconButton({required this.icon, required this.onTap});

  @override
  Widget build(BuildContext context) => GestureDetector(
    onTap: onTap,
    child: Container(
      width: 42, height: 42,
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: AppColors.glassBorder),
        color: AppColors.surface,
      ),
      child: Icon(icon, color: AppColors.neon, size: 16),
    ),
  );
}