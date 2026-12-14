import 'dart:math' as math;

import 'package:material_ui/material_ui.dart';

/// Hairline UI `@hairline/notification-bell` inspired interactive bell
/// with swing physics and unread badge.
class HairlineNotificationBell extends StatefulWidget {
  const HairlineNotificationBell({
    super.key,
    required this.count,
    required this.onTap,
  });

  final int count;
  final VoidCallback onTap;

  @override
  State<HairlineNotificationBell> createState() =>
      _HairlineNotificationBellState();
}

class _HairlineNotificationBellState extends State<HairlineNotificationBell>
    with SingleTickerProviderStateMixin {
  late final AnimationController _ringController;

  @override
  void initState() {
    super.initState();
    _ringController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 650),
    );
  }

  @override
  void dispose() {
    _ringController.dispose();
    super.dispose();
  }

  void _handleTap() {
    _ringController.forward(from: 0);
    widget.onTap();
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final foreground =
        isDark ? const Color(0xFFFAFAFA) : const Color(0xFF0F172A);

    return IconButton(
      tooltip: 'Hostel notices',
      onPressed: _handleTap,
      icon: Stack(
        clipBehavior: Clip.none,
        children: [
          AnimatedBuilder(
            animation: _ringController,
            builder: (context, child) {
              final t = _ringController.value;
              final angle = _ringController.isAnimating
                  ? math.sin(t * math.pi * 4) * (1 - t) * 0.28
                  : 0.0;
              return Transform.rotate(
                alignment: Alignment.topCenter,
                angle: angle,
                child: child,
              );
            },
            child: Icon(
              Icons.notifications_none_rounded,
              size: 22,
              color: foreground,
            ),
          ),
          if (widget.count > 0)
            Positioned(
              right: -2,
              top: -2,
              child: Container(
                padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 1),
                decoration: BoxDecoration(
                  color: const Color(0xFFDC2626),
                  borderRadius: BorderRadius.circular(999),
                ),
                child: Text(
                  '${widget.count}',
                  style: const TextStyle(
                    fontSize: 9.5,
                    fontWeight: FontWeight.w700,
                    color: Colors.white,
                  ),
                ),
              ),
            ),
        ],
      ),
    );
  }
}
