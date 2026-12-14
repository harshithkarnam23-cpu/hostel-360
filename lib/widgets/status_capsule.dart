import 'dart:math' as math;
import 'dart:ui' show ImageFilter;

import 'package:material_ui/material_ui.dart';

/// Status states for [StatusCapsuleButton], matching Hairline UI's
/// `@hairline/status-capsule` + `LightSurface` horizontal wave.
enum CapsuleStatus { idle, working, done, failed }

/// A standard full-width button that plays the exact `@hairline/status-capsule`
/// horizontal `LightSurface` wave:
/// - Defocuses & scales content to peak at `p = 0.36`, swapping the label under
///   the bright ribbon
/// - Sweeps the azure ribbon (`#2563EB` -> `#F0F9FF` -> `#38BDF8`) left-to-right
///   with top/bottom edge hotspots
/// - Trails twinkling starlight dust & 4-point star glints behind the wavefront
/// - Keeps a lit azure rim glow while `done`
class StatusCapsuleButton extends StatefulWidget {
  const StatusCapsuleButton({
    super.key,
    required this.status,
    required this.label,
    this.workingLabel = 'Checking...',
    this.doneLabel = 'Verified',
    this.onPressed,
  });

  final CapsuleStatus status;
  final String label;
  final String workingLabel;
  final String doneLabel;
  final VoidCallback? onPressed;

  @override
  State<StatusCapsuleButton> createState() => _StatusCapsuleButtonState();
}

class _StatusCapsuleButtonState extends State<StatusCapsuleButton>
    with TickerProviderStateMixin {
  // Exact horizontal duration from LightSurface: 1180ms.
  static const Duration _waveDuration = Duration(milliseconds: 1180);

  late final AnimationController _waveController;
  late final AnimationController _shakeController;
  bool _swapped = false;

  @override
  void initState() {
    super.initState();
    _waveController = AnimationController(vsync: this, duration: _waveDuration)
      ..addListener(_onWaveTick);
    _shakeController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 380),
    );
    if (widget.status == CapsuleStatus.done) {
      _waveController.value = 1.0;
      _swapped = true;
    }
  }

  void _onWaveTick() {
    final nextSwapped = _waveController.value >= 0.36;
    if (nextSwapped != _swapped) {
      setState(() => _swapped = nextSwapped);
    }
  }

  @override
  void didUpdateWidget(covariant StatusCapsuleButton oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.status != widget.status) {
      if (widget.status == CapsuleStatus.done) {
        _swapped = false;
        _waveController.forward(from: 0);
      } else if (widget.status == CapsuleStatus.failed) {
        _swapped = false;
        _shakeController.forward(from: 0);
      } else {
        _swapped = false;
        _waveController.reset();
      }
    }
  }

  @override
  void dispose() {
    _waveController.removeListener(_onWaveTick);
    _waveController.dispose();
    _shakeController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final foreground =
        isDark ? const Color(0xFFFAFAFA) : const Color(0xFF09090B);

    final isWorking = widget.status == CapsuleStatus.working;
    final isDone = widget.status == CapsuleStatus.done;
    final isFailed = widget.status == CapsuleStatus.failed;
    final borderRadius = BorderRadius.circular(10);

    // Content swaps at p = 0.36 (deepest defocus under the ribbon)
    final showDoneContent = isDone && _swapped;
    final showWorkingContent = isWorking || (isDone && !_swapped);

    final Widget innerContent;
    if (showDoneContent) {
      innerContent = Row(
        key: const ValueKey('done'),
        mainAxisSize: MainAxisSize.min,
        children: [
          const Icon(Icons.check_rounded, size: 17),
          const SizedBox(width: 6),
          Text(
            widget.doneLabel,
            style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w500),
          ),
        ],
      );
    } else if (showWorkingContent) {
      innerContent = Row(
        key: const ValueKey('working'),
        mainAxisSize: MainAxisSize.min,
        children: [
          SizedBox(
            width: 15,
            height: 15,
            child: CircularProgressIndicator(
              strokeWidth: 2,
              color: isDark ? const Color(0xFF09090B) : Colors.white,
            ),
          ),
          const SizedBox(width: 8),
          Text(
            widget.workingLabel,
            style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w500),
          ),
        ],
      );
    } else {
      innerContent = Text(
        widget.label,
        key: ValueKey(widget.label),
        style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w500),
      );
    }

    return AnimatedBuilder(
      animation: Listenable.merge([_waveController, _shakeController]),
      builder: (context, child) {
        final shakeT = _shakeController.value;
        final dx = _shakeController.isAnimating
            ? math.sin(shakeT * math.pi * 4) * (1 - shakeT) * 5.0
            : 0.0;

        final p = _waveController.isAnimating ? _waveController.value : 0.0;
        final optics = _opticsAt(p);

        return Transform.translate(
          offset: Offset(dx, 0),
          child: AnimatedContainer(
            duration: const Duration(milliseconds: 260),
            decoration: BoxDecoration(
              borderRadius: borderRadius,
              boxShadow: isDone
                  ? [
                      BoxShadow(
                        color: const Color(0xFF60B9FF).withValues(alpha: 0.34),
                        blurRadius: 16,
                        spreadRadius: 0,
                      ),
                      BoxShadow(
                        color: const Color(0xFF3B82F6).withValues(alpha: 0.22),
                        blurRadius: 28,
                        spreadRadius: 1,
                      ),
                    ]
                  : null,
            ),
            child: ClipRRect(
              borderRadius: borderRadius,
              child: Stack(
                children: [
                  SizedBox(
                    width: double.infinity,
                    height: 44,
                    child: FilledButton(
                      onPressed:
                          (isWorking || isDone) ? () {} : widget.onPressed,
                      style: FilledButton.styleFrom(
                        backgroundColor:
                            isFailed ? const Color(0xFFEF4444) : foreground,
                        foregroundColor: isDark && !isFailed
                            ? const Color(0xFF09090B)
                            : Colors.white,
                        disabledBackgroundColor: foreground,
                        disabledForegroundColor:
                            isDark ? const Color(0xFF09090B) : Colors.white,
                        elevation: 0,
                        shape: RoundedRectangleBorder(
                          borderRadius: borderRadius,
                          side: isDone
                              ? BorderSide(
                                  color: const Color(0xFF60B9FF)
                                      .withValues(alpha: 0.75),
                                  width: 1.2,
                                )
                              : BorderSide.none,
                        ),
                      ),
                      child: Transform.scale(
                        scale: optics.scale,
                        child: optics.blur > 0.05
                            ? ImageFiltered(
                                imageFilter: ImageFilter.blur(
                                  sigmaX: optics.blur * 0.6,
                                  sigmaY: optics.blur * 0.6,
                                ),
                                child: innerContent,
                              )
                            : innerContent,
                      ),
                    ),
                  ),

                  // Soft veil at peak defocus
                  if (optics.veil > 0.005)
                    Positioned.fill(
                      child: IgnorePointer(
                        child: ColoredBox(
                          color: const Color(0xFFBAE6FD)
                              .withValues(alpha: optics.veil * 0.45),
                        ),
                      ),
                    ),

                  // Exact LightSurface horizontal ribbon, edge hotspots, and starlight dust
                  if (_waveController.isAnimating)
                    Positioned.fill(
                      child: IgnorePointer(
                        child: CustomPaint(
                          painter: _LightSurfacePainter(
                            progress: _waveController.value,
                            optics: optics,
                            isDarkButton: !isDark,
                          ),
                        ),
                      ),
                    ),
                ],
              ),
            ),
          ),
        );
      },
    );
  }
}

class _Optics {
  const _Optics({
    required this.blur,
    required this.scale,
    required this.wave,
    required this.dust,
    required this.veil,
  });

  final double blur;
  final double scale;
  final double wave;
  final double dust;
  final double veil;
}

/// Exact `opticsAt(progress)` from Hairline UI `light-surface.tsx`.
_Optics _opticsAt(double progress) {
  final p = progress.clamp(0.0, 1.0);
  if (p <= 0 || p >= 1) {
    return const _Optics(blur: 0, scale: 1, wave: 0, dust: 0, veil: 0);
  }
  const swap = 0.36;
  final double focus;
  if (p < swap) {
    focus = math.sin((p / swap) * (math.pi / 2));
  } else if (p < 0.86) {
    focus = math.pow(
      math.cos(((p - swap) / (0.86 - swap)) * (math.pi / 2)),
      1.35,
    ).toDouble();
  } else {
    focus = 0.0;
  }

  final double wave = p < 0.16
      ? math.sin((p / 0.16) * (math.pi / 2))
      : math.pow(1 - (p - 0.16) / 0.84, 1.9).toDouble();

  final double dust = p < 0.18
      ? p / 0.18
      : (p < 0.5 ? 1.0 : math.pow(1 - (p - 0.5) / 0.5, 1.75).toDouble());

  return _Optics(
    blur: focus * 7.8,
    scale: 1 - focus * 0.01,
    wave: wave.clamp(0.0, 1.0),
    dust: dust.clamp(0.0, 1.0),
    veil: focus * 0.24,
  );
}

class _DustParticle {
  const _DustParticle({
    required this.x,
    required this.y,
    required this.size,
    required this.phase,
    required this.twinkle,
    required this.tone,
    required this.star,
  });

  final double x;
  final double y;
  final double size;
  final double phase;
  final double twinkle;
  final int tone;
  final bool star;
}

final List<_DustParticle> _dustField = List.generate(195, (i) {
  double h(double seed) {
    final s = math.sin(seed * 127.1 + 311.7) * 43758.5453123;
    return s - s.floorToDouble();
  }

  return _DustParticle(
    x: h(i + 1.1),
    y: h(i + 3.7),
    size: 0.5 + h(i + 7.3) * 1.15,
    phase: h(i + 11.9) * math.pi * 2,
    twinkle: 5 + h(i + 17.5) * 8,
    tone: i % 3,
    star: i % 10 == 0,
  );
});

class _LightSurfacePainter extends CustomPainter {
  const _LightSurfacePainter({
    required this.progress,
    required this.optics,
    required this.isDarkButton,
  });

  final double progress;
  final _Optics optics;
  final bool isDarkButton;

  // Azure palette from LightSurface
  static const Color _outerFringe = Color(0xFF38BDF8);
  static const Color _core = Color(0xFFF0F9FF);
  static const Color _innerFringe = Color(0xFF2563EB);
  static const List<Color> _sparkle = [
    Color(0xFFFFFFFF),
    Color(0xFFBAE6FD),
    Color(0xFF93C5FD),
  ];

  @override
  void paint(Canvas canvas, Size size) {
    final w = size.width;
    final h = size.height;
    final eased = 1.0 - math.pow(1.0 - progress.clamp(0.0, 1.0), 3).toDouble();
    final x = -w * 0.14 + eased * w * 1.28;
    final half = math.max(46.0, w * 0.14);
    const strength = 0.95;

    final coreColor = isDarkButton ? _core : _outerFringe;

    // 1. Main horizontal ribbon
    final ribbonRect = Rect.fromLTWH(x - half * 1.7, 0, half * 2.8, h);
    final ribbonPaint = Paint()
      ..shader = LinearGradient(
        begin: Alignment.centerLeft,
        end: Alignment.centerRight,
        colors: [
          Colors.transparent,
          _innerFringe.withValues(alpha: 0.88 * optics.wave * strength),
          coreColor.withValues(alpha: 0.98 * optics.wave * strength),
          _outerFringe.withValues(alpha: 0.94 * optics.wave * strength),
          Colors.transparent,
        ],
        stops: const [0.0, 0.28, 0.56, 0.76, 1.0],
      ).createShader(ribbonRect);
    canvas.drawRect(Offset.zero & size, ribbonPaint);

    // 2. Top & bottom edge radial hotspots catching the rim as the ribbon passes
    for (final edgeY in [0.0, h]) {
      final edgeRadius = half * 1.35;
      final edgeRect = Rect.fromCircle(
        center: Offset(x, edgeY),
        radius: edgeRadius,
      );
      final edgePaint = Paint()
        ..shader = RadialGradient(
          colors: [
            coreColor.withValues(alpha: 0.85 * optics.wave),
            _outerFringe.withValues(alpha: 0.6 * optics.wave),
            Colors.transparent,
          ],
          stops: const [0.0, 0.5, 1.0],
        ).createShader(edgeRect);
      canvas.save();
      canvas.clipRect(
        Rect.fromLTWH(0, edgeY == 0 ? 0 : h * 0.5, w, h * 0.5),
      );
      canvas.drawCircle(Offset(x, edgeY), edgeRadius, edgePaint);
      canvas.restore();
    }

    // 3. Starlight dust trailing behind x
    final nowMs = progress * 1180.0;
    for (final d in _dustField) {
      final px = d.x * w;
      final py = d.y * h;
      final behind = x - px;
      if (behind <= -22 || behind >= w * 0.95) continue;

      final fresh = (1.0 - behind.abs() / (w * 0.65)).clamp(0.15, 1.0);
      final a = optics.dust *
          fresh *
          (0.35 + 0.65 * math.sin(nowMs * 0.01 * d.twinkle * 0.2 + d.phase)) *
          0.88;
      if (a <= 0.02) continue;

      final sx = px + (behind * 0.04).clamp(0.0, 12.0);
      final r = d.size * (0.75 + fresh * 0.45);
      final dotColor = _sparkle[d.tone].withValues(alpha: a.clamp(0.0, 1.0));
      canvas.drawCircle(Offset(sx, py), r, Paint()..color = dotColor);

      if (d.star && a > 0.4) {
        final arm = d.size * 3;
        final glintPaint = Paint()
          ..color = _sparkle[0].withValues(alpha: (a * 0.78).clamp(0.0, 1.0))
          ..strokeWidth = 0.7;
        canvas.drawLine(Offset(sx - arm, py), Offset(sx + arm, py), glintPaint);
        canvas.drawLine(Offset(sx, py - arm), Offset(sx, py + arm), glintPaint);
      }
    }
  }

  @override
  bool shouldRepaint(covariant _LightSurfacePainter oldDelegate) =>
      oldDelegate.progress != progress ||
      oldDelegate.isDarkButton != isDarkButton;
}
