import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:flutter_animate/flutter_animate.dart';
import '../../providers/auth_provider.dart';
import '../../../core/theme/app_theme.dart';

// ═══════════════════════════════════════════════════════════════════
//  PROFILE SCREEN — Futuristic / Glassmorphic
// ═══════════════════════════════════════════════════════════════════
class ProfileScreen extends ConsumerStatefulWidget {
  const ProfileScreen({super.key});

  @override
  ConsumerState<ProfileScreen> createState() => _ProfileScreenState();
}

class _ProfileScreenState extends ConsumerState<ProfileScreen>
    with TickerProviderStateMixin {
  late final AnimationController _bgCtrl;
  late final AnimationController _orbitCtrl;
  late final AnimationController _auroraCtrl;
  late final AnimationController _pulseCtrl;

  @override
  void initState() {
    super.initState();
    _bgCtrl     = AnimationController(vsync: this, duration: const Duration(seconds: 20))..repeat();
    _orbitCtrl  = AnimationController(vsync: this, duration: const Duration(seconds: 6))..repeat();
    _auroraCtrl = AnimationController(vsync: this, duration: const Duration(seconds: 7))..repeat();
    _pulseCtrl  = AnimationController(vsync: this, duration: const Duration(seconds: 2))..repeat(reverse: true);
  }

  @override
  void dispose() {
    _bgCtrl.dispose(); _orbitCtrl.dispose();
    _auroraCtrl.dispose(); _pulseCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final userAsync = ref.watch(currentUserProvider);
    final size = MediaQuery.of(context).size;

    return Scaffold(
      backgroundColor: AppColors.bg,
      body: Stack(
        children: [
          // ── Aurora glow ──────────────────────────────────────────
          AnimatedBuilder(
            animation: _auroraCtrl,
            builder: (_, __) => CustomPaint(
              painter: AuroraGlowPainter(_auroraCtrl.value), size: size),
          ),

          // ── Grid ─────────────────────────────────────────────────
          AnimatedBuilder(
            animation: _bgCtrl,
            builder: (_, __) => CustomPaint(
              painter: GridBgPainter(_bgCtrl.value), size: size),
          ),

          // ── Orbit ring around avatar ──────────────────────────────
          userAsync.when(
            data: (user) {
              if (user == null) return const SizedBox.shrink();
              return AnimatedBuilder(
                animation: _orbitCtrl,
                builder: (_, __) => SizedBox(
                  width: size.width,
                  height: 310,
                  child: CustomPaint(
                    painter: OrbitRingPainter(
                      _orbitCtrl.value,
                      center: Offset(size.width / 2, 190),
                      radius: 68,
                    ),
                  ),
                ),
              );
            },
            loading: () => const SizedBox.shrink(),
            error: (_, __) => const SizedBox.shrink(),
          ),

          // ── Main content ──────────────────────────────────────────
          SafeArea(
            child: userAsync.when(
              data: (user) {
                if (user == null) {
                  return Center(
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        const Icon(Icons.person_off_outlined,
                            color: AppColors.textMuted, size: 64),
                        const SizedBox(height: 16),
                        const Text('Not logged in',
                            style: TextStyle(color: AppColors.textSecondary, fontSize: 16)),
                        const SizedBox(height: 20),
                        NeonButton(
                          label: 'Sign In',
                          onTap: () => context.go('/login'),
                          icon: const Icon(Icons.arrow_forward_rounded,
                              color: AppColors.bg, size: 18),
                        ),
                      ],
                    ),
                  );
                }

                final initials = (user.fullName?.isNotEmpty == true
                    ? user.fullName![0]
                    : user.email[0]).toUpperCase();
                final isAdmin = user.role == 'admin';

                return CustomScrollView(
                  slivers: [
                    // ── Header sliver ──────────────────────────────────
                    SliverToBoxAdapter(
                      child: _ProfileHeader(
                        initials: initials,
                        fullName: user.fullName ?? 'User',
                        email: user.email,
                        isAdmin: isAdmin,
                        pulseCtrl: _pulseCtrl,
                      ),
                    ),

                    // ── Stats row ──────────────────────────────────────
                    SliverToBoxAdapter(
                      child: Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 20),
                        child: _StatsRow(isAdmin: isAdmin),
                      ),
                    ),

                    const SliverToBoxAdapter(child: SizedBox(height: 24)),

                    // ── Info card ──────────────────────────────────────
                    SliverToBoxAdapter(
                      child: Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 20),
                        child: GlassCard(
                          padding: const EdgeInsets.all(22),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              const _SectionLabel('Account Information'),
                              const SizedBox(height: 16),
                              _InfoTile(
                                icon: Icons.person_outline_rounded,
                                label: 'Full Name',
                                value: user.fullName ?? 'Not set',
                              ),
                              const _NeonDivider(),
                              _InfoTile(
                                icon: Icons.alternate_email_rounded,
                                label: 'Email',
                                value: user.email,
                              ),
                              const _NeonDivider(),
                              _InfoTile(
                                icon: isAdmin
                                    ? Icons.shield_outlined
                                    : Icons.person_outline_rounded,
                                label: 'Role',
                                value: user.role.toUpperCase(),
                                valueColor: isAdmin ? AppColors.neon : AppColors.cyan,
                              ),
                            ],
                          ),
                        ).animate().fadeIn(delay: 300.ms).slideY(begin: 0.1),
                      ),
                    ),

                    const SliverToBoxAdapter(child: SizedBox(height: 16)),

                    // ── Action buttons ─────────────────────────────────
                    SliverToBoxAdapter(
                      child: Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 20),
                        child: Column(
                          children: [
                            _ActionTile(
                              icon: Icons.edit_outlined,
                              label: 'Edit Profile',
                              subtitle: 'Update your personal details',
                              delay: 400,
                              onTap: () => ScaffoldMessenger.of(context).showSnackBar(
                                const SnackBar(content: Text('Edit profile coming soon!')),
                              ),
                            ),
                            const SizedBox(height: 10),
                            _ActionTile(
                              icon: Icons.receipt_long_outlined,
                              label: 'My Orders',
                              subtitle: 'Track your purchase history',
                              delay: 480,
                              onTap: () => context.push('/orders'),
                            ),
                            const SizedBox(height: 10),
                            if (isAdmin) ...[
                              _ActionTile(
                                icon: Icons.dashboard_outlined,
                                label: 'Admin Dashboard',
                                subtitle: 'Manage products & orders',
                                delay: 560,
                                accentColor: AppColors.cyan,
                                onTap: () => context.push('/admin'),
                              ),
                              const SizedBox(height: 10),
                            ],
                            _ActionTile(
                              icon: Icons.notifications_outlined,
                              label: 'Notifications',
                              subtitle: 'Manage your preferences',
                              delay: 560,
                              onTap: () => ScaffoldMessenger.of(context).showSnackBar(
                                const SnackBar(content: Text('Notifications coming soon!')),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),

                    const SliverToBoxAdapter(child: SizedBox(height: 16)),

                    // ── Sign out ───────────────────────────────────────
                    SliverToBoxAdapter(
                      child: Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 20),
                        child: GestureDetector(
                          onTap: () => _confirmSignOut(context, ref),
                          child: Container(
                            height: 54,
                            decoration: BoxDecoration(
                              borderRadius: BorderRadius.circular(14),
                              border: Border.all(color: AppColors.error.withValues(alpha: 0.4)),
                              color: AppColors.error.withValues(alpha: 0.06),
                            ),
                            child: Row(
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: [
                                Icon(Icons.logout_rounded,
                                    color: AppColors.error.withValues(alpha: 0.8), size: 18),
                                const SizedBox(width: 10),
                                Text('Sign Out',
                                  style: TextStyle(
                                    color: AppColors.error.withValues(alpha: 0.8),
                                    fontWeight: FontWeight.w700, fontSize: 15,
                                  )),
                              ],
                            ),
                          ),
                        ).animate().fadeIn(delay: 650.ms),
                      ),
                    ),

                    const SliverToBoxAdapter(child: SizedBox(height: 32)),
                  ],
                );
              },
              loading: () => const Center(
                child: CircularProgressIndicator(color: AppColors.neon, strokeWidth: 2),
              ),
              error: (e, _) => Center(
                child: Text('Error: $e',
                    style: const TextStyle(color: AppColors.error)),
              ),
            ),
          ),

          // ── Custom AppBar ─────────────────────────────────────────
          SafeArea(
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
              child: Row(
                children: [
                  GestureDetector(
                    onTap: () => context.pop(),
                    child: Container(
                      width: 40, height: 40,
                      decoration: BoxDecoration(
                        borderRadius: BorderRadius.circular(12),
                        border: Border.all(color: AppColors.glassBorder),
                        color: AppColors.surface,
                      ),
                      child: const Icon(Icons.arrow_back_ios_new_rounded,
                          color: AppColors.neon, size: 15),
                    ),
                  ),
                  const SizedBox(width: 16),
                  ShaderMask(
                    shaderCallback: (b) => AppColors.gradientNeon.createShader(b),
                    child: const Text('Profile',
                      style: TextStyle(fontSize: 20, fontWeight: FontWeight.w700,
                          letterSpacing: -0.5, color: Colors.white)),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Future<void> _confirmSignOut(BuildContext context, WidgetRef ref) async {
    final confirm = await showDialog<bool>(
      context: context,
      builder: (ctx) => Dialog(
        backgroundColor: AppColors.surface,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        child: Padding(
          padding: const EdgeInsets.all(28),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Container(
                width: 56, height: 56,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: AppColors.error.withValues(alpha: 0.1),
                  border: Border.all(color: AppColors.error.withValues(alpha: 0.3)),
                ),
                child: const Icon(Icons.logout_rounded, color: AppColors.error, size: 26),
              ),
              const SizedBox(height: 16),
              const Text('Sign Out?',
                style: TextStyle(color: AppColors.textPrimary,
                    fontSize: 20, fontWeight: FontWeight.w700)),
              const SizedBox(height: 8),
              const Text('Are you sure you want to sign out?',
                textAlign: TextAlign.center,
                style: TextStyle(color: AppColors.textSecondary, fontSize: 14)),
              const SizedBox(height: 24),
              Row(
                children: [
                  Expanded(
                    child: GestureDetector(
                      onTap: () => Navigator.pop(ctx, false),
                      child: Container(
                        height: 46,
                        decoration: BoxDecoration(
                          borderRadius: BorderRadius.circular(12),
                          border: Border.all(color: AppColors.glassBorder),
                          color: AppColors.surfaceHigh,
                        ),
                        child: const Center(
                          child: Text('Cancel',
                            style: TextStyle(color: AppColors.textPrimary,
                                fontWeight: FontWeight.w600)),
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: GestureDetector(
                      onTap: () => Navigator.pop(ctx, true),
                      child: Container(
                        height: 46,
                        decoration: BoxDecoration(
                          borderRadius: BorderRadius.circular(12),
                          color: AppColors.error,
                        ),
                        child: const Center(
                          child: Text('Sign Out',
                            style: TextStyle(color: Colors.white,
                                fontWeight: FontWeight.w700)),
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );

    if (confirm == true && context.mounted) {
      await ref.read(currentUserProvider.notifier).signOut();
      if (context.mounted) context.go('/login');
    }
  }
}

// ─── Profile Header ──────────────────────────────────────────────────────────
class _ProfileHeader extends StatelessWidget {
  final String initials;
  final String fullName;
  final String email;
  final bool isAdmin;
  final AnimationController pulseCtrl;

  const _ProfileHeader({
    required this.initials, required this.fullName,
    required this.email, required this.isAdmin,
    required this.pulseCtrl,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.fromLTRB(20, 80, 20, 28),
      child: Column(
        children: [
          // Avatar with animated ring
          AnimatedBuilder(
            animation: pulseCtrl,
            builder: (_, child) => Stack(
              alignment: Alignment.center,
              children: [
                // Outer pulse ring
                Container(
                  width: 116 + pulseCtrl.value * 6,
                  height: 116 + pulseCtrl.value * 6,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    border: Border.all(
                      color: AppColors.neon.withValues(alpha: 0.2 + pulseCtrl.value * 0.2),
                      width: 1,
                    ),
                  ),
                ),
                // Inner glow ring
                Container(
                  width: 104,
                  height: 104,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    gradient: LinearGradient(
                      colors: [
                        AppColors.neon.withValues(alpha: 0.3),
                        AppColors.neonDim.withValues(alpha: 0.3),
                      ],
                      begin: Alignment.topLeft,
                      end: Alignment.bottomRight,
                    ),
                  ),
                ),
                child!,
              ],
            ),
            child: Container(
              width: 92, height: 92,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                gradient: AppColors.gradientNeon,
                boxShadow: [
                  BoxShadow(color: AppColors.neon.withValues(alpha: 0.35),
                      blurRadius: 24, spreadRadius: 2),
                ],
              ),
              child: Center(
                child: Text(initials,
                  style: const TextStyle(fontSize: 38, color: AppColors.bg,
                      fontWeight: FontWeight.w900, letterSpacing: -1)),
              ),
            ),
          ).animate().scale(begin: const Offset(0.4, 0.4), duration: 700.ms, curve: Curves.elasticOut),

          const SizedBox(height: 18),

          Text(fullName,
            style: const TextStyle(color: AppColors.textPrimary, fontSize: 24,
                fontWeight: FontWeight.w700, letterSpacing: -0.5),
          ).animate().fadeIn(delay: 200.ms).slideY(begin: 0.2),

          const SizedBox(height: 4),

          Text(email,
            style: const TextStyle(color: AppColors.textSecondary, fontSize: 14),
          ).animate().fadeIn(delay: 280.ms),

          const SizedBox(height: 12),

          // Role badge
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 6),
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(20),
              border: Border.all(
                color: isAdmin
                    ? AppColors.neon.withValues(alpha: 0.5)
                    : AppColors.cyan.withValues(alpha: 0.4),
              ),
              gradient: LinearGradient(colors: [
                isAdmin
                    ? AppColors.neon.withValues(alpha: 0.12)
                    : AppColors.cyan.withValues(alpha: 0.1),
                Colors.transparent,
              ]),
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Icon(isAdmin ? Icons.shield_outlined : Icons.person_outline_rounded,
                    color: isAdmin ? AppColors.neon : AppColors.cyan, size: 13),
                const SizedBox(width: 6),
                Text(
                  isAdmin ? 'Administrator' : 'Customer',
                  style: TextStyle(
                    color: isAdmin ? AppColors.neon : AppColors.cyan,
                    fontSize: 12, fontWeight: FontWeight.w700, letterSpacing: 0.5,
                  ),
                ),
              ],
            ),
          ).animate().fadeIn(delay: 350.ms).scale(begin: const Offset(0.8, 0.8)),
        ],
      ),
    );
  }
}

// ─── Stats Row ────────────────────────────────────────────────────────────────
class _StatsRow extends StatelessWidget {
  final bool isAdmin;
  const _StatsRow({required this.isAdmin});

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        const _StatCard(label: 'Orders', value: '12', icon: Icons.receipt_long_outlined,
            delay: 400),
        const SizedBox(width: 10),
        const _StatCard(label: 'Wishlist', value: '5', icon: Icons.favorite_outline_rounded,
            delay: 460),
        const SizedBox(width: 10),
        _StatCard(label: isAdmin ? 'Products' : 'Reviews', value: isAdmin ? '48' : '3',
            icon: isAdmin ? Icons.inventory_2_outlined : Icons.star_outline_rounded,
            delay: 520),
      ],
    );
  }
}

class _StatCard extends StatelessWidget {
  final String label;
  final String value;
  final IconData icon;
  final int delay;

  const _StatCard({
    required this.label, required this.value,
    required this.icon, required this.delay,
  });

  @override
  Widget build(BuildContext context) {
    return Expanded(
      child: GlassCard(
        padding: const EdgeInsets.symmetric(vertical: 16),
        radius: 16,
        child: Column(
          children: [
            Icon(icon, color: AppColors.neon, size: 20),
            const SizedBox(height: 8),
            ShaderMask(
              shaderCallback: (b) => AppColors.gradientNeon.createShader(b),
              child: Text(value,
                style: const TextStyle(color: Colors.white,
                    fontSize: 20, fontWeight: FontWeight.w800)),
            ),
            const SizedBox(height: 2),
            Text(label,
              style: const TextStyle(color: AppColors.textSecondary, fontSize: 11)),
          ],
        ),
      ).animate().fadeIn(delay: Duration(milliseconds: delay)).slideY(begin: 0.2),
    );
  }
}

// ─── Action Tile ─────────────────────────────────────────────────────────────
class _ActionTile extends StatefulWidget {
  final IconData icon;
  final String label;
  final String subtitle;
  final VoidCallback onTap;
  final int delay;
  final Color? accentColor;

  const _ActionTile({
    required this.icon, required this.label,
    required this.subtitle, required this.onTap,
    required this.delay, this.accentColor,
  });

  @override
  State<_ActionTile> createState() => _ActionTileState();
}

class _ActionTileState extends State<_ActionTile> {
  bool _pressed = false;

  @override
  Widget build(BuildContext context) {
    final accent = widget.accentColor ?? AppColors.neon;
    return GestureDetector(
      onTapDown: (_) => setState(() => _pressed = true),
      onTapUp: (_) { setState(() => _pressed = false); widget.onTap(); },
      onTapCancel: () => setState(() => _pressed = false),
      child: AnimatedScale(
        scale: _pressed ? 0.97 : 1.0,
        duration: const Duration(milliseconds: 100),
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 14),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(16),
            gradient: AppColors.gradientGlass,
            border: Border.all(color: AppColors.glassBorder),
          ),
          child: Row(
            children: [
              Container(
                width: 40, height: 40,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: accent.withValues(alpha: 0.12),
                  border: Border.all(color: accent.withValues(alpha: 0.3)),
                ),
                child: Icon(widget.icon, color: accent, size: 18),
              ),
              const SizedBox(width: 14),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(widget.label,
                      style: const TextStyle(color: AppColors.textPrimary,
                          fontWeight: FontWeight.w600, fontSize: 14)),
                    const SizedBox(height: 2),
                    Text(widget.subtitle,
                      style: const TextStyle(
                          color: AppColors.textSecondary, fontSize: 12)),
                  ],
                ),
              ),
              const Icon(Icons.arrow_forward_ios_rounded,
                  color: AppColors.textMuted, size: 14),
            ],
          ),
        ),
      ),
    ).animate().fadeIn(delay: Duration(milliseconds: widget.delay)).slideX(begin: 0.06);
  }
}

// ─── Info Tile ───────────────────────────────────────────────────────────────
class _InfoTile extends StatelessWidget {
  final IconData icon;
  final String label;
  final String value;
  final Color? valueColor;

  const _InfoTile({
    required this.icon, required this.label,
    required this.value, this.valueColor,
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 10),
      child: Row(
        children: [
          Container(
            width: 36, height: 36,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              color: AppColors.neonSubtle,
              border: Border.all(color: AppColors.glassBorder),
            ),
            child: Icon(icon, color: AppColors.neonDim, size: 16),
          ),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(label,
                  style: const TextStyle(color: AppColors.textMuted,
                      fontSize: 11, fontWeight: FontWeight.w500)),
                const SizedBox(height: 3),
                Text(value,
                  style: TextStyle(
                    color: valueColor ?? AppColors.textPrimary,
                    fontSize: 15, fontWeight: FontWeight.w600,
                  )),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

// ─── Section Label ────────────────────────────────────────────────────────────
class _SectionLabel extends StatelessWidget {
  final String text;
  const _SectionLabel(this.text);

  @override
  Widget build(BuildContext context) => Row(
    children: [
      Container(width: 3, height: 14,
          decoration: BoxDecoration(
              color: AppColors.neon, borderRadius: BorderRadius.circular(2))),
      const SizedBox(width: 8),
      Text(text,
        style: const TextStyle(color: AppColors.textPrimary,
            fontSize: 15, fontWeight: FontWeight.w700, letterSpacing: -0.2)),
    ],
  );
}

// ─── Neon Divider ─────────────────────────────────────────────────────────────
class _NeonDivider extends StatelessWidget {
  const _NeonDivider();

  @override
  Widget build(BuildContext context) => Container(
    height: 1,
    margin: const EdgeInsets.symmetric(vertical: 2),
    decoration: const BoxDecoration(
      gradient: LinearGradient(colors: [
        Colors.transparent,
        AppColors.glassBorder,
        Colors.transparent,
      ]),
    ),
  );
}