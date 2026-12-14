import 'package:material_ui/material_ui.dart';

/// Hairline UI `@hairline/switch` inspired tactile switch with weight,
/// slight overshoot, and async saving spinner.
class HairlineSwitch extends StatefulWidget {
  const HairlineSwitch({
    super.key,
    required this.value,
    required this.onChanged,
  });

  final bool value;
  final Future<void> Function(bool next) onChanged;

  @override
  State<HairlineSwitch> createState() => _HairlineSwitchState();
}

class _HairlineSwitchState extends State<HairlineSwitch> {
  bool _pressed = false;
  bool _saving = false;

  Future<void> _toggle() async {
    if (_saving) return;
    setState(() => _saving = true);
    try {
      await widget.onChanged(!widget.value);
    } finally {
      if (mounted) setState(() => _saving = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final activeTrack =
        isDark ? const Color(0xFFFAFAFA) : const Color(0xFF282570);
    final inactiveTrack =
        isDark ? const Color(0xFF27272A) : const Color(0xFFE2E8F0);
    final thumbColor = widget.value
        ? (isDark ? const Color(0xFF09090B) : Colors.white)
        : Colors.white;

    return GestureDetector(
      onTapDown: (_) => setState(() => _pressed = true),
      onTapUp: (_) => setState(() => _pressed = false),
      onTapCancel: () => setState(() => _pressed = false),
      onTap: _toggle,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 240),
        curve: Curves.easeOutBack,
        width: 50,
        height: 28,
        padding: const EdgeInsets.all(3),
        decoration: BoxDecoration(
          color: widget.value ? activeTrack : inactiveTrack,
          borderRadius: BorderRadius.circular(999),
        ),
        child: AnimatedAlign(
          duration: const Duration(milliseconds: 260),
          curve: Curves.easeOutBack,
          alignment:
              widget.value ? Alignment.centerRight : Alignment.centerLeft,
          child: AnimatedContainer(
            duration: const Duration(milliseconds: 140),
            width: _pressed ? 26 : 22,
            height: 22,
            decoration: BoxDecoration(
              color: thumbColor,
              borderRadius: BorderRadius.circular(999),
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withValues(alpha: 0.18),
                  blurRadius: 4,
                  offset: const Offset(0, 1),
                ),
              ],
            ),
            child: _saving
                ? Padding(
                    padding: const EdgeInsets.all(4),
                    child: CircularProgressIndicator(
                      strokeWidth: 1.8,
                      color: widget.value ? activeTrack : const Color(0xFF64748B),
                    ),
                  )
                : null,
          ),
        ),
      ),
    );
  }
}
