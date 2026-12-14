import 'package:hostel_360/services/ad_service.dart';
import 'package:hostel_360/widgets/ad_banner_widget.dart';
import 'package:hostel_360/widgets/liquid_tabs.dart';
import 'package:material_ui/material_ui.dart';

/// Definition for a single tab inside [ServiceScaffold].
class ServiceTabItem {
  const ServiceTabItem({
    required this.label,
    required this.body,
    this.icon,
    this.color,
  });

  final String label;
  final Widget body;
  final IconData? icon;
  final Color? color;
}

/// Reusable Google Material 3 service shell with a hairline-bordered header,
/// top-right profile avatar, [LiquidTabs] sub-navigation, and swipeable [TabBarView].
class ServiceScaffold extends StatefulWidget {
  const ServiceScaffold({
    super.key,
    required this.title,
    required this.tabs,
    this.netId,
    this.onOpenProfile,
    this.tabIndexListenable,
    this.bannerSlot,
  });

  final String title;
  final List<ServiceTabItem> tabs;
  final String? netId;
  final VoidCallback? onOpenProfile;
  final ValueNotifier<int>? tabIndexListenable;
  final AdBannerSlot? bannerSlot;

  @override
  State<ServiceScaffold> createState() => _ServiceScaffoldState();
}

class _ServiceScaffoldState extends State<ServiceScaffold>
    with SingleTickerProviderStateMixin {
  late final TabController _tabController;
  late int _selectedIndex;

  @override
  void initState() {
    super.initState();
    _selectedIndex = (widget.tabIndexListenable?.value ?? 0)
        .clamp(0, widget.tabs.length - 1);
    _tabController = TabController(
      length: widget.tabs.length,
      vsync: this,
      initialIndex: _selectedIndex,
    )..addListener(_onTabChanged);
    widget.tabIndexListenable?.addListener(_syncFromNotifier);
  }

  void _onTabChanged() {
    if (_tabController.index != _selectedIndex) {
      setState(() => _selectedIndex = _tabController.index);
    }
  }

  void _syncFromNotifier() {
    final target = (widget.tabIndexListenable?.value ?? 0)
        .clamp(0, widget.tabs.length - 1);
    if (_tabController.index != target) {
      _tabController.animateTo(target);
    }
  }

  @override
  void dispose() {
    widget.tabIndexListenable?.removeListener(_syncFromNotifier);
    _tabController.removeListener(_onTabChanged);
    _tabController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final bgColor = Theme.of(context).scaffoldBackgroundColor;
    final borderColor =
        isDark ? const Color(0xFF27272A) : const Color(0xFFE4E4E7);

    return Scaffold(
      backgroundColor: bgColor,
      body: SafeArea(
        bottom: false,
        child: Column(
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 12, 16, 12),
              child: LiquidTabs(
                height: 48,
                tabs: [
                  for (final tab in widget.tabs)
                    LiquidTabOption(
                      label: tab.label,
                      icon: tab.icon,
                      color: tab.color,
                    ),
                ],
                selectedIndex: _selectedIndex,
                onChanged: (i) {
                  setState(() => _selectedIndex = i);
                  _tabController.animateTo(
                    i,
                    duration: const Duration(milliseconds: 360),
                    curve: Curves.easeOutCubic,
                  );
                },
              ),
            ),
            Container(height: 1, color: borderColor),
            Expanded(
              child: TabBarView(
                controller: _tabController,
                physics: const NeverScrollableScrollPhysics(),
                children: [
                  for (final tab in widget.tabs) tab.body,
                ],
              ),
            ),
            if (AdService.adsEnabled && widget.bannerSlot != null)
              AdBannerWidget(slot: widget.bannerSlot!),
          ],
        ),
      ),
    );
  }
}
