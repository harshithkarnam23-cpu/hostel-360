import 'dart:async';
import 'dart:math' as math;
import 'dart:ui' show PathMetric;

import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

enum _PasskeyPhase { idle, scanning, verified }

/// Hairline UI `@hairline/passkey-button` inspired biometric/QR verification button:
/// - **idle**: recessed sensor well with concentric ridges + [idleLabel].
/// - **scanning**: optical laser scanline sweeps through the ridges while an
///   8×8 Bayer wave glides across the pill.
/// - **verified**: ridges collapse into a self-drawing emerald check as an 8×8
///   emerald Bayer wavefront sweeps across the pill.
class HairlinePasskeyButton extends StatefulWidget {
  const HairlinePasskeyButton({
    super.key,
    this.width = double.infinity,
    this.height = 52,
    this.initialVerified = false,
    this.disabled = false,
    this.idleLabel = 'Verify QR',
    this.scanningLabel = 'Verifying QR…',
    this.verifiedLabel = 'Verified',
    this.onVerified,
  });

  final double width;
  final double height;
  final bool initialVerified;
  final bool disabled;
  final String idleLabel;
  final String scanningLabel;
  final String verifiedLabel;
  final VoidCallback? onVerified;

  @override
  State<HairlinePasskeyButton> createState() => _HairlinePasskeyButtonState();
}

class _HairlinePasskeyButtonState extends State<HairlinePasskeyButton>
    with TickerProviderStateMixin {
  static const Duration _scanDuration = Duration(milliseconds: 500);
  static const Color _emerald = Color(0xFF16A34A);

  _PasskeyPhase _phase = _PasskeyPhase.idle;
  bool _pressed = false;
  Timer? _timer;

  late final AnimationController _scanCtrl;
  late final AnimationController _waveCtrl;

  @override
  void initState() {
    super.initState();
    _scanCtrl = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 560),
    );
    _waveCtrl = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 420),
    );
    if (widget.initialVerified) {
      _phase = _PasskeyPhase.verified;
      _waveCtrl.value = 1.0;
    }
  }

  @override
  void didUpdateWidget(covariant HairlinePasskeyButton oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (!oldWidget.initialVerified &&
        widget.initialVerified &&
        _phase != _PasskeyPhase.verified) {
      _timer?.cancel();
      _scanCtrl.stop();
      _phase = _PasskeyPhase.verified;
      _waveCtrl.forward(from: 0);
    }
  }

  @override
  void dispose() {
    _timer?.cancel();
    _scanCtrl.dispose();
    _waveCtrl.dispose();
    super.dispose();
  }

  void _handleTap() {
    if (widget.disabled || _phase != _PasskeyPhase.idle) return;
    HapticFeedback.lightImpact();
    setState(() => _phase = _PasskeyPhase.scanning);
    _scanCtrl.repeat();

    _timer = Timer(_scanDuration, () {
      if (!mounted) return;
      _scanCtrl.stop();
      HapticFeedback.mediumImpact();
      setState(() => _phase = _PasskeyPhase.verified);
      _waveCtrl.forward(from: 0);
      widget.onVerified?.call();
    });
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final surfaceBg = isDark ? const Color(0xFF18181B) : Colors.white;
    final borderColor =
        isDark ? const Color(0xFF27272A) : const Color(0xFFE4E4E7);
    final foreground =
        isDark ? const Color(0xFFFAFAFA) : const Color(0xFF09090B);
    final wellBg = isDark ? const Color(0xFF27272A) : const Color(0xFFF4F4F5);

    final isVerified = _phase == _PasskeyPhase.verified;
    final canTap = !widget.disabled && _phase == _PasskeyPhase.idle;

    return GestureDetector(
      onTapDown: canTap ? (_) => setState(() => _pressed = true) : null,
      onTapUp: canTap ? (_) => setState(() => _pressed = false) : null,
      onTapCancel: canTap ? () => setState(() => _pressed = false) : null,
      onTap: canTap ? _handleTap : null,
      child: AnimatedScale(
        scale: _pressed ? 0.97 : 1.0,
        duration: const Duration(milliseconds: 110),
        curve: Curves.easeOutCubic,
        child: ClipRRect(
          borderRadius: BorderRadius.circular(999),
          child: SizedBox(
            width: widget.width,
            height: widget.height,
            child: Stack(
              fit: StackFit.expand,
              children: [
                AnimatedContainer(
                  duration: const Duration(milliseconds: 260),
                  decoration: BoxDecoration(
                    color: isVerified ? _emerald : surfaceBg,
                    borderRadius: BorderRadius.circular(999),
                    border: Border.all(
                      color: isVerified ? _emerald : borderColor,
                    ),
                  ),
                ),
                // 8x8 Bayer optical sweep during scanning or verified transition
                if (_phase == _PasskeyPhase.scanning ||
                    (_phase == _PasskeyPhase.verified && _waveCtrl.value < 1.0))
                  AnimatedBuilder(
                    animation: Listenable.merge([_scanCtrl, _waveCtrl]),
                    builder: (context, _) {
                      return CustomPaint(
                        painter: _BayerSweepPainter(
                          progress: _phase == _PasskeyPhase.scanning
                              ? _scanCtrl.value
                              : _waveCtrl.value,
                          color: _phase == _PasskeyPhase.scanning
                              ? foreground.withValues(alpha: 0.08)
                              : Colors.white.withValues(alpha: 0.22),
                          isBurst: _phase == _PasskeyPhase.verified,
                        ),
                      );
                    },
                  ),
                Center(
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Container(
                        width: 28,
                        height: 28,
                        decoration: BoxDecoration(
                          color: isVerified
                              ? Colors.white.withValues(alpha: 0.18)
                              : wellBg,
                          shape: BoxShape.circle,
                        ),
                        child: AnimatedBuilder(
                          animation: Listenable.merge([_scanCtrl, _waveCtrl]),
                          builder: (context, _) {
                            return CustomPaint(
                              painter: _RidgeToCheckPainter(
                                phase: _phase,
                                scanProgress: _scanCtrl.value,
                                checkProgress: _waveCtrl.value,
                                ridgeColor: foreground,
                                scanColor: _emerald,
                                checkColor: Colors.white,
                              ),
                            );
                          },
                        ),
                      ),
                      const SizedBox(width: 10),
                      AnimatedSwitcher(
                        duration: const Duration(milliseconds: 200),
                        child: Text(
                          switch (_phase) {
                            _PasskeyPhase.idle => widget.idleLabel,
                            _PasskeyPhase.scanning => widget.scanningLabel,
                            _PasskeyPhase.verified => widget.verifiedLabel,
                          },
                          key: ValueKey(_phase),
                          style: TextStyle(
                            fontSize: 15,
                            fontWeight: FontWeight.w600,
                            color: isVerified ? Colors.white : foreground,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

/// Verified overlay inside the QR box once the token is verified for the session.
class VerifiedQrOverlay extends StatefulWidget {
  const VerifiedQrOverlay({super.key});

  @override
  State<VerifiedQrOverlay> createState() => _VerifiedQrOverlayState();
}

class _VerifiedQrOverlayState extends State<VerifiedQrOverlay>
    with SingleTickerProviderStateMixin {
  late final AnimationController _ctrl;

  @override
  void initState() {
    super.initState();
    _ctrl = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 440),
    )..forward(from: 0);
  }

  @override
  void dispose() {
    _ctrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    const emerald = Color(0xFF16A34A);
    final cutoutRing = isDark ? const Color(0xFF141414) : Colors.white;
    final foreground =
        isDark ? const Color(0xFFFAFAFA) : const Color(0xFF09090B);

    return ClipRRect(
      borderRadius: BorderRadius.circular(24),
      child: Stack(
        fit: StackFit.expand,
        children: [
          AnimatedBuilder(
            animation: _ctrl,
            builder: (context, _) {
              return CustomPaint(
                painter: _BayerSweepPainter(
                  progress: _ctrl.value,
                  color: emerald.withValues(alpha: 0.24),
                  isBurst: true,
                ),
              );
            },
          ),
          AnimatedBuilder(
            animation: _ctrl,
            builder: (context, _) {
              return CustomPaint(
                painter: _CinematicBurstPainter(
                  progress: _ctrl.value,
                  color: emerald,
                ),
              );
            },
          ),
          Center(
            child: AnimatedBuilder(
              animation: _ctrl,
              builder: (context, _) {
                final pop = Curves.easeOutBack.transform(
                  (_ctrl.value / 0.55).clamp(0.0, 1.0),
                );
                final textOpacity = Curves.easeOut.transform(
                  ((_ctrl.value - 0.25) / 0.45).clamp(0.0, 1.0),
                );
                return Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Transform.scale(
                      scale: pop,
                      child: Container(
                        width: 84,
                        height: 84,
                        decoration: BoxDecoration(
                          color: emerald,
                          shape: BoxShape.circle,
                          border: Border.all(
                            color: cutoutRing,
                            width: 5,
                          ),
                          boxShadow: [
                            BoxShadow(
                              color: emerald.withValues(alpha: 0.35),
                              blurRadius: 22,
                              offset: const Offset(0, 6),
                            ),
                          ],
                        ),
                        child: CustomPaint(
                          painter: _RidgeToCheckPainter(
                            phase: _PasskeyPhase.verified,
                            scanProgress: 0,
                            checkProgress: _ctrl.value,
                            ridgeColor: Colors.white,
                            scanColor: Colors.white,
                            checkColor: Colors.white,
                            strokeWidth: 4.0,
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(height: 14),
                    Opacity(
                      opacity: textOpacity,
                      child: Text(
                        'Verified',
                        style: TextStyle(
                          fontSize: 22,
                          fontWeight: FontWeight.w800,
                          letterSpacing: -0.4,
                          color: foreground,
                          shadows: [
                            Shadow(
                              color: cutoutRing.withValues(alpha: 0.9),
                              blurRadius: 12,
                            ),
                          ],
                        ),
                      ),
                    ),
                  ],
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}

class _BayerSweepPainter extends CustomPainter {
  const _BayerSweepPainter({
    required this.progress,
    required this.color,
    required this.isBurst,
  });

  final double progress;
  final Color color;
  final bool isBurst;

  static const List<int> _bayer8 = [
    0, 32, 8, 40, 2, 34, 10, 42,
    48, 16, 56, 24, 50, 18, 58, 26,
    12, 44, 4, 36, 14, 46, 6, 38,
    60, 28, 52, 20, 62, 30, 54, 22,
    3, 35, 11, 43, 1, 33, 9, 41,
    51, 19, 59, 27, 49, 17, 57, 25,
    15, 47, 7, 39, 13, 45, 5, 37,
    63, 31, 55, 23, 61, 29, 53, 21,
  ];

  @override
  void paint(Canvas canvas, Size size) {
    if (isBurst && progress >= 0.99) return;
    const cell = 6.0;
    final cols = (size.width / cell).ceil();
    final rows = (size.height / cell).ceil();
    final front = progress * 1.3 - 0.15;
    final fade = isBurst ? (1.0 - Curves.easeIn.transform(progress)) : 1.0;
    final paint = Paint()..style = PaintingStyle.fill;

    for (int r = 0; r < rows; r++) {
      for (int c = 0; c < cols; c++) {
        final nx = c / cols;
        final dist = (nx - front).abs();
        if (dist > 0.22) continue;
        final threshold = _bayer8[(r & 7) * 8 + (c & 7)] / 64.0;
        final intensity = (1.0 - dist / 0.22) * fade;
        if (intensity > threshold * 0.85) {
          paint.color = color.withValues(alpha: color.a * fade);
          canvas.drawRect(
            Rect.fromLTWH(c * cell, r * cell, cell - 0.5, cell - 0.5),
            paint,
          );
        }
      }
    }
  }

  @override
  bool shouldRepaint(covariant _BayerSweepPainter oldDelegate) =>
      oldDelegate.progress != progress || oldDelegate.color != color;
}

class _RidgeToCheckPainter extends CustomPainter {
  const _RidgeToCheckPainter({
    required this.phase,
    required this.scanProgress,
    required this.checkProgress,
    required this.ridgeColor,
    required this.scanColor,
    required this.checkColor,
    this.strokeWidth = 1.8,
  });

  final _PasskeyPhase phase;
  final double scanProgress;
  final double checkProgress;
  final Color ridgeColor;
  final Color scanColor;
  final Color checkColor;
  final double strokeWidth;

  @override
  void paint(Canvas canvas, Size size) {
    if (phase == _PasskeyPhase.verified) {
      final t = Curves.easeOutCubic.transform(checkProgress.clamp(0.0, 1.0));
      final path = Path()
        ..moveTo(size.width * 0.28, size.height * 0.52)
        ..lineTo(size.width * 0.44, size.height * 0.67)
        ..lineTo(size.width * 0.74, size.height * 0.34);
      final metrics = path.computeMetrics().toList();
      if (metrics.isEmpty) return;
      final PathMetric metric = metrics.first;
      final extract = metric.extractPath(0, metric.length * t);
      canvas.drawPath(
        extract,
        Paint()
          ..color = checkColor
          ..style = PaintingStyle.stroke
          ..strokeWidth = strokeWidth
          ..strokeCap = StrokeCap.round
          ..strokeJoin = StrokeJoin.round,
      );
      return;
    }

    // Concentric biometric ridges (idle & scanning)
    final center = Offset(size.width / 2, size.height * 0.56);
    final radii = [0.16, 0.27, 0.38];
    for (int i = 0; i < radii.length; i++) {
      final r = size.width * radii[i];
      final yNorm = 0.35 + i * 0.22;
      final isLit = phase == _PasskeyPhase.scanning &&
          (scanProgress - yNorm).abs() < 0.22;
      canvas.drawArc(
        Rect.fromCircle(center: center, radius: r),
        -2.75,
        2.35,
        false,
        Paint()
          ..color = isLit ? scanColor : ridgeColor.withValues(alpha: 0.75)
          ..style = PaintingStyle.stroke
          ..strokeWidth = isLit ? 1.9 : 1.5
          ..strokeCap = StrokeCap.round,
      );
    }

    if (phase == _PasskeyPhase.scanning) {
      final scanY = size.height * (0.22 + 0.56 * scanProgress);
      canvas.drawLine(
        Offset(size.width * 0.2, scanY),
        Offset(size.width * 0.8, scanY),
        Paint()
          ..color = scanColor
          ..strokeWidth = 1.6
          ..strokeCap = StrokeCap.round,
      );
    }
  }

  @override
  bool shouldRepaint(covariant _RidgeToCheckPainter oldDelegate) =>
      oldDelegate.phase != phase ||
      oldDelegate.scanProgress != scanProgress ||
      oldDelegate.checkProgress != checkProgress;
}

class _CinematicBurstPainter extends CustomPainter {
  const _CinematicBurstPainter({
    required this.progress,
    required this.color,
  });

  final double progress;
  final Color color;

  @override
  void paint(Canvas canvas, Size size) {
    if (progress <= 0 || progress >= 0.99) return;
    final t = Curves.easeOutCubic.transform(progress);
    final fade = (1.0 - Curves.easeIn.transform(progress)).clamp(0.0, 1.0);
    final center = Offset(size.width / 2, size.height / 2 - 14);

    // Expanding shockwave ring
    final ringRadius = 40.0 + t * (size.width * 0.42);
    canvas.drawCircle(
      center,
      ringRadius,
      Paint()
        ..color = color.withValues(alpha: 0.45 * fade)
        ..style = PaintingStyle.stroke
        ..strokeWidth = (3.5 * (1.0 - t)).clamp(0.8, 3.5),
    );

    // Radial cinematic sparkle particles
    const count = 12;
    for (int i = 0; i < count; i++) {
      final angle = (i / count) * math.pi * 2;
      final dist = 44.0 + t * (i.isEven ? 68.0 : 52.0);
      final dx = center.dx + dist * math.cos(angle);
      final dy = center.dy + dist * math.sin(angle);
      final r = (i.isEven ? 3.2 : 2.2) * (1.0 - t * 0.6);
      canvas.drawCircle(
        Offset(dx, dy),
        r,
        Paint()..color = color.withValues(alpha: 0.85 * fade),
      );
    }
  }

  @override
  bool shouldRepaint(covariant _CinematicBurstPainter oldDelegate) =>
      oldDelegate.progress != progress || oldDelegate.color != color;
}
