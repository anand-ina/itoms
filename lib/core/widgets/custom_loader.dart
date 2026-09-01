import 'dart:math' as math;
import 'package:flutter/material.dart';
import '../constants/app_constants.dart';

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

  const CustomDualRingLoader({
    super.key,
    this.size = 90,
    this.centerChild,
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
    return AnimatedBuilder(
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
                padding: const EdgeInsets.all(14.0),
                child: widget.centerChild ?? _defaultCenterWidget(),
              ),
            ),
          ),
        );
      },
    );
  }

  Widget _defaultCenterWidget() {
    return Image.network(
      AppConstants.logoUrl,
      height: 55,
      width: 55,
      fit: BoxFit.contain,
      errorBuilder: (context, error, stackTrace) => Container(
        padding: const EdgeInsets.all(1),
        decoration: const BoxDecoration(
          color: Color(0xFFFEF2F2),
          shape: BoxShape.circle,
        ),
        child: const Icon(
          Icons.point_of_sale_rounded,
          color: Color(0xFFEF4444),
          size: 22,
        ),
      ),
    );
  }
}

class _DualRingPainter extends CustomPainter {
  final double progress;

  _DualRingPainter({required this.progress});

  @override
  void paint(Canvas canvas, Size size) {
    final center = Offset(size.width / 2, size.height / 2);

    // Outer Ring: Clockwise rotation, Grey color (#94A3B8)
    final outerRadius = size.width / 2 - 3;
    final outerPaint = Paint()
      ..color = const Color(0xFF94A3B8)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 3.5
      ..strokeCap = StrokeCap.round;

    final outerTrackPaint = Paint()
      ..color = const Color(0xFFE2E8F0)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 2.0;

    canvas.drawCircle(center, outerRadius, outerTrackPaint);

    final outerAngle = progress * 2 * math.pi;
    canvas.drawArc(
      Rect.fromCircle(center: center, radius: outerRadius),
      outerAngle,
      math.pi * 0.75,
      false,
      outerPaint,
    );

    // Inner Ring: Counter-clockwise rotation, Light Red / Reader Red color (#EF4444)
    final innerRadius = size.width / 2 - 10;
    final innerPaint = Paint()
      ..color = const Color(0xFFEF4444)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 3.5
      ..strokeCap = StrokeCap.round;

    final innerTrackPaint = Paint()
      ..color = const Color(0xFFFEE2E2)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.5;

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
