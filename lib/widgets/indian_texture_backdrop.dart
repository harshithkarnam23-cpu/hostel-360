import 'package:material_ui/material_ui.dart';

/// 3-layer handcrafted Indian doodle backdrop on pure black with subtle
/// monochrome mandala & peacock linework.
class IndianTextureBackdrop extends StatelessWidget {
  const IndianTextureBackdrop({
    super.key,
    required this.child,
  });

  final Widget child;

  // Invert black-on-white ink to crisp white-on-black, crushing near-white
  // JPEG paper compression artifacts cleanly to pure black.
  static const ColorFilter _invertFilter = ColorFilter.matrix([
    -1.2, 0, 0, 0, 255, //
    0, -1.2, 0, 0, 255,
    0, 0, -1.2, 0, 255,
    0, 0, 0, 1, 0,
  ]);

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    Widget doodle = Image.asset(
      'assets/textures/indian_mandala_doodle.jpg',
      fit: BoxFit.cover,
      width: double.infinity,
      height: double.infinity,
      alignment: Alignment.center,
    );

    if (isDark) {
      doodle = ColorFiltered(
        colorFilter: _invertFilter,
        child: doodle,
      );
    }

    return Stack(
      children: [
        // 1. Complete pure black base layer
        Positioned.fill(
          child: ColoredBox(
            color: isDark ? Colors.black : const Color(0xFFFAFAFA),
          ),
        ),

        // 2. Subtle handcrafted Indian doodle overlay
        Positioned.fill(
          child: IgnorePointer(
            child: Opacity(
              opacity: isDark ? 0.075 : 0.06,
              child: doodle,
            ),
          ),
        ),

        // 3. Radial contrast vignette for UI readability
        Positioned.fill(
          child: IgnorePointer(
            child: Container(
              decoration: BoxDecoration(
                gradient: RadialGradient(
                  center: Alignment.center,
                  radius: 1.5,
                  colors: [
                    Colors.transparent,
                    Colors.black.withValues(alpha: isDark ? 0.72 : 0.08),
                  ],
                ),
              ),
            ),
          ),
        ),

        // 4. Main content foreground
        child,
      ],
    );
  }
}
