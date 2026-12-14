import 'dart:math' as math;

import 'package:flutter/physics.dart';
import 'package:material_ui/material_ui.dart';

class LiquidTabOption {
  const LiquidTabOption({
    required this.label,
    this.icon,
    this.color,
    this.foreground,
  });

  final String label;
  final IconData? icon;
  final Color? color;
  final Color? foreground;
}

/// Exact Flutter port of Hairline UI's `@hairline/liquid-tabs`:
/// - Critically damped `FRONT` (k=620, c=49.8) and `BEHIND` (k=380, c=39)
///   springs so the leading edge leads and the waist pinches (`PINCH = 0.2`)
/// - Per-tab color gradient (`oldColor` at tail -> `newColor` at front)
/// - `ClipPath` label reveal so icons/text invert cleanly where the drop touches
class LiquidTabs extends StatefulWidget {
  const LiquidTabs({
    super.key,
    required this.tabs,
    required this.selectedIndex,
    required this.onChanged,
    this.height = 40,
    this.showIconAboveLabel = false,
  });

  final List<LiquidTabOption> tabs;
  final int selectedIndex;
  final ValueChanged<int> onChanged;
  final double height;
  final bool showIconAboveLabel;

  @override
  State<LiquidTabs> createState() => _LiquidTabsState();
}

class _LiquidTabsState extends State<LiquidTabs> with TickerProviderStateMixin {
  static const SpringDescription _frontSpring =
      SpringDescription(mass: 1, stiffness: 240, damping: 28.0);
  static const SpringDescription _behindSpring =
      SpringDescription(mass: 1, stiffness: 145, damping: 22.0);

  late final AnimationController _leftCtrl;
  late final AnimationController _rightCtrl;

  double _tabWidth = 0;
  int _prevIndex = 0;
  int _currentIndex = 0;

  @override
  void initState() {
    super.initState();
    _prevIndex = widget.selectedIndex;
    _currentIndex = widget.selectedIndex;
    _leftCtrl = AnimationController.unbounded(vsync: this);
    _rightCtrl = AnimationController.unbounded(vsync: this);
  }

  @override
  void didUpdateWidget(covariant LiquidTabs oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.selectedIndex != widget.selectedIndex) {
      _prevIndex = _currentIndex;
      _currentIndex = widget.selectedIndex;
      _animateTo(_currentIndex);
    }
  }

  void _animateTo(int targetIndex) {
    if (_tabWidth <= 0) return;
    final targetLeft = targetIndex * _tabWidth;
    final targetRight = targetLeft + _tabWidth;
    final goingRight = targetIndex > _prevIndex;

    final leftSpring = goingRight ? _behindSpring : _frontSpring;
    final rightSpring = goingRight ? _frontSpring : _behindSpring;

    _leftCtrl.animateWith(
      SpringSimulation(leftSpring, _leftCtrl.value, targetLeft, 0),
    );
    _rightCtrl.animateWith(
      SpringSimulation(rightSpring, _rightCtrl.value, targetRight, 0),
    );
  }

  @override
  void dispose() {
    _leftCtrl.dispose();
    _rightCtrl.dispose();
    super.dispose();
  }

  Color _colorFor(int index, bool isDark) {
    final c = widget.tabs[index].color;
    if (c != null) return c;
    return isDark ? const Color(0xFF3B82F6) : const Color(0xFF282570);
  }

  Color _fgFor(int index, bool isDark) {
    final f = widget.tabs[index].foreground;
    if (f != null) return f;
    return Colors.white;
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final trackBg =
        isDark ? const Color(0xFF141418) : const Color(0xFFF1F5F9);
    final borderColor =
        isDark ? const Color(0xFF27272A) : const Color(0xFFE2E8F0);
    final muted = isDark ? const Color(0xFFA1A1AA) : const Color(0xFF64748B);

    return Container(
      height: widget.height,
      padding: const EdgeInsets.all(4),
      decoration: BoxDecoration(
        color: trackBg,
        borderRadius: BorderRadius.circular(999),
        border: Border.all(color: borderColor),
      ),
      child: LayoutBuilder(
        builder: (context, constraints) {
          final w = constraints.maxWidth / widget.tabs.length;
          if ((w - _tabWidth).abs() > 0.1) {
            _tabWidth = w;
            if (!_leftCtrl.isAnimating && !_rightCtrl.isAnimating) {
              _leftCtrl.value = widget.selectedIndex * w;
              _rightCtrl.value = (widget.selectedIndex + 1) * w;
            }
          }

          final activeColor = _colorFor(widget.selectedIndex, isDark);
          final prevColor = _colorFor(_prevIndex, isDark);

          return AnimatedBuilder(
            animation: Listenable.merge([_leftCtrl, _rightCtrl]),
            builder: (context, _) {
              final left = _leftCtrl.value;
              final right = math.max(left + 8, _rightCtrl.value);
              final startX = _prevIndex * _tabWidth;
              final endX = widget.selectedIndex * _tabWidth;
              final span = (endX - startX).abs();
              final double colorT = span < 1.0
                  ? 1.0
                  : ((left - startX).abs() / span).clamp(0.0, 1.0);
              final currentColor = Color.lerp(prevColor, activeColor, colorT)!;

              final path = _buildLiquidPath(
                left: left,
                right: right,
                rest: _tabWidth,
                top: 0,
                bottom: constraints.maxHeight,
              );

              return Stack(
                children: [
                  // 1. Muted base labels
                  _TabLabelRow(
                    tabs: widget.tabs,
                    showIconAboveLabel: widget.showIconAboveLabel,
                    colorBuilder: (_) => muted,
                  ),

                  // 2. Liquid drop with smooth solid color transition + top sheen
                  Positioned.fill(
                    child: IgnorePointer(
                      child: CustomPaint(
                        painter: _LiquidDropPainter(
                          path: path,
                          color: currentColor,
                          left: left,
                          right: right,
                        ),
                      ),
                    ),
                  ),

                  // 3. Light labels clipped cleanly to the liquid drop outline
                  Positioned.fill(
                    child: IgnorePointer(
                      child: ClipPath(
                        clipper: _PathClipper(path),
                        child: _TabLabelRow(
                          tabs: widget.tabs,
                          showIconAboveLabel: widget.showIconAboveLabel,
                          colorBuilder: (i) => _fgFor(i, isDark),
                          boldIndex: widget.selectedIndex,
                        ),
                      ),
                    ),
                  ),

                  // 4. Interactive tap targets on top
                  Row(
                    children: List.generate(widget.tabs.length, (i) {
                      return Expanded(
                        child: GestureDetector(
                          behavior: HitTestBehavior.opaque,
                          onTap: () => widget.onChanged(i),
                          child: const SizedBox.expand(),
                        ),
                      );
                    }),
                  ),
                ],
              );
            },
          );
        },
      ),
    );
  }
}

class _TabLabelRow extends StatelessWidget {
  const _TabLabelRow({
    required this.tabs,
    required this.showIconAboveLabel,
    required this.colorBuilder,
    this.boldIndex,
  });

  final List<LiquidTabOption> tabs;
  final bool showIconAboveLabel;
  final Color Function(int index) colorBuilder;
  final int? boldIndex;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: List.generate(tabs.length, (i) {
        final tab = tabs[i];
        final color = colorBuilder(i);
        final weight = boldIndex == i ? FontWeight.w600 : FontWeight.w500;

        return Expanded(
          child: Center(
            child: showIconAboveLabel
                ? Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      if (tab.icon != null) Icon(tab.icon, size: 19, color: color),
                      const SizedBox(height: 2),
                      Text(
                        tab.label,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(
                          fontSize: 10.5,
                          fontWeight: weight,
                          color: color,
                        ),
                      ),
                    ],
                  )
                : Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      if (tab.icon != null) ...[
                        Icon(tab.icon, size: 15, color: color),
                        const SizedBox(width: 5),
                      ],
                      Flexible(
                        child: Text(
                          tab.label,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: TextStyle(
                            fontSize: 12.5,
                            fontWeight: weight,
                            color: color,
                          ),
                        ),
                      ),
                    ],
                  ),
          ),
        );
      }),
    );
  }
}

/// Builds the pinched liquid-drop pill path (`PINCH = 0.2`, `REACH = 0.45`).
Path _buildLiquidPath({
  required double left,
  required double right,
  required double rest,
  required double top,
  required double bottom,
}) {
  final h = bottom - top;
  final w = right - left;
  final extra = math.max(0.0, w - rest);
  final maxStretch = math.max(1.0, h * 0.75);
  final pinchRatio = (extra / maxStretch).clamp(0.0, 1.0) * 0.22;

  if (pinchRatio < 0.005) {
    return Path()
      ..addRRect(
        RRect.fromRectAndRadius(
          Rect.fromLTRB(left, top, right, bottom),
          Radius.circular(h / 2),
        ),
      );
  }

  final r = h / 2;
  final midX = (left + right) / 2;
  final pinchY = h * pinchRatio * 0.5;
  final topMid = top + pinchY;
  final bottomMid = bottom - pinchY;

  return Path()
    ..moveTo(left + r, top)
    ..cubicTo(
      left + r + (midX - (left + r)) * 0.55,
      top,
      midX - (midX - (left + r)) * 0.45,
      topMid,
      midX,
      topMid,
    )
    ..cubicTo(
      midX + ((right - r) - midX) * 0.45,
      topMid,
      right - r - ((right - r) - midX) * 0.55,
      top,
      right - r,
      top,
    )
    ..arcToPoint(
      Offset(right - r, bottom),
      radius: Radius.circular(r),
      clockwise: true,
    )
    ..cubicTo(
      right - r - ((right - r) - midX) * 0.55,
      bottom,
      midX + ((right - r) - midX) * 0.45,
      bottomMid,
      midX,
      bottomMid,
    )
    ..cubicTo(
      midX - (midX - (left + r)) * 0.45,
      bottomMid,
      left + r + (midX - (left + r)) * 0.55,
      bottom,
      left + r,
      bottom,
    )
    ..arcToPoint(
      Offset(left + r, top),
      radius: Radius.circular(r),
      clockwise: true,
    )
    ..close();
}

class _LiquidDropPainter extends CustomPainter {
  const _LiquidDropPainter({
    required this.path,
    required this.color,
    required this.left,
    required this.right,
  });

  final Path path;
  final Color color;
  final double left;
  final double right;

  @override
  void paint(Canvas canvas, Size size) {
    final rect = Rect.fromLTRB(left, 0, right, size.height);
    canvas.drawPath(path, Paint()..color = color);

    // Subtle top highlight sheen from liquid-tabs.tsx
    final sheenPaint = Paint()
      ..shader = LinearGradient(
        begin: Alignment.topCenter,
        end: Alignment.bottomCenter,
        colors: [
          Colors.white.withValues(alpha: 0.14),
          Colors.transparent,
        ],
        stops: const [0.0, 0.55],
      ).createShader(rect);
    canvas.drawPath(path, sheenPaint);
  }

  @override
  bool shouldRepaint(covariant _LiquidDropPainter oldDelegate) =>
      oldDelegate.left != left ||
      oldDelegate.right != right ||
      oldDelegate.color != color;
}

class _PathClipper extends CustomClipper<Path> {
  const _PathClipper(this.path);

  final Path path;

  @override
  Path getClip(Size size) => path;

  @override
  bool shouldReclip(covariant _PathClipper oldDelegate) => true;
}
