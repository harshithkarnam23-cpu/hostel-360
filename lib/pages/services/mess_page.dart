import 'dart:async';
import 'dart:ui' show ImageFilter;

import 'package:hostel_360/services/ad_service.dart';
import 'package:hostel_360/services/mess_schedule.dart';
import 'package:hostel_360/services/mess_token_verifier.dart';
import 'package:hostel_360/services/screen_security.dart';
import 'package:hostel_360/services/session_service.dart';
import 'package:hostel_360/widgets/ad_banner_widget.dart';
import 'package:hostel_360/widgets/hairline_icons.dart';
import 'package:hostel_360/widgets/liquid_tabs.dart';
import 'package:hostel_360/widgets/live_qr.dart';
import 'package:hostel_360/widgets/passkey_button.dart';
import 'package:hostel_360/widgets/pay_button.dart';
import 'package:hostel_360/widgets/token_marquee.dart';
import 'package:material_ui/material_ui.dart';

/// Mess Menu page with a top-aligned day-of-week arrow switcher
/// (`Monday` .. `Sunday`) and `LiquidTabs` meal selector
/// (`Breakfast`, `Lunch`, `Snacks`, `Dinner`).
class MessPage extends StatefulWidget {
  const MessPage({
    super.key,
    required this.netId,
    this.onOpenProfile,
    this.tabIndexListenable,
  });

  final String netId;
  final VoidCallback? onOpenProfile;
  final ValueNotifier<int>? tabIndexListenable;

  @override
  State<MessPage> createState() => _MessPageState();
}

class _MenuItem {
  const _MenuItem(
    this.name, {
    this.isVeg = true,
    this.qty = 'Unlimited',
  });

  final String name;
  final bool isVeg;
  final String qty;
}

class _MessPageState extends State<MessPage> {
  int _selectedDay = 0; // Monday by default
  int _selectedMeal = 1; // Lunch by default

  static const _days = [
    'Monday',
    'Tuesday',
    'Wednesday',
    'Thursday',
    'Friday',
    'Saturday',
    'Sunday',
  ];

  static const _mealTimings = MessSchedule.mealTimings;

  bool get _isTokenCounterActive => MessSchedule.isTokenCounterActive();

  static const List<List<List<_MenuItem>>> _weeklyMenu = [
    // Monday
    [
      [
        _MenuItem('Idli', qty: '4 pcs'),
        _MenuItem('Medu Vada', qty: '2 pcs'),
        _MenuItem('Sambar'),
        _MenuItem('Coconut Chutney'),
        _MenuItem('Tomato Chutney'),
        _MenuItem('Bread, Butter & Jam', qty: '2 slices'),
        _MenuItem('Boiled Eggs', isVeg: false, qty: '2 pcs'),
        _MenuItem('Sprouts Salad', qty: '1 bowl'),
        _MenuItem('Banana', qty: '1 pc'),
        _MenuItem('Filter Coffee', qty: '1 cup'),
        _MenuItem('Masala Tea', qty: '1 cup'),
        _MenuItem('Hot Milk', qty: '1 glass'),
      ],
      [
        _MenuItem('Paneer Butter Masala', qty: '1 bowl'),
        _MenuItem('Dal Tadka'),
        _MenuItem('Steamed Rice'),
        _MenuItem('Chapati'),
        _MenuItem('Sambar'),
        _MenuItem('Rasam'),
        _MenuItem('Curd', qty: '1 cup'),
        _MenuItem('Mix Veg Poriyal'),
        _MenuItem('Fryums & Papad'),
        _MenuItem('Green Salad'),
        _MenuItem('Mango Pickle'),
        _MenuItem('Sweet Boondi', qty: '1 scoop'),
      ],
      [
        _MenuItem('Samosa', qty: '2 pcs'),
        _MenuItem('Mint Chutney'),
        _MenuItem('Masala Chai', qty: '1 cup'),
        _MenuItem('Banana', qty: '1 pc'),
        _MenuItem('Roasted Peanuts', qty: '1 cup'),
      ],
      [
        _MenuItem('Rajma Masala', qty: '1 bowl'),
        _MenuItem('Aloo Gobi'),
        _MenuItem('Phulka'),
        _MenuItem('Jeera Rice'),
        _MenuItem('Yellow Dal'),
        _MenuItem('Curd', qty: '1 cup'),
        _MenuItem('Onion Salad'),
        _MenuItem('Pickle'),
        _MenuItem('Gulab Jamun', qty: '2 pcs'),
        _MenuItem('Warm Milk', qty: '1 glass'),
      ],
    ],
    // Tuesday
    [
      [
        _MenuItem('Masala Dosa', qty: 'Live Counter'),
        _MenuItem('Poha'),
        _MenuItem('Sambar'),
        _MenuItem('Coconut Chutney'),
        _MenuItem('Kara Chutney'),
        _MenuItem('Bread & Jam', qty: '2 slices'),
        _MenuItem('Omelette', isVeg: false, qty: 'Token'),
        _MenuItem('Cornflakes', qty: '1 bowl'),
        _MenuItem('Filter Coffee', qty: '1 cup'),
        _MenuItem('Tea / Milk', qty: '1 cup'),
      ],
      [
        _MenuItem('Mix Veg Curry', qty: '1 bowl'),
        _MenuItem('Veg Pulao'),
        _MenuItem('Roti'),
        _MenuItem('Sambar'),
        _MenuItem('Dal Fry'),
        _MenuItem('Rasam'),
        _MenuItem('Buttermilk', qty: '1 glass'),
        _MenuItem('Cabbage Fry'),
        _MenuItem('Papad'),
        _MenuItem('Green Salad'),
        _MenuItem('Lemon Pickle'),
      ],
      [
        _MenuItem('Veg Puff', qty: '1 pc'),
        _MenuItem('Tomato Sauce'),
        _MenuItem('Filter Coffee', qty: '1 cup'),
        _MenuItem('Seasonal Fruit', qty: '1 pc'),
      ],
      [
        _MenuItem('Kadai Paneer', qty: '1 bowl'),
        _MenuItem('Bhindi Masala'),
        _MenuItem('Chapati'),
        _MenuItem('Steamed Rice'),
        _MenuItem('Dal Fry'),
        _MenuItem('Rasam'),
        _MenuItem('Curd', qty: '1 cup'),
        _MenuItem('Salad'),
        _MenuItem('Pickle'),
        _MenuItem('Ice Cream', qty: '1 scoop'),
      ],
    ],
    // Wednesday
    [
      [
        _MenuItem('Pongal'),
        _MenuItem('Medu Vada', qty: '2 pcs'),
        _MenuItem('Gotsu'),
        _MenuItem('Coconut Chutney'),
        _MenuItem('Omelette', isVeg: false, qty: 'Token'),
        _MenuItem('Cornflakes', qty: '1 bowl'),
        _MenuItem('Bread & Butter', qty: '2 slices'),
        _MenuItem('Sprouts', qty: '1 bowl'),
        _MenuItem('Filter Coffee', qty: '1 cup'),
        _MenuItem('Milk', qty: '1 glass'),
      ],
      [
        _MenuItem('Chole Masala', qty: '1 bowl'),
        _MenuItem('Aloo Fry'),
        _MenuItem('Steamed Rice'),
        _MenuItem('Phulka'),
        _MenuItem('Rasam'),
        _MenuItem('Dal Tadka'),
        _MenuItem('Curd', qty: '1 cup'),
        _MenuItem('Papad'),
        _MenuItem('Cucumber Salad'),
        _MenuItem('Pickle'),
        _MenuItem('Payasam', qty: '1 cup'),
      ],
      [
        _MenuItem('Pani Puri / Bhel', qty: '1 plate'),
        _MenuItem('Lemon Tea', qty: '1 cup'),
        _MenuItem('Apple', qty: '1 pc'),
        _MenuItem('Masala Corn', qty: '1 cup'),
      ],
      [
        _MenuItem('Chicken Curry', isVeg: false, qty: 'Token'),
        _MenuItem('Dal Makhani'),
        _MenuItem('Jeera Rice'),
        _MenuItem('Roti'),
        _MenuItem('Veg Kurma'),
        _MenuItem('Curd', qty: '1 cup'),
        _MenuItem('Onion Rings'),
        _MenuItem('Pickle'),
        _MenuItem('Kheer', qty: '1 cup'),
        _MenuItem('Hot Milk', qty: '1 glass'),
      ],
    ],
    // Thursday
    [
      [
        _MenuItem('Puri', qty: '4 pcs'),
        _MenuItem('Aloo Bhaji'),
        _MenuItem('Rava Upma'),
        _MenuItem('Chutney'),
        _MenuItem('Boiled Eggs', isVeg: false, qty: '2 pcs'),
        _MenuItem('Bread & Jam', qty: '2 slices'),
        _MenuItem('Sprouts', qty: '1 bowl'),
        _MenuItem('Tea', qty: '1 cup'),
        _MenuItem('Filter Coffee', qty: '1 cup'),
        _MenuItem('Milk', qty: '1 glass'),
      ],
      [
        _MenuItem('Aloo Matar', qty: '1 bowl'),
        _MenuItem('Palak Dal'),
        _MenuItem('Steamed Rice'),
        _MenuItem('Roti'),
        _MenuItem('Sambar'),
        _MenuItem('Rasam'),
        _MenuItem('Boondi Raita', qty: '1 cup'),
        _MenuItem('Beans Poriyal'),
        _MenuItem('Papad'),
        _MenuItem('Salad'),
        _MenuItem('Pickle'),
      ],
      [
        _MenuItem('Onion Pakoda', qty: '1 plate'),
        _MenuItem('Green Chutney'),
        _MenuItem('Masala Chai', qty: '1 cup'),
        _MenuItem('Orange', qty: '1 pc'),
      ],
      [
        _MenuItem('Gobi Manchurian', qty: '1 bowl'),
        _MenuItem('Veg Fried Rice'),
        _MenuItem('Chapati'),
        _MenuItem('Veg Noodles'),
        _MenuItem('Hot & Sour Soup', qty: '1 cup'),
        _MenuItem('Dal Fry'),
        _MenuItem('Curd', qty: '1 cup'),
        _MenuItem('Salad'),
        _MenuItem('Fruit Salad', qty: '1 cup'),
        _MenuItem('Milk', qty: '1 glass'),
      ],
    ],
    // Friday
    [
      [
        _MenuItem('Rava Dosa', qty: 'Live Counter'),
        _MenuItem('Semiya Upma'),
        _MenuItem('Sambar'),
        _MenuItem('Coconut Chutney'),
        _MenuItem('Sprouts', qty: '1 bowl'),
        _MenuItem('Bread & Butter', qty: '2 slices'),
        _MenuItem('Boiled Eggs', isVeg: false, qty: '2 pcs'),
        _MenuItem('Filter Coffee', qty: '1 cup'),
        _MenuItem('Tea', qty: '1 cup'),
        _MenuItem('Milk', qty: '1 glass'),
      ],
      [
        _MenuItem('Veg Biryani'),
        _MenuItem('Mirchi Ka Salan'),
        _MenuItem('Boondi Raita', qty: '1 cup'),
        _MenuItem('Steamed Rice'),
        _MenuItem('Chapati'),
        _MenuItem('Dal Tadka'),
        _MenuItem('Rasam'),
        _MenuItem('Fryums'),
        _MenuItem('Onion Salad'),
        _MenuItem('Pickle'),
        _MenuItem('Kesari Sweet', qty: '1 scoop'),
      ],
      [
        _MenuItem('Pav Bhaji', qty: '1 plate'),
        _MenuItem('Butter Pav', qty: '2 pcs'),
        _MenuItem('Cold Coffee', qty: '1 glass'),
        _MenuItem('Banana', qty: '1 pc'),
      ],
      [
        _MenuItem('Paneer Masala', qty: '1 bowl'),
        _MenuItem('Bhindi Fry'),
        _MenuItem('Phulka'),
        _MenuItem('Steamed Rice'),
        _MenuItem('Yellow Dal'),
        _MenuItem('Rasam'),
        _MenuItem('Curd', qty: '1 cup'),
        _MenuItem('Salad'),
        _MenuItem('Semiyan Payasam', qty: '1 cup'),
        _MenuItem('Milk', qty: '1 glass'),
      ],
    ],
    // Saturday
    [
      [
        _MenuItem('Aloo Paratha', qty: '2 pcs'),
        _MenuItem('Curd', qty: '1 cup'),
        _MenuItem('Mango Pickle'),
        _MenuItem('Poha'),
        _MenuItem('Bread & Butter', qty: '2 slices'),
        _MenuItem('Omelette', isVeg: false, qty: 'Token'),
        _MenuItem('Sprouts', qty: '1 bowl'),
        _MenuItem('Tea', qty: '1 cup'),
        _MenuItem('Filter Coffee', qty: '1 cup'),
        _MenuItem('Milk', qty: '1 glass'),
      ],
      [
        _MenuItem('Kadi Pakoda', qty: '1 bowl'),
        _MenuItem('Jeera Aloo'),
        _MenuItem('Steamed Rice'),
        _MenuItem('Chapati'),
        _MenuItem('Dal Fry'),
        _MenuItem('Sambar'),
        _MenuItem('Curd', qty: '1 cup'),
        _MenuItem('Papad'),
        _MenuItem('Green Salad'),
        _MenuItem('Pickle'),
      ],
      [
        _MenuItem('Bread Pakoda', qty: '2 pcs'),
        _MenuItem('Tamarind Chutney'),
        _MenuItem('Masala Chai', qty: '1 cup'),
        _MenuItem('Watermelon', qty: '1 plate'),
      ],
      [
        _MenuItem('Egg Masala', isVeg: false, qty: 'Token'),
        _MenuItem('Chana Masala'),
        _MenuItem('Roti'),
        _MenuItem('Veg Pulao'),
        _MenuItem('Dal Tadka'),
        _MenuItem('Raita', qty: '1 cup'),
        _MenuItem('Salad'),
        _MenuItem('Pickle'),
        _MenuItem('Carrot Halwa', qty: '1 scoop'),
        _MenuItem('Milk', qty: '1 glass'),
      ],
    ],
    // Sunday
    [
      [
        _MenuItem('Chole Bhature', qty: '2 pcs'),
        _MenuItem('Poha'),
        _MenuItem('Pickle'),
        _MenuItem('Boiled Eggs', isVeg: false, qty: '2 pcs'),
        _MenuItem('Fresh Fruit', qty: '1 bowl'),
        _MenuItem('Bread & Jam', qty: '2 slices'),
        _MenuItem('Cornflakes', qty: '1 bowl'),
        _MenuItem('Filter Coffee', qty: '1 cup'),
        _MenuItem('Tea', qty: '1 cup'),
        _MenuItem('Milk', qty: '1 glass'),
      ],
      [
        _MenuItem('Special Biryani'),
        _MenuItem('Paneer Tikka Masala', qty: '1 bowl'),
        _MenuItem('Chicken Curry', isVeg: false, qty: 'Token'),
        _MenuItem('Onion Raita', qty: '1 cup'),
        _MenuItem('Steamed Rice'),
        _MenuItem('Roti'),
        _MenuItem('Dal Fry'),
        _MenuItem('Rasam'),
        _MenuItem('Papad'),
        _MenuItem('Green Salad'),
        _MenuItem('Gulab Jamun', qty: '2 pcs'),
      ],
      [
        _MenuItem('Veg Cutlet', qty: '2 pcs'),
        _MenuItem('Tomato Ketchup'),
        _MenuItem('Tea / Coffee', qty: '1 cup'),
        _MenuItem('Mango Shake', qty: '1 glass'),
      ],
      [
        _MenuItem('Moong Dal Khichdi'),
        _MenuItem('Aloo Jeera'),
        _MenuItem('Phulka'),
        _MenuItem('Mixed Dal'),
        _MenuItem('Curd', qty: '1 cup'),
        _MenuItem('Papad'),
        _MenuItem('Pickle'),
        _MenuItem('Salad'),
        _MenuItem('Ice Cream', qty: '1 scoop'),
        _MenuItem('Warm Milk', qty: '1 glass'),
      ],
    ],
  ];

  void _prevDay() {
    setState(() {
      _selectedDay = (_selectedDay - 1 + _days.length) % _days.length;
    });
  }

  void _nextDay() {
    setState(() {
      _selectedDay = (_selectedDay + 1) % _days.length;
    });
  }

  @override
  void initState() {
    super.initState();
    ScreenSecurity.initListener();
    widget.tabIndexListenable?.addListener(_onExternalTabChange);
  }

  @override
  void didUpdateWidget(covariant MessPage oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.tabIndexListenable != widget.tabIndexListenable) {
      oldWidget.tabIndexListenable?.removeListener(_onExternalTabChange);
      widget.tabIndexListenable?.addListener(_onExternalTabChange);
    }
  }

  @override
  void dispose() {
    widget.tabIndexListenable?.removeListener(_onExternalTabChange);
    super.dispose();
  }

  void _onExternalTabChange() {
    final notifier = widget.tabIndexListenable;
    if (notifier == null || notifier.value != 1 || !mounted) return;
    notifier.value = 0;
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) _openTokenSheet();
    });
  }

  static List<TokenRequiredItem> get _tokenRequiredItems {
    const mealNames = ['Breakfast', 'Lunch', 'Snacks', 'Dinner'];
    final seen = <String>{};
    final result = <TokenRequiredItem>[];
    for (final dayMeals in _weeklyMenu) {
      for (int m = 0; m < dayMeals.length; m++) {
        for (final item in dayMeals[m]) {
          if (item.qty == 'Token') {
            final key = '${item.name}-${mealNames[m]}';
            if (seen.add(key)) {
              result.add(
                TokenRequiredItem(
                  name: item.name,
                  isVeg: item.isVeg,
                  meal: mealNames[m],
                ),
              );
            }
          }
        }
      }
    }
    return result;
  }

  void _openTokenSheet() {
    final dayName = _days[_selectedDay];
    final mealInfo = _mealTimings[_selectedMeal];
    final isCounterActive = _isTokenCounterActive;

    Navigator.of(context).push<void>(
      PageRouteBuilder<void>(
        transitionDuration: const Duration(milliseconds: 220),
        reverseTransitionDuration: const Duration(milliseconds: 200),
        pageBuilder: (_, _, _) => _MealTokenPage(
          netId: widget.netId,
          dayName: dayName,
          mealName: mealInfo.name,
          mealTime: mealInfo.time,
          isCounterActive: isCounterActive,
          tokenItems: _tokenRequiredItems,
        ),
        transitionsBuilder: (_, animation, _, child) {
          final slide = Tween<Offset>(
            begin: const Offset(1, 0),
            end: Offset.zero,
          ).animate(
            CurvedAnimation(parent: animation, curve: Curves.easeOutCubic),
          );
          return SlideTransition(position: slide, child: child);
        },
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final bgColor =
        isDark ? const Color(0xFF09090B) : const Color(0xFFFAFAFA);
    final cardColor = isDark ? const Color(0xFF141414) : Colors.white;
    final dividerColor =
        isDark ? const Color(0xFF27272A) : const Color(0xFFE4E4E7);
    final foreground =
        isDark ? const Color(0xFFFAFAFA) : const Color(0xFF09090B);
    final muted = isDark ? const Color(0xFFA1A1AA) : const Color(0xFF71717A);

    final dayName = _days[_selectedDay];
    final mealInfo = _mealTimings[_selectedMeal];
    final items = _weeklyMenu[_selectedDay][_selectedMeal];

    return ValueListenableBuilder<bool>(
      valueListenable: MessSchedule.counterActiveNotifier,
      builder: (context, _, _) {
        final isCounterActive = _isTokenCounterActive;
        final tokenColor =
            isCounterActive ? const Color(0xFF16A34A) : const Color(0xFFDC2626);

        return Scaffold(
      backgroundColor: bgColor,
      floatingActionButtonLocation: FloatingActionButtonLocation.endFloat,
      floatingActionButton: Padding(
        padding: const EdgeInsets.only(bottom: 6, right: 4),
        child: Material(
          color: tokenColor,
          elevation: 0,
          borderRadius: BorderRadius.circular(22),
          child: InkWell(
            onTap: _openTokenSheet,
            borderRadius: BorderRadius.circular(22),
            child: const SizedBox(
              width: 84,
              height: 84,
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  HairlineIcon(
                    HairlineIcons.qrCode,
                    size: 40,
                    color: Colors.white,
                    active: false,
                  ),
                  SizedBox(height: 3),
                  Text(
                    'Token',
                    style: TextStyle(
                      fontSize: 13,
                      fontWeight: FontWeight.w700,
                      color: Colors.white,
                      letterSpacing: 0.2,
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
      bottomNavigationBar: AdService.adsEnabled
          ? const AdBannerWidget(slot: AdBannerSlot.messMenu)
          : null,
      body: SafeArea(
        bottom: false,
        child: ListView(
          padding: const EdgeInsets.fromLTRB(16, 20, 16, 110),
          children: [
            // Top-aligned Day Switcher (neutral pill)
            _DayPillSwitcher(
              dayName: dayName,
              onPrev: _prevDay,
              onNext: _nextDay,
            ),

            const SizedBox(height: 10),

            // Meal selector (Breakfast, Lunch, Snacks, Dinner)
            LiquidTabs(
              height: 50,
              tabs: const [
                LiquidTabOption(label: 'Breakfast', color: Color(0xFFD97706)),
                LiquidTabOption(label: 'Lunch', color: Color(0xFFEA580C)),
                LiquidTabOption(label: 'Snacks', color: Color(0xFF059669)),
                LiquidTabOption(label: 'Dinner', color: Color(0xFF7C3AED)),
              ],
              selectedIndex: _selectedMeal,
              onChanged: (i) => setState(() => _selectedMeal = i),
            ),

            const SizedBox(height: 16),

            // Unified Meal Menu List Card
            _MenuListCard(
              mealName: mealInfo.name,
              mealTime: mealInfo.time,
              isServingNow: isCounterActive,
              items: items,
              isDark: isDark,
              cardColor: cardColor,
              dividerColor: dividerColor,
              foreground: foreground,
              muted: muted,
            ),
          ],
        ),
      ),
        );
      },
    );
  }
}

class _MenuListCard extends StatelessWidget {
  const _MenuListCard({
    required this.mealName,
    required this.mealTime,
    required this.isServingNow,
    required this.items,
    required this.isDark,
    required this.cardColor,
    required this.dividerColor,
    required this.foreground,
    required this.muted,
  });

  final String mealName;
  final String mealTime;
  final bool isServingNow;
  final List<_MenuItem> items;
  final bool isDark;
  final Color cardColor;
  final Color dividerColor;
  final Color foreground;
  final Color muted;

  @override
  Widget build(BuildContext context) {
    final servingColor =
        isDark ? const Color(0xFF30D158) : const Color(0xFF248A3D);
    final secondaryBg =
        isDark ? const Color(0xFF27272A) : const Color(0xFFF4F4F5);

    return Container(
      width: double.infinity,
      color: cardColor,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 14, 16, 12),
            child: Row(
              children: [
                Expanded(
                  child: Text(
                    '${mealName.toUpperCase()} · $mealTime',
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(
                      fontSize: 11.5,
                      fontWeight: FontWeight.w600,
                      letterSpacing: 0.6,
                      color: muted,
                    ),
                  ),
                ),
                const SizedBox(width: 8),
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 9,
                    vertical: 4,
                  ),
                  decoration: BoxDecoration(
                    color: isServingNow ? servingColor : secondaryBg,
                    borderRadius: BorderRadius.circular(999),
                  ),
                  child: Text(
                    isServingNow ? 'Serving Now' : 'Scheduled',
                    style: TextStyle(
                      fontSize: 11,
                      fontWeight: FontWeight.w600,
                      color: isServingNow ? Colors.white : muted,
                    ),
                  ),
                ),
              ],
            ),
          ),
          Divider(height: 1, thickness: 1, color: dividerColor),
          for (int i = 0; i < items.length; i++) ...[
            if (i > 0)
              Divider(
                height: 1,
                thickness: 1,
                indent: 42,
                color: dividerColor,
              ),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
              child: Row(
                children: [
                  _FssaiMark(isVeg: items[i].isVeg, isDark: isDark, size: 14),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Text(
                      items[i].name,
                      style: TextStyle(
                        fontSize: 15,
                        fontWeight: FontWeight.w500,
                        color: foreground,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ],
      ),
    );
  }
}

class _FssaiMark extends StatelessWidget {
  const _FssaiMark({
    required this.isVeg,
    required this.isDark,
    this.size = 14,
  });

  final bool isVeg;
  final bool isDark;
  final double size;

  @override
  Widget build(BuildContext context) {
    final color = isVeg
        ? (isDark ? const Color(0xFF30D158) : const Color(0xFF248A3D))
        : (isDark ? const Color(0xFFFF574D) : const Color(0xFFB9382C));

    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(3.5),
        border: Border.all(color: color, width: 1.4),
      ),
      alignment: Alignment.center,
      child: isVeg
          ? Container(
              width: size * 0.45,
              height: size * 0.45,
              decoration: BoxDecoration(
                color: color,
                shape: BoxShape.circle,
              ),
            )
          : CustomPaint(
              size: Size.square(size * 0.5),
              painter: _FssaiTrianglePainter(color),
            ),
    );
  }
}

class _FssaiTrianglePainter extends CustomPainter {
  const _FssaiTrianglePainter(this.color);

  final Color color;

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = color
      ..style = PaintingStyle.fill;
    final path = Path()
      ..moveTo(size.width / 2, 0)
      ..lineTo(size.width, size.height)
      ..lineTo(0, size.height)
      ..close();
    canvas.drawPath(path, paint);
  }

  @override
  bool shouldRepaint(covariant _FssaiTrianglePainter oldDelegate) =>
      oldDelegate.color != color;
}

class _DayPillSwitcher extends StatelessWidget {
  const _DayPillSwitcher({
    required this.dayName,
    required this.onPrev,
    required this.onNext,
  });

  final String dayName;
  final VoidCallback onPrev;
  final VoidCallback onNext;

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final trackBg =
        isDark ? const Color(0xFF141418) : const Color(0xFFF1F5F9);
    final pillBg = isDark ? const Color(0xFF27272A) : Colors.white;
    final borderColor =
        isDark ? const Color(0xFF27272A) : const Color(0xFFE2E8F0);
    final foreground =
        isDark ? const Color(0xFFFAFAFA) : const Color(0xFF09090B);

    return Container(
      height: 56,
      padding: const EdgeInsets.all(5),
      decoration: BoxDecoration(
        color: trackBg,
        borderRadius: BorderRadius.circular(999),
        border: Border.all(color: borderColor),
      ),
      child: Row(
        children: [
          IconButton(
            tooltip: 'Previous day',
            onPressed: onPrev,
            padding: EdgeInsets.zero,
            constraints: const BoxConstraints(minWidth: 44, minHeight: 44),
            icon: HairlineIcon(
              HairlineIcons.chevronLeft,
              size: 22,
              color: foreground,
            ),
          ),
          Expanded(
            child: Container(
              height: double.infinity,
              decoration: BoxDecoration(
                color: pillBg,
                borderRadius: BorderRadius.circular(999),
                border: Border.all(color: borderColor),
              ),
              child: Center(
                child: AnimatedSwitcher(
                  duration: const Duration(milliseconds: 220),
                  child: Row(
                    key: ValueKey(dayName),
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      HairlineIcon(
                        HairlineIcons.calendar,
                        size: 16,
                        color: foreground,
                      ),
                      const SizedBox(width: 8),
                      Text(
                        dayName,
                        style: TextStyle(
                          fontSize: 15,
                          fontWeight: FontWeight.w600,
                          color: foreground,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
          IconButton(
            tooltip: 'Next day',
            onPressed: onNext,
            padding: EdgeInsets.zero,
            constraints: const BoxConstraints(minWidth: 44, minHeight: 44),
            icon: HairlineIcon(
              HairlineIcons.chevronRight,
              size: 22,
              color: foreground,
            ),
          ),
        ],
      ),
    );
  }
}

class _MealTokenPage extends StatefulWidget {
  const _MealTokenPage({
    required this.netId,
    required this.dayName,
    required this.mealName,
    required this.mealTime,
    required this.isCounterActive,
    required this.tokenItems,
  });

  final String netId;
  final String dayName;
  final String mealName;
  final String mealTime;
  final bool isCounterActive;
  final List<TokenRequiredItem> tokenItems;

  @override
  State<_MealTokenPage> createState() => _MealTokenPageState();
}

class _MealTokenPageState extends State<_MealTokenPage> {
  bool _generated = false;
  bool _verified = false;
  late final HairlineLiveQrController _qrController;
  StreamSubscription<String>? _verifySub;
  StreamSubscription<void>? _resetSub;

  String get _tokenKey =>
      '${widget.netId}-${widget.dayName}-${widget.mealName}';

  @override
  void initState() {
    super.initState();
    ScreenSecurity.enable();
    ScreenSecurity.initListener();
    _verifySub = ScreenSecurity.onAdminVerified.listen((netId) {
      if (netId == widget.netId.toLowerCase()) {
        _onQrVerified();
      }
    });
    _resetSub = ScreenSecurity.onResetQrSession.listen((_) {
      if (mounted) {
        setState(() {
          _generated = false;
          _verified = false;
        });
      }
    });
    _qrController = HairlineLiveQrController();
    _loadCachedStatus();
  }

  @override
  void dispose() {
    _verifySub?.cancel();
    _resetSub?.cancel();
    ScreenSecurity.disable();
    _qrController.dispose();
    super.dispose();
  }

  Future<void> _loadCachedStatus() async {
    final cachedGen = await SessionService.isMessQrGenerated(_tokenKey);
    final cachedVer = await SessionService.isMessQrVerified(_tokenKey);
    if (mounted && (cachedGen || cachedVer)) {
      setState(() {
        _generated = cachedGen || cachedVer;
        _verified = cachedVer;
      });
    }
  }

  Future<void> _onQrGenerated() async {
    await AdService.showTokenRewardedAd(
      onEarned: () async {
        await SessionService.markMessQrGenerated(_tokenKey);
        if (mounted) {
          setState(() => _generated = true);
        }
      },
      onCancelled: () {
        if (mounted) {
          setState(() => _payResetKey++);
        }
      },
    );
  }

  int _payResetKey = 0;

  Future<void> _onQrVerified() async {
    await SessionService.markMessQrVerified(_tokenKey);
    if (mounted) {
      setState(() => _verified = true);
    }
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final bgColor =
        isDark ? const Color(0xFF09090B) : const Color(0xFFFAFAFA);
    final boxColor = isDark ? const Color(0xFF141414) : Colors.white;
    final borderColor =
        isDark ? const Color(0xFF27272A) : const Color(0xFFE4E4E7);
    final foreground =
        isDark ? const Color(0xFFFAFAFA) : const Color(0xFF09090B);
    final muted = isDark ? const Color(0xFFA1A1AA) : const Color(0xFF71717A);
    return ValueListenableBuilder<bool>(
      valueListenable: MessSchedule.counterActiveNotifier,
      builder: (context, _, _) {
        final isCounterActive = MessSchedule.isTokenCounterActive();
        final statusColor =
            isCounterActive ? const Color(0xFF16A34A) : const Color(0xFFDC2626);

        return Scaffold(
      backgroundColor: bgColor,
      bottomNavigationBar: AdService.adsEnabled
          ? const SafeArea(
              top: false,
              child: AdBannerWidget(slot: AdBannerSlot.messToken),
            )
          : null,
      appBar: AppBar(
        toolbarHeight: 64,
        backgroundColor: bgColor,
        elevation: 0,
        scrolledUnderElevation: 0,
        leading: IconButton(
          tooltip: 'Close token',
          onPressed: () => Navigator.of(context).pop(),
          icon: HairlineIcon(
            HairlineIcons.x,
            size: 22,
            color: foreground,
          ),
        ),
        actions: [
          Padding(
            padding: const EdgeInsets.only(right: 16),
            child: Center(
              child: Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 14,
                  vertical: 6,
                ),
                decoration: BoxDecoration(
                  color: statusColor,
                  borderRadius: BorderRadius.circular(999),
                ),
                child: Text(
                  isCounterActive ? 'Active' : 'Inactive',
                  style: const TextStyle(
                    fontSize: 12.5,
                    fontWeight: FontWeight.w600,
                    color: Colors.white,
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
      body: SafeArea(
        child: LayoutBuilder(
          builder: (context, constraints) {
            final boxSize =
                (constraints.maxWidth - 48).clamp(240.0, 312.0).toDouble();
            final qrSize = boxSize - 38;

            return SingleChildScrollView(
              padding: const EdgeInsets.fromLTRB(24, 16, 24, 24),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                    Container(
                      width: boxSize,
                      height: boxSize,
                      decoration: BoxDecoration(
                        color: boxColor,
                        borderRadius: BorderRadius.circular(24),
                        border: Border.all(color: borderColor),
                      ),
                      alignment: Alignment.center,
                      child: !isCounterActive
                          ? HairlineIcon(
                              HairlineIcons.qrCode,
                              size: 56,
                              color: muted.withValues(alpha: 0.45),
                              active: false,
                            )
                          : _verified
                              ? Stack(
                                  alignment: Alignment.center,
                                  children: [
                                    IgnorePointer(
                                      child: ImageFiltered(
                                        imageFilter: ImageFilter.blur(
                                          sigmaX: 10,
                                          sigmaY: 10,
                                        ),
                                        child: HairlineLiveQr(
                                          seed: _tokenKey,
                                          size: qrSize,
                                          disabled: true,
                                          payloadBuilder: (epoch) =>
                                              MessTokenVerifier
                                                  .buildSignedPayload(
                                            netId: widget.netId,
                                            name: 'Harshith Kumar',
                                            regNo: 'RA2211003010304',
                                            hostel: 'Paari Block',
                                            room: '304',
                                            mess: 'Veg / Non-Veg',
                                            day: widget.dayName,
                                            meal: widget.mealName,
                                            time: widget.mealTime,
                                            epoch: epoch,
                                          ),
                                        ),
                                      ),
                                    ),
                                    const VerifiedQrOverlay(),
                                  ],
                                )
                              : _generated
                                  ? HairlineLiveQr(
                                      seed: _tokenKey,
                                      size: qrSize,
                                      controller: _qrController,
                                      payloadBuilder: (epoch) =>
                                          MessTokenVerifier.buildSignedPayload(
                                        netId: widget.netId,
                                        name: 'Harshith Kumar',
                                        regNo: 'RA2211003010304',
                                        hostel: 'Paari Block',
                                        room: '304',
                                        mess: 'Veg / Non-Veg',
                                        day: widget.dayName,
                                        meal: widget.mealName,
                                        time: widget.mealTime,
                                        epoch: epoch,
                                      ),
                                    )
                                  : HairlineIcon(
                                      HairlineIcons.qrCode,
                                      size: 56,
                                      color: muted.withValues(alpha: 0.45),
                                      active: false,
                                    ),
                    ),
                    if (_generated && !_verified && isCounterActive) ...[
                      const SizedBox(height: 18),
                      AnimatedBuilder(
                        animation: _qrController,
                        builder: (context, _) {
                          final progress = _qrController.progress;
                          final secondsLeft = _qrController.secondsLeft;
                          final trackColor = isDark
                              ? const Color(0xFF27272A)
                              : const Color(0xFFE4E4E7);

                          return Column(
                            children: [
                              ClipRRect(
                                borderRadius: BorderRadius.circular(999),
                                child: SizedBox(
                                  height: 6,
                                  width: double.infinity,
                                  child: Stack(
                                    children: [
                                      Container(color: trackColor),
                                      FractionallySizedBox(
                                        widthFactor: progress.clamp(0.0, 1.0),
                                        child: AnimatedContainer(
                                          duration: const Duration(
                                            milliseconds: 300,
                                          ),
                                          decoration: BoxDecoration(
                                            color: const Color(0xFF16A34A),
                                            borderRadius: BorderRadius.circular(
                                              999,
                                            ),
                                          ),
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                              ),
                              const SizedBox(height: 10),
                              Row(
                                mainAxisAlignment:
                                    MainAxisAlignment.spaceBetween,
                                children: [
                                  Text(
                                    'Auto-reload in ${secondsLeft}s',
                                    style: TextStyle(
                                      fontSize: 12.5,
                                      fontWeight: FontWeight.w500,
                                      color: muted,
                                    ),
                                  ),
                                  OutlinedButton.icon(
                                    onPressed: _qrController.reload,
                                    icon: Icon(
                                      Icons.refresh_rounded,
                                      size: 16,
                                      color: foreground,
                                    ),
                                    label: Text(
                                      'Reload',
                                      style: TextStyle(
                                        fontSize: 12.5,
                                        fontWeight: FontWeight.w600,
                                        color: foreground,
                                      ),
                                    ),
                                    style: OutlinedButton.styleFrom(
                                      padding: const EdgeInsets.symmetric(
                                        horizontal: 12,
                                        vertical: 6,
                                      ),
                                      minimumSize: Size.zero,
                                      tapTargetSize:
                                          MaterialTapTargetSize.shrinkWrap,
                                      side: BorderSide(color: borderColor),
                                      shape: const StadiumBorder(),
                                    ),
                                  ),
                                ],
                              ),
                            ],
                          );
                        },
                      ),
                    ],
                    const SizedBox(height: 24),
                    if (!isCounterActive)
                      const HairlinePayButton(
                        width: double.infinity,
                        height: 52,
                        borderRadius: 999,
                        disabled: true,
                        initialDone: false,
                        idleLabel: 'Generate QR Code',
                      )
                    else if (_verified)
                      const HairlinePasskeyButton(
                        width: double.infinity,
                        height: 52,
                        initialVerified: true,
                        disabled: true,
                        verifiedLabel: 'Verified',
                      )
                    else
                      HairlinePayButton(
                        key: ValueKey('pay_$_payResetKey'),
                        width: double.infinity,
                        height: 52,
                        borderRadius: 999,
                        disabled: false,
                        initialDone: _generated,
                        idleLabel: 'Generate QR Code',
                        pendingLabel: 'Generating QR…',
                        doneLabel: 'QR Code Generated',
                        onCompleted: _onQrGenerated,
                      ),
                    if (isCounterActive) ...[
                      const SizedBox(height: 26),
                      ValueListenableBuilder<String?>(
                        valueListenable: MessSchedule.activeTokenItemNotifier,
                        builder: (context, activeItem, _) {
                          if (activeItem == null || activeItem.trim().isEmpty) {
                            return const SizedBox.shrink();
                          }
                          return HairlineTokenMarqueeList(
                            items: widget.tokenItems,
                            activeItem: activeItem,
                          );
                        },
                      ),
                    ],
                  ],
                ),
            );
          },
        ),
      ),
        );
      },
    );
  }
}
