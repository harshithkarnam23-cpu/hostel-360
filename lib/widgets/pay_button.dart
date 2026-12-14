import 'dart:async';
import 'dart:ui' show PathMetric;

import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

enum _PayButtonPhase { idle, pending, done }

/// Hairline UI `@hairline/pay-button` inspired action button for QR generation:
/// - **idle**: displays [idleLabel] (or disabled state when [disabled] is true).
/// - **pending**: label rolls to [pendingLabel] while a line of light sweeps
///   around the rounded border.
/// - **done**: border closes into a solid green ring, button turns `#16A34A`
///   with a check mark + [doneLabel], and calls [onCompleted].
class HairlinePayButton extends StatefulWidget {
  const HairlinePayButton({
    super.key,
    this.width = double.infinity,
    this.height = 52,
    this.borderRadius = 999,
    this.disabled = false,
    this.initialDone = false,
    this.idleLabel = 'Generate QR Code',
    this.pendingLabel = 'Generating QR…',
    this.doneLabel = 'QR Code Generated',
    this.onCompleted,
  });

  final double width;
  final double height;
  final double borderRadius;
  final bool disabled;
  final bool initialDone;
  final String idleLabel;
  final String pendingLabel;
  final String doneLabel;
  final VoidCallback? onCompleted;

  @override
  State<HairlinePayButton> createState() => _HairlinePayButtonState();
}

class _HairlinePayButtonState extends State<HairlinePayButton>
    with TickerProviderStateMixin {
  static const Duration _pendingDuration = Duration(milliseconds: 480);
  static const Color _green = Color(0xFF16A34A);

  _PayButtonPhase _phase = _PayButtonPhase.idle;
  bool _pressed = false;
  Timer? _timer;

  late final AnimationController _lapCtrl;
  late final AnimationController _closeCtrl;

  @override
  void initState() {
    super.initState();
    if (widget.initialDone) {
      _phase = _PayButtonPhase.done;
    }
    _lapCtrl = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 750),
    );
    _closeCtrl = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 180),
    );
  }

  @override
  void didUpdateWidget(covariant HairlinePayButton oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (!oldWidget.initialDone &&
        widget.initialDone &&
        _phase != _PayButtonPhase.done) {
      _lapCtrl.stop();
      _timer?.cancel();
      _phase = _PayButtonPhase.done;
    } else if (oldWidget.initialDone &&
        !widget.initialDone &&
        _phase == _PayButtonPhase.done) {
      _lapCtrl.stop();
      _timer?.cancel();
      _phase = _PayButtonPhase.idle;
    }
  }

  @override
  void dispose() {
    _timer?.cancel();
    _lapCtrl.dispose();
    _closeCtrl.dispose();
    super.dispose();
  }

  void _handleTap() {
    if (widget.disabled || _phase != _PayButtonPhase.idle) return;
    HapticFeedback.lightImpact();
    setState(() => _phase = _PayButtonPhase.pending);
    _lapCtrl.repeat();

    _timer = Timer(_pendingDuration, () {
      if (!mounted) return;
      _lapCtrl.stop();
      _closeCtrl.forward(from: 0);
      HapticFeedback.mediumImpact();
      setState(() => _phase = _PayButtonPhase.done);
      widget.onCompleted?.call();
    });
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final idleBg = isDark ? const Color(0xFFFAFAFA) : const Color(0xFF09090B);
    final idleFg = isDark ? const Color(0xFF09090B) : Colors.white;
    final disabledBg =
        isDark ? const Color(0xFF27272A) : const Color(0xFFE4E4E7);
    final disabledFg =
        isDark ? const Color(0xFF71717A) : const Color(0xFFA1A1AA);
    final pendingBg =
        isDark ? const Color(0xFF18181B) : const Color(0xFFF4F4F5);
    final pendingFg =
        isDark ? const Color(0xFFFAFAFA) : const Color(0xFF09090B);

    final Color bg;
    final Color fg;
    if (widget.disabled && _phase == _PayButtonPhase.idle) {
      bg = disabledBg;
      fg = disabledFg;
    } else if (_phase == _PayButtonPhase.pending) {
      bg = pendingBg;
      fg = pendingFg;
    } else if (_phase == _PayButtonPhase.done) {
      bg = _green;
      fg = Colors.white;
    } else {
      bg = idleBg;
      fg = idleFg;
    }

    final canTap = !widget.disabled && _phase == _PayButtonPhase.idle;

    return GestureDetector(
      onTapDown: canTap ? (_) => setState(() => _pressed = true) : null,
      onTapUp: canTap ? (_) => setState(() => _pressed = false) : null,
      onTapCancel: canTap ? () => setState(() => _pressed = false) : null,
      onTap: canTap ? _handleTap : null,
      child: AnimatedScale(
        scale: _pressed ? 0.97 : 1.0,
        duration: const Duration(milliseconds: 110),
        curve: Curves.easeOutCubic,
        child: SizedBox(
          width: widget.width,
          height: widget.height,
          child: CustomPaint(
            foregroundPainter: _phase == _PayButtonPhase.idle
                ? null
                : _BorderLightPainter(
                    lapAnimation: _lapCtrl,
                    closeAnimation: _closeCtrl,
                    isDone: _phase == _PayButtonPhase.done,
                    color: _green,
                    radius: widget.borderRadius >= widget.height / 2
                        ? widget.height / 2
                        : widget.borderRadius,
                  ),
            child: AnimatedContainer(
              duration: const Duration(milliseconds: 240),
              curve: Curves.easeOutCubic,
              decoration: BoxDecoration(
                color: bg,
                borderRadius: BorderRadius.circular(widget.borderRadius),
              ),
              alignment: Alignment.center,
              child: AnimatedSwitcher(
                duration: const Duration(milliseconds: 220),
                switchInCurve: Curves.easeOutCubic,
                switchOutCurve: Curves.easeInCubic,
                transitionBuilder: (child, animation) {
                  final slide = Tween<Offset>(
                    begin: const Offset(0, 0.35),
                    end: Offset.zero,
                  ).animate(animation);
                  return FadeTransition(
                    opacity: animation,
                    child: SlideTransition(position: slide, child: child),
                  );
                },
                child: switch (_phase) {
                  _PayButtonPhase.idle => Text(
                      widget.idleLabel,
                      key: const ValueKey('idle'),
                      style: TextStyle(
                        fontSize: 15,
                        fontWeight: FontWeight.w600,
                        color: fg,
                      ),
                    ),
                  _PayButtonPhase.pending => Text(
                      widget.pendingLabel,
                      key: const ValueKey('pending'),
                      style: TextStyle(
                        fontSize: 15,
                        fontWeight: FontWeight.w600,
                        color: fg,
                      ),
                    ),
                  _PayButtonPhase.done => Row(
                      key: const ValueKey('done'),
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Icon(Icons.check_rounded, size: 18, color: fg),
                        const SizedBox(width: 6),
                        Text(
                          widget.doneLabel,
                          style: TextStyle(
                            fontSize: 15,
                            fontWeight: FontWeight.w600,
                            color: fg,
                          ),
                        ),
                      ],
                    ),
                },
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _BorderLightPainter extends CustomPainter {
  _BorderLightPainter({
    required this.lapAnimation,
    required this.closeAnimation,
    required this.isDone,
    required this.color,
    required this.radius,
  }) : super(repaint: Listenable.merge([lapAnimation, closeAnimation]));

  final Animation<double> lapAnimation;
  final Animation<double> closeAnimation;
  final bool isDone;
  final Color color;
  final double radius;

  @override
  void paint(Canvas canvas, Size size) {
    final rrect = RRect.fromRectAndRadius(
      Offset.zero & size,
      Radius.circular(radius),
    );
    final path = Path()..addRRect(rrect);
    final metrics = path.computeMetrics().toList();
    if (metrics.isEmpty) return;

    final PathMetric metric = metrics.first;
    final total = metric.length;

    if (isDone) {
      final closeT = Curves.easeOutCubic.transform(closeAnimation.value);
      final ringPaint = Paint()
        ..color = color.withValues(alpha: 1.0 - closeT * 0.65)
        ..style = PaintingStyle.stroke
        ..strokeWidth = 2.0;
      canvas.drawRRect(rrect, ringPaint);
      return;
    }

    final head = lapAnimation.value * total;
    final segmentLen = total * 0.28;
    final start = head - segmentLen;

    final glowPaint = Paint()
      ..color = color.withValues(alpha: 0.28)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 4.5
      ..strokeCap = StrokeCap.round;

    final linePaint = Paint()
      ..color = color
      ..style = PaintingStyle.stroke
      ..strokeWidth = 2.2
      ..strokeCap = StrokeCap.round;

    void drawWrapped(Paint paint) {
      if (start >= 0) {
        canvas.drawPath(metric.extractPath(start, head), paint);
      } else {
        canvas.drawPath(metric.extractPath(total + start, total), paint);
        canvas.drawPath(metric.extractPath(0, head), paint);
      }
    }

    drawWrapped(glowPaint);
    drawWrapped(linePaint);
  }

  @override
  bool shouldRepaint(covariant _BorderLightPainter oldDelegate) =>
      oldDelegate.isDone != isDone || oldDelegate.color != color;
}
