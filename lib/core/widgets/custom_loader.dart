import 'dart:math' as math;
import 'package:flutter/material.dart';
import '../../app/theme/app_theme.dart';
import 'app_logo.dart';

class CustomLoader extends StatelessWidget {
  final String? message;
  final double size;

  const CustomLoader({
    super.key,
    this.message,
    this.size = 90,
  });

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          CustomDualRingLoader(size: size),
          if (message != null) ...[
            const SizedBox(height: 18),
            Text(
              message!,
              style: const TextStyle(
                fontSize: 14,
                color: Color(0xFF64748B),
                fontWeight: FontWeight.w500,
              ),
            ),
          ],
        ],
      ),
    );
  }
}

class CustomDualRingLoader extends StatefulWidget {
  final double size;
  final Widget? centerChild;
  final bool onDarkBackground;

  const CustomDualRingLoader({
    super.key,
    this.size = 90,
    this.centerChild,
    this.onDarkBackground = false,
  });

  @override
  State<CustomDualRingLoader> createState() => _CustomDualRingLoaderState();
}

class _CustomDualRingLoaderState extends State<CustomDualRingLoader>
    with SingleTickerProviderStateMixin {
  late AnimationController _controller;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1800),
    )..repeat();
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final innerPadding = widget.size * 0.16;
    return DecoratedBox(
      decoration: widget.onDarkBackground
          ? BoxDecoration(
              color: Colors.white.withValues(alpha: 0.94),
              shape: BoxShape.circle,
            )
          : const BoxDecoration(),
      child: AnimatedBuilder(
        animation: _controller,
        builder: (context, child) {
          return CustomPaint(
            size: Size(widget.size, widget.size),
            painter: _DualRingPainter(
              progress: _controller.value,
            ),
            child: SizedBox(
              width: widget.size,
              height: widget.size,
              child: Center(
                child: Padding(
                  padding: EdgeInsets.all(innerPadding),
                  child: widget.centerChild ?? _defaultCenterWidget(),
                ),
              ),
            ),
          );
        },
      ),
    );
  }

  Widget _defaultCenterWidget() {
    return AppLogo(size: widget.size * 0.52, showShadow: false);
  }
}

class _DualRingPainter extends CustomPainter {
  final double progress;

  _DualRingPainter({required this.progress});

  @override
  void paint(Canvas canvas, Size size) {
    final center = Offset(size.width / 2, size.height / 2);
    final outerStroke = (size.width * 0.042).clamp(1.5, 3.8);
    final outerTrackStroke = (size.width * 0.024).clamp(1.0, 2.2);
    final innerStroke = (size.width * 0.04).clamp(1.4, 3.5);
    final innerTrackStroke = (size.width * 0.018).clamp(0.9, 1.6);
    final outerInset = (size.width * 0.035).clamp(1.5, 3.2);
    final innerInset = (size.width * 0.12).clamp(4.0, 10.5);

    // Outer Ring: Clockwise rotation, Logo Blue
    final outerRadius = math.max(1.0, size.width / 2 - outerInset);
    final outerPaint = Paint()
      ..color = AppTheme.primaryBlue
      ..style = PaintingStyle.stroke
      ..strokeWidth = outerStroke
      ..strokeCap = StrokeCap.round;

    final outerTrackPaint = Paint()
      ..color = AppTheme.primaryBlue.withValues(alpha: 0.14)
      ..style = PaintingStyle.stroke
      ..strokeWidth = outerTrackStroke;

    canvas.drawCircle(center, outerRadius, outerTrackPaint);

    final outerAngle = progress * 2 * math.pi;
    canvas.drawArc(
      Rect.fromCircle(center: center, radius: outerRadius),
      outerAngle,
      math.pi * 0.75,
      false,
      outerPaint,
    );

    // Inner Ring: Counter-clockwise rotation, Logo Orange
    final innerRadius = math.max(1.0, size.width / 2 - innerInset);
    final innerPaint = Paint()
      ..color = AppTheme.accentOrange
      ..style = PaintingStyle.stroke
      ..strokeWidth = innerStroke
      ..strokeCap = StrokeCap.round;

    final innerTrackPaint = Paint()
      ..color = AppTheme.accentOrange.withValues(alpha: 0.16)
      ..style = PaintingStyle.stroke
      ..strokeWidth = innerTrackStroke;

    canvas.drawCircle(center, innerRadius, innerTrackPaint);

    final innerAngle = -progress * 2 * math.pi;
    canvas.drawArc(
      Rect.fromCircle(center: center, radius: innerRadius),
      innerAngle,
      math.pi * 0.75,
      false,
      innerPaint,
    );
  }

  @override
  bool shouldRepaint(covariant _DualRingPainter oldDelegate) {
    return oldDelegate.progress != progress;
  }
}
