import 'package:material_ui/material_ui.dart';

/// Meta-style bottom attribution footer ("from\n[emblem] SRM Hostels").
class FromSrmHostelsFooter extends StatelessWidget {
  const FromSrmHostelsFooter({super.key});

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    const muted = Color(0xFF71717A);
    final brand = isDark ? const Color(0xFFE4E4E7) : const Color(0xFF18181B);

    return IgnorePointer(
      child: Padding(
        padding: const EdgeInsets.only(bottom: 18),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Text(
              'from',
              style: TextStyle(
                fontSize: 13,
                fontWeight: FontWeight.w400,
                letterSpacing: 0.3,
                color: muted,
              ),
            ),
            const SizedBox(height: 4),
            Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Image.asset(
                  isDark
                      ? 'assets/branding/srm_icon_dark_outlined.png'
                      : 'assets/branding/srm_icon.png',
                  height: 22,
                  filterQuality: FilterQuality.medium,
                ),
                const SizedBox(width: 7),
                Text(
                  'SRM Hostels',
                  style: TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.w600,
                    letterSpacing: 0.4,
                    color: brand,
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
