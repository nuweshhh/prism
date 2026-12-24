import 'dart:ui';
import 'package:flutter/material.dart';
import '../theme/prism_theme.dart';

enum GlassTier {
  /// Light backdrop for containers, date strips, secondary shells
  subtle,

  /// Standard dimensional surface for class cards & task items
  card,

  /// High-presence floating elements: nav bar, sheets, active pills
  elevated,
}

/// Atmospheric dark/light ambient mesh that gives Liquid Glass depth to refract.
class AmbientBackground extends StatelessWidget {
  const AmbientBackground({super.key, required this.child});
  final Widget child;

  @override
  Widget build(BuildContext context) {
    final p = context.prism;

    return Stack(
      children: [
        // Base atmospheric gradient
        Positioned.fill(
          child: DecoratedBox(
            decoration: BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
                colors: [p.canvasBase, p.canvasDeep, p.canvasBase],
                stops: const [0.0, 0.55, 1.0],
              ),
            ),
          ),
        ),
        // Top-left ambient orb
        Positioned(
          top: -110,
          left: -80,
          child: _AmbientOrb(
            size: 320,
            color: p.orbPrimary.withValues(alpha: p.isDark ? 0.24 : 0.32),
          ),
        ),
        // Mid-right ambient orb
        Positioned(
          top: 220,
          right: -120,
          child: _AmbientOrb(
            size: 340,
            color: p.orbSecondary.withValues(alpha: p.isDark ? 0.18 : 0.26),
          ),
        ),
        // Bottom-left subtle counter-glow
        Positioned(
          bottom: -100,
          left: -60,
          child: _AmbientOrb(
            size: 280,
            color: p.orbAccent.withValues(alpha: p.isDark ? 0.14 : 0.22),
          ),
        ),
        Positioned.fill(child: child),
      ],
    );
  }
}

class _AmbientOrb extends StatelessWidget {
  const _AmbientOrb({required this.size, required this.color});
  final double size;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return IgnorePointer(
      child: RepaintBoundary(
        child: Container(
          width: size,
          height: size,
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            gradient: RadialGradient(
              colors: [color, color.withValues(alpha: 0.0)],
              stops: const [0.0, 0.72],
            ),
          ),
        ),
      ),
    );
  }
}

/// Core Liquid Glass material with real BackdropFilter + directional specular rim.
class GlassSurface extends StatelessWidget {
  const GlassSurface({
    super.key,
    required this.child,
    this.tier = GlassTier.card,
    this.borderRadius = 24,
    this.padding,
    this.margin,
    this.tintColor,
    this.enableBlur = true,
  });

  final Widget child;
  final GlassTier tier;
  final double borderRadius;
  final EdgeInsetsGeometry? padding;
  final EdgeInsetsGeometry? margin;
  final Color? tintColor;
  final bool enableBlur;

  @override
  Widget build(BuildContext context) {
    final p = context.prism;
    final radius = BorderRadius.circular(borderRadius);

    final (double sigma, double fillAlpha, double rimAlpha) = switch (tier) {
      GlassTier.subtle => (12.0, p.isDark ? 0.055 : 0.50, p.isDark ? 0.14 : 0.60),
      GlassTier.card => (18.0, p.isDark ? 0.085 : 0.64, p.isDark ? 0.22 : 0.75),
      GlassTier.elevated => (26.0, p.isDark ? 0.125 : 0.76, p.isDark ? 0.30 : 0.85),
    };

    final baseTint = tintColor ?? p.glassTint;

    Widget content = CustomPaint(
      foregroundPainter: _SpecularRimPainter(
        borderRadius: borderRadius,
        rimColor: p.glassBorder,
        rimAlpha: rimAlpha,
        isDark: p.isDark,
      ),
      child: Container(
        padding: padding,
        decoration: BoxDecoration(
          borderRadius: radius,
          gradient: LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: [
              baseTint.withValues(alpha: fillAlpha * 1.35),
              baseTint.withValues(alpha: fillAlpha * 0.65),
              baseTint.withValues(alpha: fillAlpha * 0.95),
            ],
            stops: const [0.0, 0.52, 1.0],
          ),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withValues(alpha: p.isDark ? 0.34 : 0.06),
              blurRadius: tier == GlassTier.elevated ? 28 : 18,
              offset: const Offset(0, 10),
              spreadRadius: -4,
            ),
          ],
        ),
        child: child,
      ),
    );

    if (enableBlur) {
      content = ClipRRect(
        borderRadius: radius,
        child: BackdropFilter(
          filter: ImageFilter.blur(sigmaX: sigma, sigmaY: sigma),
          child: content,
        ),
      );
    } else {
      content = ClipRRect(borderRadius: radius, child: content);
    }

    return RepaintBoundary(
      child: Container(margin: margin, child: content),
    );
  }
}

/// Paints a subtle angled light-refraction bevel around glass edges.
class _SpecularRimPainter extends CustomPainter {
  _SpecularRimPainter({
    required this.borderRadius,
    required this.rimColor,
    required this.rimAlpha,
    required this.isDark,
  });

  final double borderRadius;
  final Color rimColor;
  final double rimAlpha;
  final bool isDark;

  @override
  void paint(Canvas canvas, Size size) {
    final rect = Offset.zero & size;
    final rrect = RRect.fromRectAndRadius(
      rect.deflate(0.6),
      Radius.circular(borderRadius),
    );

    final borderPaint = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.15
      ..shader = LinearGradient(
        begin: Alignment.topLeft,
        end: Alignment.bottomRight,
        colors: [
          rimColor.withValues(alpha: rimAlpha),
          rimColor.withValues(alpha: rimAlpha * 0.12),
          rimColor.withValues(alpha: rimAlpha * 0.05),
          rimColor.withValues(alpha: rimAlpha * 0.55),
        ],
        stops: const [0.0, 0.35, 0.72, 1.0],
      ).createShader(rect);

    canvas.drawRRect(rrect, borderPaint);
  }

  @override
  bool shouldRepaint(covariant _SpecularRimPainter oldDelegate) =>
      oldDelegate.borderRadius != borderRadius ||
          oldDelegate.rimColor != rimColor ||
          oldDelegate.rimAlpha != rimAlpha ||
          oldDelegate.isDark != isDark;
}

/// Tactile Liquid Glass button with gentle spring press feedback.
class GlassPillButton extends StatefulWidget {
  const GlassPillButton({
    super.key,
    required this.onTap,
    required this.child,
    this.isActive = false,
    this.activeColor,
    this.padding = const EdgeInsets.symmetric(horizontal: 14, vertical: 9),
    this.borderRadius = 999,
  });

  final VoidCallback? onTap;
  final Widget child;
  final bool isActive;
  final Color? activeColor;
  final EdgeInsetsGeometry padding;
  final double borderRadius;

  @override
  State<GlassPillButton> createState() => _GlassPillButtonState();
}

class _GlassPillButtonState extends State<GlassPillButton> {
  bool _pressed = false;

  @override
  Widget build(BuildContext context) {
    final p = context.prism;
    final color = widget.activeColor ?? p.accent;

    return GestureDetector(
      onTapDown: (_) => setState(() => _pressed = true),
      onTapUp: (_) {
        setState(() => _pressed = false);
        widget.onTap?.call();
      },
      onTapCancel: () => setState(() => _pressed = false),
      child: AnimatedScale(
        scale: _pressed ? 0.95 : 1.0,
        duration: const Duration(milliseconds: 120),
        curve: Curves.easeOutCubic,
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 220),
          curve: Curves.easeOutCubic,
          padding: widget.padding,
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(widget.borderRadius),
            color: widget.isActive
                ? color.withValues(alpha: p.isDark ? 0.28 : 0.16)
                : p.glassTint.withValues(alpha: p.isDark ? 0.06 : 0.55),
            border: Border.all(
              color: widget.isActive
                  ? color.withValues(alpha: p.isDark ? 0.65 : 0.55)
                  : p.glassBorder.withValues(alpha: p.isDark ? 0.14 : 0.55),
              width: 1.0,
            ),
          ),
          child: widget.child,
        ),
      ),
    );
  }
}

class GlassNavItem {
  const GlassNavItem({
    required this.label,
    required this.icon,
    required this.activeIcon,
  });
  final String label;
  final IconData icon;
  final IconData activeIcon;
}

/// Floating Liquid Glass dock for the 4 primary screens.
class GlassNavBar extends StatelessWidget {
  const GlassNavBar({
    super.key,
    required this.items,
    required this.currentIndex,
    required this.onTap,
  });

  final List<GlassNavItem> items;
  final int currentIndex;
  final ValueChanged<int> onTap;

  @override
  Widget build(BuildContext context) {
    final p = context.prism;

    return SafeArea(
      top: false,
      child: Padding(
        padding: const EdgeInsets.fromLTRB(18, 0, 18, 12),
        child: GlassSurface(
          tier: GlassTier.elevated,
          borderRadius: 34,
          padding: const EdgeInsets.all(6),
          child: Row(
            children: List.generate(items.length, (index) {
              final item = items[index];
              final selected = index == currentIndex;

              return Expanded(
                child: GestureDetector(
                  behavior: HitTestBehavior.opaque,
                  onTap: () => onTap(index),
                  child: AnimatedContainer(
                    duration: const Duration(milliseconds: 260),
                    curve: Curves.easeOutCubic,
                    padding: const EdgeInsets.symmetric(vertical: 10),
                    decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(28),
                      color: selected
                          ? p.accent.withValues(alpha: p.isDark ? 0.24 : 0.15)
                          : Colors.transparent,
                      border: selected
                          ? Border.all(
                        color: p.accent
                            .withValues(alpha: p.isDark ? 0.45 : 0.30),
                        width: 1,
                      )
                          : null,
                    ),
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Icon(
                          selected ? item.activeIcon : item.icon,
                          size: 22,
                          color: selected ? p.accent : p.textMuted,
                        ),
                        const SizedBox(height: 3),
                        Text(
                          item.label,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: TextStyle(
                            fontSize: 11,
                            fontWeight:
                            selected ? FontWeight.w700 : FontWeight.w500,
                            color: selected ? p.textPrimary : p.textMuted,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              );
            }),
          ),
        ),
      ),
    );
  }
}