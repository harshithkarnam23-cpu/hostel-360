import 'package:material_ui/material_ui.dart';

/// Hairline UI `@hairline/badge` inspired status pill with a subtle
/// breathing live dot and smooth color/label transitions.
class HairlineBadge extends StatefulWidget {
  const HairlineBadge({
    super.key,
    required this.label,
    required this.color,
    this.showDot = true,
    this.onDarkSurface = false,
  });

  final String label;
  final Color color;
  final bool showDot;
  final bool onDarkSurface;

  @override
  State<HairlineBadge> createState() => _HairlineBadgeState();
}

class _HairlineBadgeState extends State<HairlineBadge>
    with SingleTickerProviderStateMixin {
  late final AnimationController _pulse;

  @override
  void initState() {
    super.initState();
    _pulse = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1600),
    )..repeat(reverse: true);
  }

  @override
  void dispose() {
    _pulse.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final bg = widget.color.withValues(alpha: widget.onDarkSurface ? 0.22 : 0.14);
    final fg = widget.onDarkSurface
        ? Color.lerp(widget.color, Colors.white, 0.35)!
        : widget.color;

    return AnimatedContainer(
      duration: const Duration(milliseconds: 220),
      padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 4),
      decoration: BoxDecoration(
        color: bg,
        borderRadius: BorderRadius.circular(999),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          if (widget.showDot) ...[
            AnimatedBuilder(
              animation: _pulse,
              builder: (context, _) {
                final scale = 0.8 + _pulse.value * 0.35;
                final alpha = 0.65 + _pulse.value * 0.35;
                return Transform.scale(
                  scale: scale,
                  child: Container(
                    width: 6,
                    height: 6,
                    decoration: BoxDecoration(
                      color: fg.withValues(alpha: alpha),
                      shape: BoxShape.circle,
                    ),
                  ),
                );
              },
            ),
            const SizedBox(width: 5),
          ],
          AnimatedSwitcher(
            duration: const Duration(milliseconds: 180),
            child: Text(
              widget.label,
              key: ValueKey(widget.label),
              style: TextStyle(
                fontSize: 11.5,
                fontWeight: FontWeight.w600,
                color: fg,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
