import 'package:flutter/material.dart';
import '../../app/theme/app_theme.dart';

class BrandPatternBackground extends StatelessWidget {
  final Widget child;
  final Color backgroundColor;
  final double intensity;

  const BrandPatternBackground({
    super.key,
    required this.child,
    this.backgroundColor = AppTheme.backgroundColor,
    this.intensity = 1.0,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      color: backgroundColor,
      child: Stack(
        fit: StackFit.expand,
        children: [
          Positioned.fill(
            child: IgnorePointer(
              child: CustomPaint(
                painter: _LogoPatternPainter(intensity: intensity),
              ),
            ),
          ),
          child,
        ],
      ),
    );
  }
}

class BrandAccentCard extends StatelessWidget {
  final Widget child;
  final EdgeInsetsGeometry padding;
  final double borderRadius;
  final double patternIntensity;

  const BrandAccentCard({
    super.key,
    required this.child,
    this.padding = const EdgeInsets.all(20),
    this.borderRadius = 16,
    this.patternIntensity = 0.85,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(borderRadius),
        border: Border.all(
          color: AppTheme.primaryBlue.withValues(alpha: 0.10),
        ),
        boxShadow: [
          BoxShadow(
            color: AppTheme.primaryBlue.withValues(alpha: 0.08),
            blurRadius: 24,
            offset: const Offset(0, 8),
          ),
        ],
      ),
      clipBehavior: Clip.antiAlias,
      child: Stack(
        children: [
          Positioned.fill(
            child: IgnorePointer(
              child: CustomPaint(
                painter: _LogoPatternPainter(intensity: patternIntensity),
              ),
            ),
          ),
          Padding(
            padding: padding,
            child: child,
          ),
        ],
      ),
    );
  }
}

class _LogoPatternPainter extends CustomPainter {
  final double intensity;

  const _LogoPatternPainter({required this.intensity});

  @override
  void paint(Canvas canvas, Size size) {
    final w = size.width;
    final h = size.height;

    // Top-left orange corner swoosh matching the logo's top-left orange arc
    final topOrange = Paint()
      ..shader = LinearGradient(
        colors: [
          AppTheme.accentOrange.withValues(alpha: 0.16 * intensity),
          AppTheme.accentOrange.withValues(alpha: 0.04 * intensity),
        ],
        begin: Alignment.topLeft,
        end: Alignment.bottomRight,
      ).createShader(Rect.fromLTWH(0, 0, w * 0.48, h * 0.34));

    final topPath = Path()
      ..moveTo(0, 0)
      ..lineTo(w * 0.44, 0)
      ..quadraticBezierTo(w * 0.16, h * 0.04, 0, h * 0.28)
      ..close();
    canvas.drawPath(topPath, topOrange);

    // Bottom-right blue corner swoosh matching the logo's bottom-right blue arc
    final bottomBlue = Paint()
      ..shader = LinearGradient(
        colors: [
          AppTheme.primaryBlue.withValues(alpha: 0.04 * intensity),
          AppTheme.primaryBlue.withValues(alpha: 0.16 * intensity),
        ],
        begin: Alignment.topLeft,
        end: Alignment.bottomRight,
      ).createShader(Rect.fromLTWH(w * 0.52, h * 0.64, w * 0.48, h * 0.36));

    final bottomPath = Path()
      ..moveTo(w, h)
      ..lineTo(w * 0.52, h)
      ..quadraticBezierTo(w * 0.84, h * 0.94, w, h * 0.66)
      ..close();
    canvas.drawPath(bottomPath, bottomBlue);

    // Subtle sweeping orbital ring echoing the orange-to-blue arc in the logo
    final orbitPaint = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 2.0
      ..color = AppTheme.accentOrange.withValues(alpha: 0.09 * intensity);

    final orbitPath = Path()
      ..moveTo(w * 0.12, h * 0.72)
      ..quadraticBezierTo(w * 0.52, h * 0.92, w * 0.90, h * 0.26);
    canvas.drawPath(orbitPath, orbitPaint);
  }

  @override
  bool shouldRepaint(covariant _LogoPatternPainter oldDelegate) {
    return oldDelegate.intensity != intensity;
  }
}
