import 'package:material_ui/material_ui.dart';

class HistoryFilterState {
  const HistoryFilterState({
    this.startDate,
    this.endDate,
  });

  final DateTime? startDate;
  final DateTime? endDate;

  bool get hasActiveFilters => startDate != null || endDate != null;

  HistoryFilterState copyWith({
    DateTime? startDate,
    DateTime? endDate,
    bool clearStartDate = false,
    bool clearEndDate = false,
  }) {
    return HistoryFilterState(
      startDate: clearStartDate ? null : (startDate ?? this.startDate),
      endDate: clearEndDate ? null : (endDate ?? this.endDate),
    );
  }

  bool matchesDateTime(DateTime? dt) {
    if (!hasActiveFilters) return true;
    if (dt == null) return false;
    final local = dt.toLocal();

    if (startDate != null) {
      final start = DateTime(
        startDate!.year,
        startDate!.month,
        startDate!.day,
      );
      if (local.isBefore(start)) return false;
    }

    if (endDate != null) {
      final end = DateTime(
        endDate!.year,
        endDate!.month,
        endDate!.day,
        23,
        59,
        59,
        999,
      );
      if (local.isAfter(end)) return false;
    }

    return true;
  }
}

/// Capsule-shaped From Date -> To Date range filter bar for all History views.
class HistoryFilterBar extends StatelessWidget {
  const HistoryFilterBar({
    super.key,
    required this.state,
    required this.onChanged,
  });

  final HistoryFilterState state;
  final ValueChanged<HistoryFilterState> onChanged;

  static String _formatShortDate(DateTime d) {
    const months = [
      'Jan',
      'Feb',
      'Mar',
      'Apr',
      'May',
      'Jun',
      'Jul',
      'Aug',
      'Sep',
      'Oct',
      'Nov',
      'Dec',
    ];
    return '${months[d.month - 1]} ${d.day}, ${d.year}';
  }

  Future<void> _pickStartDate(BuildContext context) async {
    final now = DateTime.now();
    final picked = await showDatePicker(
      context: context,
      initialDate: state.startDate ?? state.endDate ?? now,
      firstDate: DateTime(now.year - 2),
      lastDate: state.endDate ?? DateTime(now.year + 1),
    );
    if (picked != null) {
      onChanged(state.copyWith(startDate: picked));
    }
  }

  Future<void> _pickEndDate(BuildContext context) async {
    final now = DateTime.now();
    final picked = await showDatePicker(
      context: context,
      initialDate: state.endDate ?? state.startDate ?? now,
      firstDate: state.startDate ?? DateTime(now.year - 2),
      lastDate: DateTime(now.year + 1),
    );
    if (picked != null) {
      onChanged(state.copyWith(endDate: picked));
    }
  }

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      child: Row(
        children: [
          _FilterCapsule(
            icon: Icons.calendar_today_outlined,
            label: state.startDate != null
                ? 'From · ${_formatShortDate(state.startDate!)}'
                : 'From Date',
            selected: state.startDate != null,
            onTap: () => _pickStartDate(context),
          ),
          const SizedBox(width: 8),
          _FilterCapsule(
            icon: Icons.event_outlined,
            label: state.endDate != null
                ? 'To · ${_formatShortDate(state.endDate!)}'
                : 'To Date',
            selected: state.endDate != null,
            onTap: () => _pickEndDate(context),
          ),
          if (state.hasActiveFilters) ...[
            const SizedBox(width: 8),
            _FilterCapsule(
              icon: Icons.close_rounded,
              label: 'Reset',
              selected: false,
              isDestructive: true,
              onTap: () => onChanged(const HistoryFilterState()),
            ),
          ],
        ],
      ),
    );
  }
}

class _FilterCapsule extends StatelessWidget {
  const _FilterCapsule({
    required this.label,
    required this.selected,
    required this.onTap,
    this.icon,
    this.isDestructive = false,
  });

  final String label;
  final bool selected;
  final VoidCallback onTap;
  final IconData? icon;
  final bool isDestructive;

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final cardColor = isDark ? const Color(0xFF141414) : Colors.white;
    final borderColor =
        isDark ? const Color(0xFF27272A) : const Color(0xFFE4E4E7);
    final foreground =
        isDark ? const Color(0xFFFAFAFA) : const Color(0xFF09090B);
    final muted = isDark ? const Color(0xFFA1A1AA) : const Color(0xFF71717A);
    const destructiveColor = Color(0xFFDC2626);

    final bg = selected ? foreground : cardColor;
    final fg = isDestructive
        ? destructiveColor
        : (selected ? cardColor : foreground);
    final iconColor = isDestructive
        ? destructiveColor
        : (selected ? cardColor : muted);
    final border = isDestructive
        ? destructiveColor.withValues(alpha: 0.45)
        : (selected ? foreground : borderColor);

    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
        decoration: BoxDecoration(
          color: bg,
          borderRadius: BorderRadius.circular(999),
          border: Border.all(color: border),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            if (icon != null) ...[
              Icon(icon, size: 14, color: iconColor),
              const SizedBox(width: 6),
            ],
            Text(
              label,
              style: TextStyle(
                fontSize: 12.5,
                fontWeight: FontWeight.w600,
                color: fg,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
