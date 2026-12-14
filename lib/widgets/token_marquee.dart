import 'package:material_ui/material_ui.dart';

class TokenRequiredItem {
  const TokenRequiredItem({
    required this.name,
    required this.isVeg,
    required this.meal,
  });

  final String name;
  final bool isVeg;
  final String meal;
}

/// Quiet, low-opacity display of the single item requiring a token for the
/// active counter session. Renders nothing when no item is active.
class HairlineTokenMarqueeList extends StatelessWidget {
  const HairlineTokenMarqueeList({
    super.key,
    required this.items,
    this.activeItem,
  });

  final List<TokenRequiredItem> items;
  final String? activeItem;

  @override
  Widget build(BuildContext context) {
    final trimmed = activeItem?.trim();
    if (trimmed == null || trimmed.isEmpty) {
      return const SizedBox.shrink();
    }

    final isDark = Theme.of(context).brightness == Brightness.dark;
    final foreground =
        isDark ? const Color(0xFFFAFAFA) : const Color(0xFF09090B);
    final muted = isDark ? const Color(0xFFA1A1AA) : const Color(0xFF71717A);
    final tokenRed =
        isDark ? const Color(0xFFFF574D) : const Color(0xFFDC2626);

    return Opacity(
      opacity: 0.45,
      child: Row(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Container(
            width: 12,
            height: 12,
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(3),
              border: Border.all(
                color: tokenRed,
                width: 1.3,
              ),
            ),
            alignment: Alignment.center,
            child: Container(
              width: 5,
              height: 5,
              decoration: BoxDecoration(
                color: tokenRed,
                shape: BoxShape.circle,
              ),
            ),
          ),
          const SizedBox(width: 8),
          Flexible(
            child: Text(
              'Token for $trimmed',
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: TextStyle(
                fontSize: 13.5,
                fontWeight: FontWeight.w500,
                color: foreground,
              ),
            ),
          ),
          const SizedBox(width: 6),
          Text(
            '• Required',
            style: TextStyle(
              fontSize: 12,
              color: muted,
            ),
          ),
        ],
      ),
    );
  }
}
