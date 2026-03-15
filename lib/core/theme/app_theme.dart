import 'dart:math' as math;
import 'package:flutter/material.dart';

// ═══════════════════════════════════════════════════════════════════
//  NOVA Design System — Futuristic · Glassmorphic · Emerald · Dark
// ═══════════════════════════════════════════════════════════════════

class AppColors {
  // ── Backgrounds ──────────────────────────────────────────────────
  static const bg          = Color(0xFF060B12);
  static const surface     = Color(0xFF0D1626);
  static const surfaceHigh = Color(0xFF132035);

  // ── Neon Emerald / Mint ──────────────────────────────────────────
  static const neon        = Color(0xFF39FF9A);
  static const neonDim     = Color(0xFF00C97A);
  static const neonGlow    = Color(0x4039FF9A);
  static const neonSubtle  = Color(0x1439FF9A);

  // ── Cyan accent ──────────────────────────────────────────────────
  static const cyan        = Color(0xFF00E5FF);
  static const cyanGlow    = Color(0x3000E5FF);

  // ── Glass ────────────────────────────────────────────────────────
  static const glassBorder = Color(0x2839FF9A);
  static const glassFill   = Color(0x0D39FF9A);

  // ── Text ─────────────────────────────────────────────────────────
  static const textPrimary   = Color(0xFFE8FFF5);
  static const textSecondary = Color(0xFF7AADA0);
  static const textMuted     = Color(0xFF2D4A42);

  // ── Semantic ──────────────────────────────────────────────────────
  static const error   = Color(0xFFFF4D6A);
  static const warning = Color(0xFFFFD166);
  static const success = Color(0xFF39FF9A);

  // ── Gradients ────────────────────────────────────────────────────
  static const gradientNeon = LinearGradient(
    begin: Alignment.topLeft, end: Alignment.bottomRight,
    colors: [neon, neonDim],
  );
  static const gradientGlass = LinearGradient(
    begin: Alignment.topLeft, end: Alignment.bottomRight,
    colors: [Color(0x1A39FF9A), Color(0x0800C97A)],
  );
  static const gradientCard = LinearGradient(
    begin: Alignment.topLeft, end: Alignment.bottomRight,
    colors: [Color(0xFF0D1626), Color(0xFF0A1220)],
  );
}

// ─── Theme ────────────────────────────────────────────────────────
class AppTheme {
  static ThemeData get darkTheme {
    return ThemeData(
      useMaterial3: true,
      brightness: Brightness.dark,
      scaffoldBackgroundColor: AppColors.bg,
      colorScheme: const ColorScheme.dark(
        primary: AppColors.neon,
        secondary: AppColors.cyan,
        surface: AppColors.surface,
        error: AppColors.error,
        onPrimary: AppColors.bg,
        onSurface: AppColors.textPrimary,
      ),
      textTheme: const TextTheme(
        displayLarge:   TextStyle(color: AppColors.textPrimary, fontWeight: FontWeight.w800, letterSpacing: -2),
        headlineLarge:  TextStyle(color: AppColors.textPrimary, fontWeight: FontWeight.w700, letterSpacing: -1),
        headlineMedium: TextStyle(color: AppColors.textPrimary, fontWeight: FontWeight.w600, letterSpacing: -0.5),
        titleLarge:     TextStyle(color: AppColors.textPrimary, fontWeight: FontWeight.w600),
        bodyLarge:      TextStyle(color: AppColors.textPrimary),
        bodyMedium:     TextStyle(color: AppColors.textSecondary),
        bodySmall:      TextStyle(color: AppColors.textMuted),
      ),
      appBarTheme: const AppBarTheme(
        backgroundColor: Colors.transparent, elevation: 0, centerTitle: false,
        iconTheme: IconThemeData(color: AppColors.neon),
        titleTextStyle: TextStyle(color: AppColors.textPrimary, fontSize: 20,
            fontWeight: FontWeight.w700, letterSpacing: -0.5),
      ),
      inputDecorationTheme: InputDecorationTheme(
        filled: true, fillColor: AppColors.surface,
        labelStyle: const TextStyle(color: AppColors.textSecondary, fontSize: 14),
        hintStyle: const TextStyle(color: AppColors.textMuted),
        prefixIconColor: AppColors.neonDim,
        suffixIconColor: AppColors.textSecondary,
        contentPadding: const EdgeInsets.symmetric(horizontal: 18, vertical: 16),
        border: OutlineInputBorder(borderRadius: BorderRadius.circular(14),
            borderSide: const BorderSide(color: AppColors.glassBorder)),
        enabledBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(14),
            borderSide: const BorderSide(color: AppColors.glassBorder)),
        focusedBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(14),
            borderSide: const BorderSide(color: AppColors.neon, width: 1.5)),
        errorBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(14),
            borderSide: const BorderSide(color: AppColors.error)),
        focusedErrorBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(14),
            borderSide: const BorderSide(color: AppColors.error, width: 1.5)),
        errorStyle: const TextStyle(color: AppColors.error, fontSize: 11),
      ),
      elevatedButtonTheme: ElevatedButtonThemeData(
        style: ElevatedButton.styleFrom(
          backgroundColor: AppColors.neon, foregroundColor: AppColors.bg,
          elevation: 0, padding: const EdgeInsets.symmetric(vertical: 16, horizontal: 24),
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
          textStyle: const TextStyle(fontWeight: FontWeight.w800, fontSize: 15, letterSpacing: 0.5),
        ),
      ),
      outlinedButtonTheme: OutlinedButtonThemeData(
        style: OutlinedButton.styleFrom(
          foregroundColor: AppColors.neon, side: const BorderSide(color: AppColors.neon),
          padding: const EdgeInsets.symmetric(vertical: 16, horizontal: 24),
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
        ),
      ),
      textButtonTheme: TextButtonThemeData(
        style: TextButton.styleFrom(
          foregroundColor: AppColors.neon,
          textStyle: const TextStyle(fontWeight: FontWeight.w700),
        ),
      ),
      snackBarTheme: SnackBarThemeData(
        backgroundColor: AppColors.surfaceHigh,
        contentTextStyle: const TextStyle(color: AppColors.textPrimary),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
        behavior: SnackBarBehavior.floating,
      ),
      checkboxTheme: CheckboxThemeData(
        fillColor: WidgetStateProperty.resolveWith((s) =>
            s.contains(WidgetState.selected) ? AppColors.neon : AppColors.surface),
        checkColor: WidgetStateProperty.all(AppColors.bg),
        side: const BorderSide(color: AppColors.glassBorder),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(4)),
      ),
      dividerTheme: const DividerThemeData(color: AppColors.glassBorder, thickness: 1),
    );
  }
  static ThemeData get lightTheme => darkTheme;
}

// ═══════════════════════════════════════════════════════════════════
//  Shared UI Widgets
// ═══════════════════════════════════════════════════════════════════

/// Glassmorphic container
class GlassCard extends StatelessWidget {
  final Widget child;
  final EdgeInsets? padding;
  final double radius;
  final Color? borderColor;
  final Gradient? gradient;

  const GlassCard({
    super.key, required this.child,
    this.padding, this.radius = 20,
    this.borderColor, this.gradient,
  });

  @override
  Widget build(BuildContext context) => Container(
    padding: padding ?? const EdgeInsets.all(20),
    decoration: BoxDecoration(
      borderRadius: BorderRadius.circular(radius),
      gradient: gradient ?? AppColors.gradientGlass,
      border: Border.all(color: borderColor ?? AppColors.glassBorder, width: 1),
    ),
    child: child,
  );
}

/// Neon glow button
class NeonButton extends StatefulWidget {
  final String label;
  final VoidCallback? onTap;
  final bool isLoading;
  final Widget? icon;
  final Color? color;
  final double height;

  const NeonButton({
    super.key, required this.label,
    this.onTap, this.isLoading = false,
    this.icon, this.color, this.height = 54,
  });

  @override
  State<NeonButton> createState() => _NeonButtonState();
}

class _NeonButtonState extends State<NeonButton>
    with SingleTickerProviderStateMixin {
  late final AnimationController _ctrl;

  @override
  void initState() {
    super.initState();
    _ctrl = AnimationController(vsync: this,
        duration: const Duration(milliseconds: 110),
        lowerBound: 0.94, upperBound: 1.0, value: 1.0);
  }

  @override
  void dispose() { _ctrl.dispose(); super.dispose(); }

  @override
  Widget build(BuildContext context) {
    final accent = widget.color ?? AppColors.neon;
    return GestureDetector(
      onTapDown: (_) => _ctrl.reverse(),
      onTapUp:   (_) { _ctrl.forward(); widget.onTap?.call(); },
      onTapCancel: () => _ctrl.forward(),
      child: ScaleTransition(
        scale: _ctrl,
        child: Container(
          height: widget.height,
          decoration: BoxDecoration(
            gradient: LinearGradient(
              colors: [accent, Color.lerp(accent, Colors.white, 0.12)!],
              begin: Alignment.topLeft, end: Alignment.bottomRight,
            ),
            borderRadius: BorderRadius.circular(14),
            boxShadow: [BoxShadow(
              color: accent.withValues(alpha: 0.38),
              blurRadius: 22, spreadRadius: -4, offset: const Offset(0, 8),
            )],
          ),
          child: Center(
            child: widget.isLoading
                ? const SizedBox(width: 22, height: 22,
                    child: CircularProgressIndicator(strokeWidth: 2.5, color: AppColors.bg))
                : Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      if (widget.icon != null) ...[widget.icon!, const SizedBox(width: 8)],
                      Text(widget.label, style: const TextStyle(
                        color: AppColors.bg, fontWeight: FontWeight.w800,
                        fontSize: 15, letterSpacing: 0.5,
                      )),
                    ],
                  ),
          ),
        ),
      ),
    );
  }
}

/// Animated neon text field
class NeonTextField extends StatefulWidget {
  final TextEditingController controller;
  final String label;
  final IconData icon;
  final bool obscure;
  final TextInputType? type;
  final TextInputAction? action;
  final Widget? suffixIcon;
  final String? Function(String?)? validator;
  final void Function(String)? onFieldSubmitted;

  const NeonTextField({
    super.key, required this.controller,
    required this.label, required this.icon,
    this.obscure = false, this.type, this.action,
    this.suffixIcon, this.validator, this.onFieldSubmitted,
  });

  @override
  State<NeonTextField> createState() => _NeonTextFieldState();
}

class _NeonTextFieldState extends State<NeonTextField> {
  bool _focused = false;

  @override
  Widget build(BuildContext context) {
    return Focus(
      onFocusChange: (f) => setState(() => _focused = f),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(14),
          boxShadow: _focused
              ? [BoxShadow(color: AppColors.neon.withValues(alpha: 0.15), blurRadius: 18)]
              : [],
        ),
        child: TextFormField(
          controller: widget.controller,
          obscureText: widget.obscure,
          keyboardType: widget.type,
          textInputAction: widget.action,
          onFieldSubmitted: widget.onFieldSubmitted,
          validator: widget.validator,
          style: const TextStyle(color: AppColors.textPrimary, fontSize: 15),
          decoration: InputDecoration(
            labelText: widget.label,
            labelStyle: TextStyle(
              color: _focused ? AppColors.neonDim : AppColors.textSecondary, fontSize: 14),
            prefixIcon: Icon(widget.icon,
                color: _focused ? AppColors.neonDim : AppColors.textSecondary, size: 20),
            suffixIcon: widget.suffixIcon,
          ),
        ),
      ),
    );
  }
}

// ── Painters ────────────────────────────────────────────────────────────────

class GridBgPainter extends CustomPainter {
  final double t;
  const GridBgPainter(this.t);

  @override
  void paint(Canvas canvas, Size size) {
    const step = 52.0;
    final offset = (t * step) % step;
    final line = Paint()..color = AppColors.neon.withValues(alpha: 0.033)..strokeWidth = 1;
    final dot  = Paint()..color = AppColors.neon.withValues(alpha: 0.07)..style = PaintingStyle.fill;

    for (double x = -step + offset; x < size.width + step; x += step) {
      canvas.drawLine(Offset(x, 0), Offset(x, size.height), line);
    }
    for (double y = -step + offset; y < size.height + step; y += step) {
      canvas.drawLine(Offset(0, y), Offset(size.width, y), line);
      for (double x = -step + offset; x < size.width + step; x += step) {
        canvas.drawCircle(Offset(x, y), 1.5, dot);
      }
    }
  }

  @override
  bool shouldRepaint(GridBgPainter o) => o.t != t;
}

class OrbitRingPainter extends CustomPainter {
  final double t;
  final Offset center;
  final double radius;
  const OrbitRingPainter(this.t, {required this.center, this.radius = 64});

  @override
  void paint(Canvas canvas, Size size) {
    final angle = t * 2 * math.pi;
    for (int i = 0; i < 24; i++) {
      final a = angle + (i / 24) * 2 * math.pi;
      final x = center.dx + radius * math.cos(a);
      final y = center.dy + radius * math.sin(a);
      canvas.drawCircle(
        Offset(x, y),
        i % 4 == 0 ? 3.0 : 1.2,
        Paint()..color = AppColors.neon.withValues(alpha: i % 4 == 0 ? 0.7 : 0.2),
      );
    }
    // Outer ghost ring
    canvas.drawCircle(center, radius + 14,
        Paint()..style = PaintingStyle.stroke
          ..strokeWidth = 1
          ..color = AppColors.neon.withValues(alpha: 0.1));
  }

  @override
  bool shouldRepaint(OrbitRingPainter o) => o.t != t;
}

class AuroraGlowPainter extends CustomPainter {
  final double t;
  const AuroraGlowPainter(this.t);

  @override
  void paint(Canvas canvas, Size size) {
    // Top-center aurora blob
    final cx = size.width * 0.5;
    final cy = size.height * 0.08 + math.sin(t * 2 * math.pi) * 12;
    final paint = Paint()
      ..shader = RadialGradient(colors: [
        AppColors.neon.withValues(alpha: 0.18),
        AppColors.neon.withValues(alpha: 0.0),
      ]).createShader(Rect.fromCircle(center: Offset(cx, cy), radius: 220));
    canvas.drawCircle(Offset(cx, cy), 220, paint);

    // Bottom-right teal accent
    final bx = size.width * 0.85;
    final by = size.height * 0.92 + math.sin(t * 2 * math.pi + 1.5) * 10;
    final paint2 = Paint()
      ..shader = RadialGradient(colors: [
        AppColors.cyan.withValues(alpha: 0.12),
        AppColors.cyan.withValues(alpha: 0.0),
      ]).createShader(Rect.fromCircle(center: Offset(bx, by), radius: 150));
    canvas.drawCircle(Offset(bx, by), 150, paint2);
  }

  @override
  bool shouldRepaint(AuroraGlowPainter o) => o.t != t;
}