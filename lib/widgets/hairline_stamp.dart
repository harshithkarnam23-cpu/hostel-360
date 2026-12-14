import 'dart:math' as math;

import 'package:material_ui/material_ui.dart';

/// Hairline UI `@hairline/stamp` inspired distressed rubber ink stamp that lands
/// with a press and settles onto a pass or document.
class HairlineStamp extends StatefulWidget {
  const HairlineStamp({
    super.key,
    required this.label,
    this.ringText = 'SRM HOSTELS • HOSTEL 360 • ',
    this.color = const Color(0xFF16A34A),
    this.circular = false,
  });

  final String label;
  final String ringText;
  final Color color;
  final bool circular;

  @override
  State<HairlineStamp> createState() => _HairlineStampState();
}

class _HairlineStampState extends State<HairlineStamp>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 420),
    )..forward();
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
        final t = Curves.easeOutBack.transform(_controller.value);
        final scale = 1.38 - 0.38 * t;
        final opacity = (_controller.value * 1.15).clamp(0.0, 0.92);
        return Opacity(
          opacity: opacity,
          child: Transform.rotate(
            angle: -0.14,
            child: Transform.scale(scale: scale, child: child),
          ),
        );
      },
      child: widget.circular
          ? SizedBox(
              width: 128,
              height: 128,
              child: CustomPaint(
                painter: _RubberSealPainter(
                  color: widget.color,
                  ringText: widget.ringText,
                ),
                child: Center(
                  child: Text(
                    widget.label.toUpperCase(),
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      fontSize: 13.5,
                      fontWeight: FontWeight.w900,
                      height: 1.1,
                      letterSpacing: 1.6,
                      color: widget.color.withValues(alpha: 0.9),
                    ),
                  ),
                ),
              ),
            )
          : Container(
              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(6),
                border: Border.all(
                  color: widget.color.withValues(alpha: 0.85),
                  width: 1.6,
                ),
                color: widget.color.withValues(alpha: 0.08),
              ),
              child: Text(
                widget.label.toUpperCase(),
                style: TextStyle(
                  fontSize: 11,
                  fontWeight: FontWeight.w800,
                  letterSpacing: 1.2,
                  color: widget.color,
                ),
              ),
            ),
    );
  }
}

class _RubberSealPainter extends CustomPainter {
  const _RubberSealPainter({
    required this.color,
    required this.ringText,
  });

  final Color color;
  final String ringText;

  double _noise(int i) {
    final v = math.sin(i * 12.9898 + 78.233) * 43758.5453;
    return v - v.floorToDouble();
  }

  void _drawDistressedRing(
    Canvas canvas,
    Offset center,
    double radius,
    double strokeWidth,
    int seedOffset,
  ) {
    const segments = 120;
    const step = (math.pi * 2) / segments;
    final paint = Paint()
      ..color = color
      ..style = PaintingStyle.stroke
      ..strokeWidth = strokeWidth
      ..strokeCap = StrokeCap.round;

    for (int i = 0; i < segments; i++) {
      final n = _noise(i + seedOffset);
      if (n < 0.16) continue; // organic rubber-ink gap
      paint.color = color.withValues(alpha: 0.55 + n * 0.4);
      final start = i * step;
      final sweep = step * (0.65 + n * 0.35);
      canvas.drawArc(
        Rect.fromCircle(center: center, radius: radius),
        start,
        sweep,
        false,
        paint,
      );
    }
  }

  @override
  void paint(Canvas canvas, Size size) {
    final center = Offset(size.width / 2, size.height / 2);
    final outerR = size.width * 0.47;
    final innerOuterR = size.width * 0.435;
    final innerR = size.width * 0.31;

    _drawDistressedRing(canvas, center, outerR, 2.2, 11);
    _drawDistressedRing(canvas, center, innerOuterR, 1.0, 211);
    _drawDistressedRing(canvas, center, innerR, 1.4, 419);

    // Curved ring text between innerR and innerOuterR
    final textRadius = (innerR + innerOuterR) * 0.5;
    final fullText = ringText * 2;
    final chars = fullText.split('');
    final angleStep = (math.pi * 2) / math.max(chars.length, 24);
    for (int i = 0; i < chars.length && i * angleStep < math.pi * 2 - 0.12; i++) {
      final ch = chars[i];
      if (ch == ' ') continue;
      final angle = -math.pi / 2 + i * angleStep;
      final tp = TextPainter(
        text: TextSpan(
          text: ch,
          style: TextStyle(
            fontSize: 7.5,
            fontWeight: FontWeight.w800,
            color: color.withValues(alpha: 0.85),
            letterSpacing: 0.4,
          ),
        ),
        textDirection: TextDirection.ltr,
      )..layout();

      canvas.save();
      canvas.translate(
        center.dx + textRadius * math.cos(angle),
        center.dy + textRadius * math.sin(angle),
      );
      canvas.rotate(angle + math.pi / 2);
      tp.paint(canvas, Offset(-tp.width / 2, -tp.height / 2));
      canvas.restore();
    }

    // Subtle rubber ink grain speckles inside center band
    final speckPaint = Paint()..style = PaintingStyle.fill;
    for (int i = 0; i < 42; i++) {
      final a = _noise(i * 7 + 3) * math.pi * 2;
      final r = _noise(i * 13 + 5) * (outerR * 0.92);
      speckPaint.color = color.withValues(alpha: 0.12 + _noise(i) * 0.22);
      canvas.drawCircle(
        Offset(center.dx + r * math.cos(a), center.dy + r * math.sin(a)),
        0.7 + _noise(i + 9) * 0.8,
        speckPaint,
      );
    }
  }

  @override
  bool shouldRepaint(covariant _RubberSealPainter oldDelegate) =>
      oldDelegate.color != color || oldDelegate.ringText != ringText;
}
