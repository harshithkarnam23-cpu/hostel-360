import 'dart:math' as math;

import 'package:flutter/physics.dart';
import 'package:hostel_360/main.dart';
import 'package:hostel_360/pages/services/attendance_page.dart';
import 'package:hostel_360/pages/services/home_page.dart';
import 'package:hostel_360/pages/services/laundry_page.dart';
import 'package:hostel_360/pages/services/leave_page.dart';
import 'package:hostel_360/pages/services/mess_page.dart';
import 'package:hostel_360/pages/services/profile_page.dart';
import 'package:hostel_360/widgets/hairline_icons.dart';
import 'package:material_ui/material_ui.dart';

/// Main post-login Material 3 shell hosting `Home`, `Mess`, `Laundry`,
/// `Leave`, and `Attendance`, keeping the standard bottom bar look while
/// animating the active pill with the `@hairline/liquid-tabs` spring effect.
class AppShell extends StatefulWidget {
  const AppShell({
    super.key,
    required this.netId,
  });

  final String netId;

  @override
  State<AppShell> createState() => _AppShellState();
}

class _AppShellState extends State<AppShell> {
  int _selectedIndex = 0;

  final ValueNotifier<int> _messTab = ValueNotifier(0);
  final ValueNotifier<int> _laundryTab = ValueNotifier(0);
  final ValueNotifier<int> _leaveTab = ValueNotifier(0);
  final ValueNotifier<int> _attendanceTab = ValueNotifier(0);

  @override
  void dispose() {
    _messTab.dispose();
    _laundryTab.dispose();
    _leaveTab.dispose();
    _attendanceTab.dispose();
    super.dispose();
  }

  void _navigateTo(int serviceIndex, {int subTab = 0}) {
    setState(() => _selectedIndex = serviceIndex);
    switch (serviceIndex) {
      case 1:
        _messTab.value = subTab;
      case 2:
        _laundryTab.value = subTab;
      case 3:
        _leaveTab.value = subTab;
      case 4:
        _attendanceTab.value = subTab;
    }
  }

  void _openProfile() {
    Navigator.of(context).push<void>(
      MaterialPageRoute<void>(
        builder: (_) => ValueListenableBuilder<ThemeMode>(
          valueListenable: appThemeMode,
          builder: (context, mode, _) {
            return ProfilePage(
              netId: widget.netId,
              themeMode: mode,
              onThemeModeChanged: (next) => appThemeMode.value = next,
            );
          },
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: IndexedStack(
        index: _selectedIndex,
        children: [
          HomePage(
            netId: widget.netId,
            onNavigate: _navigateTo,
            onOpenProfile: _openProfile,
          ),
          MessPage(
            netId: widget.netId,
            onOpenProfile: _openProfile,
            tabIndexListenable: _messTab,
          ),
          LaundryPage(
            netId: widget.netId,
            onOpenProfile: _openProfile,
            tabIndexListenable: _laundryTab,
          ),
          LeavePage(
            netId: widget.netId,
            onOpenProfile: _openProfile,
            tabIndexListenable: _leaveTab,
          ),
          AttendancePage(
            netId: widget.netId,
            onOpenProfile: _openProfile,
            tabIndexListenable: _attendanceTab,
          ),
        ],
      ),
      bottomNavigationBar: _LiquidBottomNavBar(
        selectedIndex: _selectedIndex,
        onSelected: (i) => setState(() => _selectedIndex = i),
      ),
    );
  }
}

/// Standard Material 3 bottom NavigationBar appearance with `@hairline/liquid-tabs`
/// spring-stretched indicator animation when switching tabs.
class _LiquidBottomNavBar extends StatefulWidget {
  const _LiquidBottomNavBar({
    required this.selectedIndex,
    required this.onSelected,
  });

  final int selectedIndex;
  final ValueChanged<int> onSelected;

  @override
  State<_LiquidBottomNavBar> createState() => _LiquidBottomNavBarState();
}

class _LiquidBottomNavBarState extends State<_LiquidBottomNavBar>
    with TickerProviderStateMixin {
  static const _items = [
    (icon: HairlineIcons.home, label: 'Home'),
    (icon: HairlineIcons.utensils, label: 'Mess'),
    (icon: HairlineIcons.washingMachine, label: 'Laundry'),
    (icon: HairlineIcons.idCard, label: 'Leave'),
    (icon: HairlineIcons.shieldCheck, label: 'Attendance'),
  ];

  static const SpringDescription _frontSpring =
      SpringDescription(mass: 1, stiffness: 210, damping: 25.0);
  static const SpringDescription _behindSpring =
      SpringDescription(mass: 1, stiffness: 125, damping: 19.0);
  static const double _pillWidth = 68;
  static const double _pillHeight = 36;

  late final AnimationController _leftCtrl;
  late final AnimationController _rightCtrl;
  double _slotWidth = 0;
  int _prevIndex = 0;

  @override
  void initState() {
    super.initState();
    _prevIndex = widget.selectedIndex;
    _leftCtrl = AnimationController.unbounded(vsync: this);
    _rightCtrl = AnimationController.unbounded(vsync: this);
  }

  @override
  void didUpdateWidget(covariant _LiquidBottomNavBar oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.selectedIndex != widget.selectedIndex) {
      _prevIndex = oldWidget.selectedIndex;
      _animateTo(widget.selectedIndex);
    }
  }

  void _animateTo(int targetIndex) {
    if (_slotWidth <= 0) return;
    final targetLeft =
        targetIndex * _slotWidth + (_slotWidth - _pillWidth) / 2;
    final targetRight = targetLeft + _pillWidth;
    final goingRight = targetIndex > _prevIndex;

    _leftCtrl.animateWith(
      SpringSimulation(
        goingRight ? _behindSpring : _frontSpring,
        _leftCtrl.value,
        targetLeft,
        0,
      ),
    );
    _rightCtrl.animateWith(
      SpringSimulation(
        goingRight ? _frontSpring : _behindSpring,
        _rightCtrl.value,
        targetRight,
        0,
      ),
    );
  }

  @override
  void dispose() {
    _leftCtrl.dispose();
    _rightCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final barBg = isDark ? const Color(0xFF1A1816) : const Color(0xFFFFFDF8);
    final borderColor =
        isDark ? const Color(0xFF2E2A26) : const Color(0xFFDAD2C4);
    final foreground =
        isDark ? const Color(0xFFF5F2EB) : const Color(0xFF1C1917);
    final muted = isDark ? const Color(0xFFA8A29E) : const Color(0xFF6B645C);
    final indicatorColor =
        foreground.withValues(alpha: isDark ? 0.18 : 0.13);

    return Container(
      decoration: BoxDecoration(
        color: barBg,
        border: Border(top: BorderSide(color: borderColor, width: 1)),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: isDark ? 0.35 : 0.08),
            blurRadius: 8,
            offset: const Offset(0, -2),
          ),
        ],
      ),
      child: SafeArea(
        top: false,
        child: SizedBox(
          height: 78,
          child: LayoutBuilder(
            builder: (context, constraints) {
              final slotW = constraints.maxWidth / _items.length;
              if ((slotW - _slotWidth).abs() > 0.1) {
                _slotWidth = slotW;
                if (!_leftCtrl.isAnimating && !_rightCtrl.isAnimating) {
                  final left =
                      widget.selectedIndex * slotW + (slotW - _pillWidth) / 2;
                  _leftCtrl.value = left;
                  _rightCtrl.value = left + _pillWidth;
                }
              }

              return Stack(
                children: [
                  // Liquid indicator pill behind the active icon
                  Positioned.fill(
                    child: IgnorePointer(
                      child: AnimatedBuilder(
                        animation: Listenable.merge([_leftCtrl, _rightCtrl]),
                        builder: (context, _) {
                          return CustomPaint(
                            painter: _BottomLiquidIndicatorPainter(
                              left: _leftCtrl.value,
                              right: math.max(
                                _leftCtrl.value + 12,
                                _rightCtrl.value,
                              ),
                              rest: _pillWidth,
                              top: 12,
                              bottom: 12 + _pillHeight,
                              color: indicatorColor,
                            ),
                          );
                        },
                      ),
                    ),
                  ),

                  // Standard NavigationBar icon + label destinations
                  Row(
                    children: List.generate(_items.length, (i) {
                      final item = _items[i];
                      final selected = i == widget.selectedIndex;
                      return Expanded(
                        child: GestureDetector(
                          behavior: HitTestBehavior.opaque,
                          onTap: () => widget.onSelected(i),
                          child: Column(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              SizedBox(
                                height: _pillHeight,
                                child: Center(
                                  child: HairlineIcon(
                                    item.icon,
                                    size: 26,
                                    color: selected ? foreground : muted,
                                    active: selected,
                                  ),
                                ),
                              ),
                              const SizedBox(height: 4),
                              Text(
                                item.label,
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: TextStyle(
                                  fontSize: 12,
                                  fontWeight: selected
                                      ? FontWeight.w600
                                      : FontWeight.w500,
                                  color: selected ? foreground : muted,
                                ),
                              ),
                            ],
                          ),
                        ),
                      );
                    }),
                  ),
                ],
              );
            },
          ),
        ),
      ),
    );
  }
}

class _BottomLiquidIndicatorPainter extends CustomPainter {
  const _BottomLiquidIndicatorPainter({
    required this.left,
    required this.right,
    required this.rest,
    required this.top,
    required this.bottom,
    required this.color,
  });

  final double left;
  final double right;
  final double rest;
  final double top;
  final double bottom;
  final Color color;

  @override
  void paint(Canvas canvas, Size size) {
    final h = bottom - top;
    final w = right - left;
    final extra = math.max(0.0, w - rest);
    final maxStretch = math.max(1.0, h * 0.55);
    final pinchRatio = (extra / maxStretch).clamp(0.0, 1.0) * 0.28;

    final Path path;
    if (pinchRatio < 0.005) {
      path = Path()
        ..addRRect(
          RRect.fromRectAndRadius(
            Rect.fromLTRB(left, top, right, bottom),
            Radius.circular(h / 2),
          ),
        );
    } else {
      final r = h / 2;
      final midX = (left + right) / 2;
      final pinchY = h * pinchRatio * 0.5;
      final topMid = top + pinchY;
      final bottomMid = bottom - pinchY;
      path = Path()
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

    canvas.drawPath(path, Paint()..color = color);
  }

  @override
  bool shouldRepaint(covariant _BottomLiquidIndicatorPainter oldDelegate) =>
      oldDelegate.left != left ||
      oldDelegate.right != right ||
      oldDelegate.color != color;
}
