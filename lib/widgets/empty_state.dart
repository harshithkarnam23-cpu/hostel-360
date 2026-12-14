import 'package:material_ui/material_ui.dart';

enum HairlineEmptyKind {
  pass,
  washer,
  laundry,
  history,
}

/// Hairline UI `@hairline/empty-state` self-drawing isometric line
/// illustrations rendered directly on the canvas with no backside card/box.
class HairlineEmptyState extends StatefulWidget {
  const HairlineEmptyState({
    super.key,
    required this.heading,
    required this.description,
    this.kind = HairlineEmptyKind.history,
  });

  final String heading;
  final String description;
  final HairlineEmptyKind kind;

  @override
  State<HairlineEmptyState> createState() => _HairlineEmptyStateState();
}

class _HairlineEmptyStateState extends State<HairlineEmptyState>
    with SingleTickerProviderStateMixin {
  late final AnimationController _drawController;

  @override
  void initState() {
    super.initState();
    _drawController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 950),
    )..forward();
  }

  @override
  void dispose() {
    _drawController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final foreground =
        isDark ? const Color(0xFFFAFAFA) : const Color(0xFF0F172A);
    final muted = isDark ? const Color(0xFFA1A1AA) : const Color(0xFF64748B);

    return Center(
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 28, vertical: 32),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            AnimatedBuilder(
              animation: _drawController,
              builder: (context, _) {
                return CustomPaint(
                  size: const Size(92, 92),
                  painter: _HairlineIsometricPainter(
                    progress:
                        Curves.easeOutCubic.transform(_drawController.value),
                    strokeColor: foreground,
                    accentColor: muted,
                    kind: widget.kind,
                  ),
                );
              },
            ),
            const SizedBox(height: 14),
            Text(
              widget.heading,
              textAlign: TextAlign.center,
              style: TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.w600,
                color: foreground,
              ),
            ),
            const SizedBox(height: 6),
            Text(
              widget.description,
              textAlign: TextAlign.center,
              style: TextStyle(fontSize: 13, height: 1.4, color: muted),
            ),
          ],
        ),
      ),
    );
  }
}

class _HairlineIsometricPainter extends CustomPainter {
  const _HairlineIsometricPainter({
    required this.progress,
    required this.strokeColor,
    required this.accentColor,
    required this.kind,
  });

  final double progress;
  final Color strokeColor;
  final Color accentColor;
  final HairlineEmptyKind kind;

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = strokeColor.withValues(alpha: 0.88)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.4
      ..strokeCap = StrokeCap.round
      ..strokeJoin = StrokeJoin.round;

    final subtle = Paint()
      ..color = accentColor.withValues(alpha: 0.55)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.0
      ..strokeCap = StrokeCap.round;

    final primary = Path();
    final secondary = Path();

    switch (kind) {
      case HairlineEmptyKind.pass:
        // @hairline/icon-table-of-contents: staggered hairline rows + left markers
        // Row 1 (top heading line)
        primary.moveTo(18, 22);
        primary.lineTo(74, 22);
        // Row 2 (indented bullet + line)
        primary.moveTo(24, 38);
        primary.lineTo(28, 38);
        primary.moveTo(36, 38);
        primary.lineTo(74, 38);
        // Row 3 (indented bullet + line)
        primary.moveTo(24, 54);
        primary.lineTo(28, 54);
        primary.moveTo(36, 54);
        primary.lineTo(66, 54);
        // Row 4 (bottom line)
        secondary.moveTo(18, 70);
        secondary.lineTo(54, 70);
        secondary.moveTo(62, 70);
        secondary.lineTo(74, 70);

      case HairlineEmptyKind.washer:
        // Complex washer body + control drawer + dual drum + water wave
        primary.addRRect(
          RRect.fromRectAndRadius(
            const Rect.fromLTWH(18, 12, 56, 66),
            const Radius.circular(8),
          ),
        );
        primary.moveTo(18, 28);
        primary.lineTo(74, 28);
        primary.addOval(
          Rect.fromCircle(center: const Offset(46, 52), radius: 16),
        );
        primary.addOval(
          Rect.fromCircle(center: const Offset(46, 52), radius: 10.5),
        );
        secondary.moveTo(24, 20);
        secondary.lineTo(36, 20);
        secondary.addOval(
          Rect.fromCircle(center: const Offset(64, 20), radius: 2.2),
        );
        secondary.addOval(
          Rect.fromCircle(center: const Offset(56, 20), radius: 2.2),
        );
        secondary.moveTo(37, 53);
        secondary.quadraticBezierTo(41, 49, 46, 53);
        secondary.quadraticBezierTo(51, 57, 55, 53);

      case HairlineEmptyKind.laundry:
        // Complex laundry hamper + hanger + folded garment lines
        primary.addRRect(
          RRect.fromRectAndRadius(
            const Rect.fromLTWH(20, 30, 52, 46),
            const Radius.circular(8),
          ),
        );
        primary.moveTo(31, 30);
        primary.quadraticBezierTo(46, 12, 61, 30);
        primary.moveTo(20, 42);
        primary.lineTo(72, 42);
        primary.addOval(
          Rect.fromCircle(center: const Offset(46, 58), radius: 10),
        );
        secondary.moveTo(46, 52);
        secondary.lineTo(46, 58);
        secondary.lineTo(50, 61);
        secondary.moveTo(29, 36);
        secondary.lineTo(40, 36);
        secondary.moveTo(52, 36);
        secondary.lineTo(63, 36);

      case HairlineEmptyKind.history:
        // Complex stacked ledger sheets + timeline nodes + clock badge
        primary.addRRect(
          RRect.fromRectAndRadius(
            const Rect.fromLTWH(18, 16, 48, 58),
            const Radius.circular(7),
          ),
        );
        primary.moveTo(26, 16);
        primary.lineTo(26, 11);
        primary.lineTo(72, 11);
        primary.lineTo(72, 66);
        primary.lineTo(66, 66);
        // Timeline rows
        primary.addOval(
          Rect.fromCircle(center: const Offset(28, 30), radius: 2.2),
        );
        primary.moveTo(34, 30);
        primary.lineTo(56, 30);
        primary.addOval(
          Rect.fromCircle(center: const Offset(28, 42), radius: 2.2),
        );
        primary.moveTo(34, 42);
        primary.lineTo(52, 42);
        primary.addOval(
          Rect.fromCircle(center: const Offset(28, 54), radius: 2.2),
        );
        primary.moveTo(34, 54);
        primary.lineTo(44, 54);
        // Clock dial accent
        secondary.addOval(
          Rect.fromCircle(center: const Offset(57, 61), radius: 8.5),
        );
        secondary.moveTo(57, 56);
        secondary.lineTo(57, 61);
        secondary.lineTo(61, 63);
    }

    for (final metric in primary.computeMetrics()) {
      final sub = metric.extractPath(0, metric.length * progress);
      canvas.drawPath(sub, paint);
    }

    final secProgress = ((progress - 0.25) / 0.75).clamp(0.0, 1.0);
    if (secProgress > 0) {
      for (final metric in secondary.computeMetrics()) {
        final sub = metric.extractPath(0, metric.length * secProgress);
        canvas.drawPath(sub, subtle);
      }
    }
  }

  @override
  bool shouldRepaint(covariant _HairlineIsometricPainter oldDelegate) =>
      oldDelegate.progress != progress || oldDelegate.kind != kind;
}
