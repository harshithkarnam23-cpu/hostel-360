import 'dart:math' as math;

import 'package:material_ui/material_ui.dart';

/// Exact Flutter port of Hairline UI's `Hide` chameleon stage
/// (`@hairline/create-password`).
///
/// Features:
/// - `HIDE_BODY` + `HIDE_BRANCH` WebP artwork with exact `HIDE_GEO` coordinates
/// - Scale-textured lit stage (`SCALE` pattern)
/// - Animated pupil tracking typing progress + natural blinking
/// - Tail-to-snout camouflage blend (`camo` 0..1) when password is hidden
/// - Exposed state: full color returns, eye squeezes shut, cheek flushes pink
/// - Alarm state: chameleon turns red (hue-rotated) on wrong password
/// - Mouth-open animation synced with tongue flick
/// - Startle hop when password is cleared & pleased wink on sign-in
class HideChameleonStage extends StatefulWidget {
  const HideChameleonStage({
    super.key,
    required this.camo,
    required this.exposed,
    required this.mood,
    required this.lookProgress,
    this.alarm = false,
    this.rigKey,
    this.winkTrigger = 0,
    this.startleTrigger = 0,
  });

  /// 0.0 (full colour) to 1.0 (blended into stage).
  final double camo;

  /// True when password is visible & non-empty (eye shut, cheek flushed).
  final bool exposed;

  /// True when password is wrong (chameleon turns red).
  final bool alarm;

  /// Top-left status caption.
  final String mood;

  /// Horizontal look target (-1.0 left to 1.0 right).
  final double lookProgress;

  /// Optional key placed on Hide's body rig to compute mouth coordinates.
  final GlobalKey? rigKey;

  /// Increment to trigger a wink.
  final int winkTrigger;

  /// Increment to trigger a startle hop.
  final int startleTrigger;

  @override
  State<HideChameleonStage> createState() => _HideChameleonStageState();
}

class _HideChameleonStageState extends State<HideChameleonStage>
    with TickerProviderStateMixin {
  // Exact HIDE_GEO from hide-art.ts (539 x 291)
  static const double _geoW = 539;
  static const double _geoH = 291;
  static const double _branchY = 237.3;
  static const double _branchH = 44;
  static const double _eyeX = 85.3;
  static const double _eyeY = 112.5;
  static const double _pupilRx = 12.2;
  static const double _pupilRy = 14.3;
  static const double _cheekX = 124;
  static const double _cheekY = 146;
  static const double _travel = 15;

  // Hue-rotate -96deg + saturate 1.45 matrix to shift green chameleon -> red
  static const ColorFilter _alarmRedFilter = ColorFilter.matrix([
    0.15, 0.95, -0.10, 0, 18, //
    -0.28, 0.18, 0.12, 0, -10,
    -0.18, 0.12, 0.25, 0, -10,
    0, 0, 0, 1, 0,
  ]);

  late final AnimationController _blinkController;
  late final AnimationController _hopController;

  @override
  void initState() {
    super.initState();
    _blinkController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 210),
    );
    _hopController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 360),
    );
  }

  @override
  void didUpdateWidget(covariant HideChameleonStage oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.winkTrigger != oldWidget.winkTrigger) {
      _blinkController.forward(from: 0).then((_) {
        if (mounted) _blinkController.reverse();
      });
    }
    if (widget.startleTrigger != oldWidget.startleTrigger) {
      _hopController.forward(from: 0);
    }
  }

  @override
  void dispose() {
    _blinkController.dispose();
    _hopController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final stageBase =
        isDark ? const Color(0xFFFAFAFA) : const Color(0xFF18181B);
    final stageFg = isDark ? const Color(0xFF18181B) : Colors.white;

    return ClipRRect(
      borderRadius: BorderRadius.circular(22),
      child: Container(
        decoration: BoxDecoration(
          color: stageBase,
          border: Border.all(
            color: widget.alarm
                ? const Color(0xFFEF4444).withValues(alpha: 0.55)
                : stageFg.withValues(alpha: 0.12),
          ),
          borderRadius: BorderRadius.circular(22),
        ),
        child: LayoutBuilder(
          builder: (context, constraints) {
            final hw = math.min(244.0, constraints.maxWidth * 0.78);
            final stageHeight = hw * 0.54 + 44;
            final scale = hw / _geoW;
            final bodyH = _geoH * scale;
            final branchTop = 30 + hw * (_branchY / _geoW);
            final branchHeight = hw * (_branchH / _geoW);
            final rigLeft = (constraints.maxWidth - hw) / 2 + 10;

            return SizedBox(
              height: stageHeight,
              width: double.infinity,
              child: Stack(
                children: [
                  // Lit stage with fine chameleon scale pattern
                  Positioned.fill(
                    child: CustomPaint(
                      painter: _ScaleStagePainter(foreground: stageFg),
                    ),
                  ),

                  // Branch running across the stage
                  Positioned(
                    left: 0,
                    right: 0,
                    top: branchTop,
                    height: branchHeight,
                    child: Image.asset(
                      'assets/chameleon/hide_branch.webp',
                      fit: BoxFit.fill,
                      filterQuality: FilterQuality.medium,
                    ),
                  ),

                  // Chameleon rig
                  Positioned(
                    key: widget.rigKey,
                    left: rigLeft,
                    top: 30,
                    width: hw,
                    height: bodyH,
                    child: AnimatedBuilder(
                      animation: Listenable.merge(
                        [_blinkController, _hopController],
                      ),
                      builder: (context, _) {
                        final hopT = _hopController.value;
                        final hopDy = _hopController.isAnimating
                            ? -math.sin(hopT * math.pi) * 10.0
                            : 0.0;
                        final effectiveCamo = (widget.exposed || widget.alarm)
                            ? 0.0
                            : widget.camo.clamp(0.0, 1.0);

                        return Transform.translate(
                          offset: Offset(0, hopDy),
                          child: Stack(
                            clipBehavior: Clip.none,
                            children: [
                              // Blended relief layer underneath
                              Positioned.fill(
                                child: Opacity(
                                  opacity: 0.45,
                                  child: ColorFiltered(
                                    colorFilter: const ColorFilter.matrix([
                                      0.2126, 0.7152, 0.0722, 0, 0, //
                                      0.2126, 0.7152, 0.0722, 0, 0,
                                      0.2126, 0.7152, 0.0722, 0, 0,
                                      0, 0, 0, 1, 0,
                                    ]),
                                    child: Image.asset(
                                      'assets/chameleon/hide_body.webp',
                                      fit: BoxFit.fill,
                                    ),
                                  ),
                                ),
                              ),

                              // Full-color green body wiped from tail to snout
                              Positioned.fill(
                                child: TweenAnimationBuilder<double>(
                                  duration: const Duration(milliseconds: 360),
                                  curve: Curves.easeOut,
                                  tween: Tween<double>(end: effectiveCamo),
                                  builder: (context, camoVal, child) {
                                    final keepFraction =
                                        (1.0 - camoVal).clamp(0.0, 1.0);
                                    if (keepFraction <= 0.01) {
                                      return const SizedBox.shrink();
                                    }
                                    return ClipRect(
                                      clipper: _TailWipeClipper(
                                        keepLeftFraction: keepFraction,
                                      ),
                                      child: child,
                                    );
                                  },
                                  child: Image.asset(
                                    'assets/chameleon/hide_body.webp',
                                    fit: BoxFit.fill,
                                    filterQuality: FilterQuality.medium,
                                  ),
                                ),
                              ),

                              // Alarm red overlay when password is wrong
                              Positioned.fill(
                                child: AnimatedOpacity(
                                  duration: const Duration(milliseconds: 260),
                                  curve: Curves.easeOut,
                                  opacity: widget.alarm ? 1.0 : 0.0,
                                  child: ColorFiltered(
                                    colorFilter: _alarmRedFilter,
                                    child: Image.asset(
                                      'assets/chameleon/hide_body.webp',
                                      fit: BoxFit.fill,
                                      filterQuality: FilterQuality.medium,
                                    ),
                                  ),
                                ),
                              ),

                              // Eye, pupil, glint, blush, and shut-eye overlay
                              Positioned.fill(
                                child: CustomPaint(
                                  painter: _HideFacePainter(
                                    scale: scale,
                                    eyeX: _eyeX,
                                    eyeY: _eyeY,
                                    pupilRx: _pupilRx,
                                    pupilRy: _pupilRy,
                                    cheekX: _cheekX,
                                    cheekY: _cheekY,
                                    travel: _travel,
                                    lookX: widget.lookProgress,
                                    lookY: 0.58,
                                    exposed: widget.exposed,
                                    alarm: widget.alarm,
                                    blink: _blinkController.value,
                                  ),
                                ),
                              ),
                            ],
                          ),
                        );
                      },
                    ),
                  ),

                  // Top-left mood caption
                  Positioned(
                    left: 14,
                    top: 12,
                    right: 16,
                    child: AnimatedSwitcher(
                      duration: const Duration(milliseconds: 200),
                      layoutBuilder: (currentChild, previousChildren) => Stack(
                        alignment: Alignment.centerLeft,
                        children: [
                          ...previousChildren,
                          ?currentChild,
                        ],
                      ),
                      child: Text(
                        widget.mood,
                        key: ValueKey(widget.mood),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(
                          fontSize: 12.5,
                          fontWeight: FontWeight.w500,
                          color: widget.alarm
                              ? (isDark
                                  ? const Color(0xFFDC2626)
                                  : const Color(0xFFF87171))
                              : stageFg.withValues(alpha: 0.85),
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            );
          },
        ),
      ),
    );
  }
}

class _TailWipeClipper extends CustomClipper<Rect> {
  const _TailWipeClipper({required this.keepLeftFraction});

  final double keepLeftFraction;

  @override
  Rect getClip(Size size) {
    return Rect.fromLTWH(0, 0, size.width * keepLeftFraction, size.height);
  }

  @override
  bool shouldReclip(covariant _TailWipeClipper oldDelegate) =>
      oldDelegate.keepLeftFraction != keepLeftFraction;
}

class _HideFacePainter extends CustomPainter {
  const _HideFacePainter({
    required this.scale,
    required this.eyeX,
    required this.eyeY,
    required this.pupilRx,
    required this.pupilRy,
    required this.cheekX,
    required this.cheekY,
    required this.travel,
    required this.lookX,
    required this.lookY,
    required this.exposed,
    required this.alarm,
    required this.blink,
  });

  final double scale;
  final double eyeX;
  final double eyeY;
  final double pupilRx;
  final double pupilRy;
  final double cheekX;
  final double cheekY;
  final double travel;
  final double lookX;
  final double lookY;
  final bool exposed;
  final bool alarm;
  final double blink;

  static const Color _pupilColor = Color(0xFF1E3326);
  static const Color _alarmPupilColor = Color(0xFF450A0A);
  static const Color _blushColor = Color(0xFFF472B6);

  @override
  void paint(Canvas canvas, Size size) {
    // Eye & cheek
    final cx = eyeX * scale;
    final cy = eyeY * scale;
    final pupilTone = alarm ? _alarmPupilColor : _pupilColor;

    if (exposed) {
      // Flushed pink cheek
      final blushRect = Rect.fromCenter(
        center: Offset(cheekX * scale, cheekY * scale),
        width: 34 * scale,
        height: 18 * scale,
      );
      final blushPaint = Paint()
        ..shader = RadialGradient(
          colors: [
            _blushColor.withValues(alpha: 0.78),
            _blushColor.withValues(alpha: 0),
          ],
        ).createShader(blushRect);
      canvas.drawOval(blushRect, blushPaint);

      // Squeezed-shut eye arc + two creases
      final shutPaint = Paint()
        ..color = pupilTone
        ..style = PaintingStyle.stroke
        ..strokeWidth = 3.4 * scale
        ..strokeCap = StrokeCap.round;

      final base = Offset((eyeX - 4) * scale, (eyeY + 2) * scale);
      final arc = Path()
        ..moveTo(base.dx - 15 * scale, base.dy + 4 * scale)
        ..quadraticBezierTo(
          base.dx - 2 * scale,
          base.dy - 9 * scale,
          base.dx + 13 * scale,
          base.dy + 3 * scale,
        );
      canvas.drawPath(arc, shutPaint);

      final creasePaint = Paint()
        ..color = pupilTone
        ..style = PaintingStyle.stroke
        ..strokeWidth = 2.6 * scale
        ..strokeCap = StrokeCap.round;
      canvas.drawLine(
        Offset(base.dx + 16 * scale, base.dy - 3 * scale),
        Offset(base.dx + 22 * scale, base.dy - 7 * scale),
        creasePaint,
      );
      canvas.drawLine(
        Offset(base.dx + 17 * scale, base.dy + 4 * scale),
        Offset(base.dx + 24 * scale, base.dy + 4 * scale),
        creasePaint,
      );
      return;
    }

    // Open pupil looking toward the password field + blink squeeze
    final open = (1.0 - blink).clamp(0.06, 1.0);
    final px = cx + lookX.clamp(-1.0, 1.0) * travel * scale;
    final py = cy + lookY.clamp(-1.0, 1.0) * travel * scale;

    final pupilScale = alarm ? 0.78 : 1.0;
    final pupilRect = Rect.fromCenter(
      center: Offset(px, py),
      width: pupilRx * 2 * scale * pupilScale,
      height: pupilRy * 2 * scale * open * pupilScale,
    );
    canvas.drawOval(pupilRect, Paint()..color = pupilTone);

    if (open > 0.25) {
      canvas.drawCircle(
        Offset(px - 4.6 * scale * pupilScale, py - 5.4 * scale * pupilScale),
        3.6 * scale * open * pupilScale,
        Paint()..color = Colors.white.withValues(alpha: 0.95),
      );
    }
  }

  @override
  bool shouldRepaint(covariant _HideFacePainter oldDelegate) =>
      oldDelegate.lookX != lookX ||
      oldDelegate.exposed != exposed ||
      oldDelegate.alarm != alarm ||
      oldDelegate.blink != blink ||
      oldDelegate.scale != scale;
}

class _ScaleStagePainter extends CustomPainter {
  const _ScaleStagePainter({required this.foreground});

  final Color foreground;

  @override
  void paint(Canvas canvas, Size size) {
    final bottomGlow = Paint()
      ..shader = RadialGradient(
        center: Alignment.bottomCenter,
        radius: 0.9,
        colors: [
          foreground.withValues(alpha: 0.16),
          Colors.transparent,
        ],
      ).createShader(Offset.zero & size);
    canvas.drawRect(Offset.zero & size, bottomGlow);

    final scalePaint = Paint()
      ..color = foreground.withValues(alpha: 0.11)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 0.7;
    const w = 12.0;
    const h = 7.0;
    int row = 0;
    for (double y = 0; y < size.height + h; y += h) {
      final dx = row.isOdd ? w / 2 : 0.0;
      for (double x = -w + dx; x < size.width + w; x += w) {
        canvas.drawArc(
          Rect.fromCenter(center: Offset(x, y), width: 10.6, height: 10.6),
          0.15,
          math.pi - 0.3,
          false,
          scalePaint,
        );
      }
      row++;
    }
  }

  @override
  bool shouldRepaint(covariant _ScaleStagePainter oldDelegate) =>
      oldDelegate.foreground != foreground;
}
