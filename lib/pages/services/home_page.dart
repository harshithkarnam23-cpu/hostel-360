import 'dart:ui';

import 'package:flutter/services.dart';
import 'package:hostel_360/services/ad_service.dart';
import 'package:hostel_360/services/attendance_service.dart';
import 'package:hostel_360/services/laundry_service.dart';
import 'package:hostel_360/services/mess_schedule.dart';
import 'package:hostel_360/services/screen_security.dart';
import 'package:hostel_360/widgets/ad_banner_widget.dart';
import 'package:hostel_360/widgets/hairline_icons.dart';
import 'package:hostel_360/widgets/service_artwork_icons.dart';
import 'package:material_ui/material_ui.dart';

class _NoticeItem {
  _NoticeItem({
    required this.title,
    required this.time,
    this.unread = true,
  });

  final String title;
  final String time;
  bool unread;
}

/// Professional college campus Home dashboard for Hostel 360 (SRM Hostels).
class HomePage extends StatefulWidget {
  const HomePage({
    super.key,
    required this.netId,
    required this.onNavigate,
    required this.onOpenProfile,
  });

  final String netId;
  final void Function(int serviceIndex, {int subTab}) onNavigate;
  final VoidCallback onOpenProfile;

  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> {
  // Institutional SRM accent colors
  static const Color _srmNavy = Color(0xFF282570);
  static const Color _srmRed = Color(0xFFDC2626);

  final List<_NoticeItem> _notices = [
    _NoticeItem(
      title: 'Biometric roll call closes at 9:30 PM',
      time: 'Warden Office • Today',
      unread: true,
    ),
    _NoticeItem(
      title: 'Sunday special lunch menu published',
      time: 'Mess Committee • Yesterday',
      unread: true,
    ),
  ];

  int get _unreadCount => _notices.where((n) => n.unread).length;

  @override
  void initState() {
    super.initState();
    ScreenSecurity.initListener();
  }

  bool get _isTokenCounterActive => MessSchedule.isTokenCounterActive();

  Future<void> _openNotificationsPage() async {
    await Navigator.of(context).push<void>(
      MaterialPageRoute<void>(
        builder: (_) => _NotificationsPage(
          notices: _notices,
          onChanged: () {
            if (mounted) setState(() {});
          },
        ),
      ),
    );
    if (mounted) setState(() {});
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final bgColor = isDark ? const Color(0xFF0C0B0A) : const Color(0xFFE7E1D6);
    final cardColor =
        isDark ? const Color(0xFF1B1917) : const Color(0xFFFFFDF8);
    final foreground =
        isDark ? const Color(0xFFF5F2EB) : const Color(0xFF1C1917);
    final muted = isDark ? const Color(0xFFA8A29E) : const Color(0xFF6B645C);

    final allServices = [
      (
        art: ServiceArtKind.messMenu,
        title: 'Mess Menu',
        subtitle: 'Today’s meals',
        service: 1,
        subTab: 0,
      ),
      (
        art: ServiceArtKind.mealToken,
        title: 'Meal Token',
        subtitle: 'QR pass',
        service: 1,
        subTab: 1,
      ),
      (
        art: ServiceArtKind.laundry,
        title: 'Laundry',
        subtitle: 'Slots & status',
        service: 2,
        subTab: 0,
      ),
      (
        art: ServiceArtKind.applyLeave,
        title: 'Apply Leave',
        subtitle: 'Outing / home',
        service: 3,
        subTab: 1,
      ),
      (
        art: ServiceArtKind.gatePass,
        title: 'Gate Pass',
        subtitle: 'Active pass',
        service: 3,
        subTab: 0,
      ),
      (
        art: ServiceArtKind.attendance,
        title: 'Attendance',
        subtitle: 'Check-in log',
        service: 4,
        subTab: 0,
      ),
    ];

    final appBarBg =
        isDark ? const Color(0xFF1A1816) : const Color(0xFFFFFDF8);
    final appBarBorder =
        isDark ? const Color(0xFF2E2A26) : const Color(0xFFDAD2C4);

    return Scaffold(
      backgroundColor: bgColor,
      bottomNavigationBar: AdService.adsEnabled
          ? const AdBannerWidget(slot: AdBannerSlot.home)
          : null,
      appBar: AppBar(
        toolbarHeight: 72,
        backgroundColor: appBarBg,
        elevation: 2,
        shadowColor: Colors.black.withValues(alpha: 0.16),
        scrolledUnderElevation: 2,
        title: Row(
          children: [
            Image.asset(
              isDark
                  ? 'assets/branding/srm_icon_dark_outlined.png'
                  : 'assets/branding/srm_icon.png',
              height: 34,
              filterQuality: FilterQuality.medium,
            ),
            const SizedBox(width: 10),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'SRM Hostels',
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(
                      fontSize: 17,
                      fontWeight: FontWeight.w700,
                      letterSpacing: -0.2,
                      color: foreground,
                    ),
                  ),
                  Text(
                    'Hostel 360 • Student Portal',
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(fontSize: 11.5, color: muted),
                  ),
                ],
              ),
            ),
          ],
        ),
        actions: [
          Padding(
            padding: const EdgeInsets.only(right: 6),
            child: IconButton(
              tooltip: 'Notifications',
              onPressed: _openNotificationsPage,
              icon: Stack(
                clipBehavior: Clip.none,
                children: [
                  HairlineIcon(
                    HairlineIcons.bell,
                    size: 24,
                    color: foreground,
                    active: true,
                  ),
                  if (_unreadCount > 0)
                    Positioned(
                      right: -6,
                      top: -5,
                      child: Container(
                        constraints: const BoxConstraints(
                          minWidth: 18,
                          minHeight: 18,
                        ),
                        padding: const EdgeInsets.symmetric(horizontal: 4),
                        decoration: BoxDecoration(
                          color: _srmRed,
                          borderRadius: BorderRadius.circular(999),
                          border: Border.all(color: cardColor, width: 1.5),
                        ),
                        child: Center(
                          child: Text(
                            '$_unreadCount',
                            style: const TextStyle(
                              fontSize: 10,
                              fontWeight: FontWeight.w700,
                              color: Colors.white,
                              height: 1,
                            ),
                          ),
                        ),
                      ),
                    ),
                ],
              ),
            ),
          ),
          Padding(
            padding: const EdgeInsets.only(right: 12),
            child: InkWell(
              onTap: widget.onOpenProfile,
              borderRadius: BorderRadius.circular(999),
              child: Tooltip(
                message: 'Profile & Settings',
                child: CircleAvatar(
                  radius: 17,
                  backgroundColor: isDark ? foreground : _srmNavy,
                  foregroundColor:
                      isDark ? const Color(0xFF09090B) : Colors.white,
                  child: Text(
                    widget.netId.substring(0, 2).toLowerCase(),
                    style: const TextStyle(
                      fontSize: 12,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
              ),
            ),
          ),
        ],
        bottom: PreferredSize(
          preferredSize: const Size.fromHeight(1),
          child: Container(height: 1, color: appBarBorder),
        ),
      ),
      body: ListView(
        padding: EdgeInsets.zero,
        children: [
          // Top Layer: Black header sheet floating above the recessed Services area
          Container(
            padding: const EdgeInsets.fromLTRB(16, 16, 16, 20),
            decoration: BoxDecoration(
              color: const Color(0xFF141210),
              border: const Border(
                bottom: BorderSide(color: Color(0xFF2E2A26)),
              ),
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withValues(alpha: 0.32),
                  blurRadius: 18,
                  offset: const Offset(0, 8),
                ),
              ],
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Today at a glance',
                  style: TextStyle(
                    fontSize: 13.5,
                    fontWeight: FontWeight.w600,
                    letterSpacing: -0.1,
                    color: Colors.white.withValues(alpha: 0.72),
                  ),
                ),
                const SizedBox(height: 10),
                ValueListenableBuilder<bool>(
                  valueListenable: MessSchedule.counterActiveNotifier,
                  builder: (context, _, _) {
                    return ValueListenableBuilder<AttendanceState>(
                      valueListenable: AttendanceService.stateNotifier,
                      builder: (context, att, _) {
                        return ValueListenableBuilder<LaundryRequestState>(
                          valueListenable: LaundryService.requestNotifier,
                          builder: (context, laundryReq, _) {
                            return ValueListenableBuilder<LaundryScheduleState>(
                              valueListenable: LaundryService.scheduleNotifier,
                              builder: (context, laundrySchedule, _) {
                                final tokenActive = _isTokenCounterActive;
                                final tokenBg = tokenActive
                                    ? const Color(0xFF16A34A)
                                    : const Color(0xFFDC2626);

                                final Color attBg;
                                final Color? attBorder;
                                final Color attFg;
                                final Color attSub;
                                final String attSubtitle;
                                switch (att.stage) {
                                  case AttendanceStage.notStarted:
                                    attBg = const Color(0xFF18181B);
                                    attBorder = const Color(0xFF27272A);
                                    attFg = Colors.white;
                                    attSub = const Color(0xFFA1A1AA);
                                    attSubtitle = 'Not Started';
                                  case AttendanceStage.openPending:
                                    attBg = const Color(0xFF18181B);
                                    attBorder = const Color(0xFF3F3F46);
                                    attFg = Colors.white;
                                    attSub = const Color(0xFFA1A1AA);
                                    attSubtitle = 'Open';
                                  case AttendanceStage.present:
                                    attBg = const Color(0xFF16A34A);
                                    attBorder = null;
                                    attFg = Colors.white;
                                    attSub = Colors.white;
                                    attSubtitle = 'Present';
                                  case AttendanceStage.absent:
                                    attBg = const Color(0xFFDC2626);
                                    attBorder = null;
                                    attFg = Colors.white;
                                    attSub = Colors.white;
                                    attSubtitle = 'Absent';
                                }

                                final laundrySubmitted =
                                    laundryReq.submitted && !laundryReq.ignored;
                                final laundryApproved =
                                    laundrySubmitted && laundryReq.accepted;
                                final laundryWaiting =
                                    laundrySubmitted && !laundryReq.accepted;

                                final Color laundryBg;
                                final Color? laundryBorder;
                                final Color laundrySubColor;
                                final String laundrySub;

                                if (laundryApproved) {
                                  laundryBg = const Color(0xFF16A34A);
                                  laundryBorder = null;
                                  laundrySubColor =
                                      Colors.white.withValues(alpha: 0.92);
                                  laundrySub = laundrySchedule.washStatus;
                                } else if (laundryWaiting) {
                                  laundryBg = const Color(0xFFD97706);
                                  laundryBorder = null;
                                  laundrySubColor =
                                      Colors.white.withValues(alpha: 0.92);
                                  laundrySub = 'In Review';
                                } else {
                                  laundryBg = const Color(0xFF18181B);
                                  laundryBorder = const Color(0xFF27272A);
                                  laundrySubColor = const Color(0xFFA1A1AA);
                                  laundrySub = laundryReq.ignored
                                      ? 'Ignored'
                                      : 'Slots & status';
                                }

                                return Row(
                                  children: [
                                    Expanded(
                                      child: _GlanceSquareCard(
                                        backgroundColor: tokenBg,
                                        foregroundColor: Colors.white,
                                        subtitleColor:
                                            Colors.white.withValues(alpha: 0.9),
                                        icon: HairlineIcons.qrCode,
                                        iconActive: false,
                                        title: 'Lunch Token',
                                        subtitle:
                                            tokenActive ? 'Active' : 'Closed',
                                        onTap: () {
                                          HapticFeedback.lightImpact();
                                          widget.onNavigate(1, subTab: 1);
                                        },
                                      ),
                                    ),
                                    const SizedBox(width: 10),
                                    Expanded(
                                      child: _GlanceSquareCard(
                                        backgroundColor: attBg,
                                        frosted: false,
                                        borderColor: attBorder,
                                        foregroundColor: attFg,
                                        subtitleColor: attSub,
                                        icon: HairlineIcons.shieldCheck,
                                        iconActive: att.stage ==
                                            AttendanceStage.present,
                                        title: 'Attendance',
                                        subtitle: attSubtitle,
                                        onTap: () {
                                          HapticFeedback.lightImpact();
                                          widget.onNavigate(4, subTab: 0);
                                        },
                                      ),
                                    ),
                                    const SizedBox(width: 10),
                                    Expanded(
                                      child: _GlanceSquareCard(
                                        backgroundColor: laundryBg,
                                        frosted: false,
                                        borderColor: laundryBorder,
                                        foregroundColor: Colors.white,
                                        subtitleColor: laundrySubColor,
                                        icon: HairlineIcons.washingMachine,
                                        iconActive: laundryApproved,
                                        title: 'Laundry',
                                        subtitle: laundrySub,
                                        onTap: () {
                                          HapticFeedback.lightImpact();
                                          widget.onNavigate(2, subTab: 0);
                                        },
                                      ),
                                    ),
                                  ],
                                );
                              },
                            );
                          },
                        );
                      },
                    );
                  },
                ),
              ],
            ),
          ),

          // Recessed / carved-in lower layer ("dug in" clay tray below the black top sheet)
          Container(
            decoration: BoxDecoration(
              color: isDark
                  ? const Color(0xFF0C0B0A)
                  : const Color(0xFFE7E1D6),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Container(
                  height: 12,
                  decoration: BoxDecoration(
                    gradient: LinearGradient(
                      begin: Alignment.topCenter,
                      end: Alignment.bottomCenter,
                      colors: [
                        Colors.black.withValues(alpha: isDark ? 0.55 : 0.14),
                        Colors.transparent,
                      ],
                    ),
                  ),
                ),
                Padding(
                  padding: const EdgeInsets.fromLTRB(16, 10, 16, 100),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Services',
                        style: TextStyle(
                          fontSize: 13.5,
                          fontWeight: FontWeight.w600,
                          letterSpacing: -0.1,
                          color: muted,
                        ),
                      ),
                      const SizedBox(height: 10),
                      Row(
                        children: [
                          for (int i = 0; i < 2; i++) ...[
                            if (i > 0) const SizedBox(width: 10),
                            Expanded(
                              child: _FrostedSquircle(
                                radius: 36,
                                isDark: isDark,
                                onTap: () {
                                  HapticFeedback.lightImpact();
                                  widget.onNavigate(
                                    allServices[i].service,
                                    subTab: allServices[i].subTab,
                                  );
                                },
                                child: Padding(
                                  padding: const EdgeInsets.symmetric(
                                    horizontal: 14,
                                    vertical: 14,
                                  ),
                                  child: Row(
                                    children: [
                                      ServiceArtIcon(
                                        allServices[i].art,
                                        size: 36,
                                      ),
                                      const SizedBox(width: 10),
                                      Expanded(
                                        child: Column(
                                          crossAxisAlignment:
                                              CrossAxisAlignment.start,
                                          children: [
                                            Text(
                                              allServices[i].title,
                                              maxLines: 1,
                                              overflow: TextOverflow.ellipsis,
                                              style: TextStyle(
                                                fontSize: 13.5,
                                                fontWeight: FontWeight.w700,
                                                letterSpacing: -0.1,
                                                color: foreground,
                                              ),
                                            ),
                                            const SizedBox(height: 2),
                                            Text(
                                              allServices[i].subtitle,
                                              maxLines: 1,
                                              overflow: TextOverflow.ellipsis,
                                              style: TextStyle(
                                                fontSize: 11,
                                                color: muted,
                                              ),
                                            ),
                                          ],
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                              ),
                            ),
                          ],
                        ],
                      ),
                      const SizedBox(height: 12),
                      _FrostedSquircle(
                        radius: 40,
                        isDark: isDark,
                        child: Padding(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 10,
                            vertical: 14,
                          ),
                          child: Row(
                            children: [
                              for (int i = 2; i < allServices.length; i++)
                                Expanded(
                                  child: InkWell(
                                    onTap: () {
                                      HapticFeedback.lightImpact();
                                      widget.onNavigate(
                                        allServices[i].service,
                                        subTab: allServices[i].subTab,
                                      );
                                    },
                                    borderRadius: BorderRadius.circular(16),
                                    child: Padding(
                                      padding: const EdgeInsets.symmetric(
                                        vertical: 4,
                                      ),
                                      child: Column(
                                        mainAxisSize: MainAxisSize.min,
                                        children: [
                                          ServiceArtIcon(
                                            allServices[i].art,
                                            size: 38,
                                          ),
                                          const SizedBox(height: 6),
                                          Text(
                                            allServices[i].title,
                                            maxLines: 1,
                                            overflow: TextOverflow.ellipsis,
                                            textAlign: TextAlign.center,
                                            style: TextStyle(
                                              fontSize: 11,
                                              fontWeight: FontWeight.w600,
                                              letterSpacing: -0.1,
                                              color: foreground,
                                            ),
                                          ),
                                        ],
                                      ),
                                    ),
                                  ),
                                ),
                            ],
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _NotificationsPage extends StatefulWidget {
  const _NotificationsPage({
    required this.notices,
    required this.onChanged,
  });

  final List<_NoticeItem> notices;
  final VoidCallback onChanged;

  @override
  State<_NotificationsPage> createState() => _NotificationsPageState();
}

class _NotificationsPageState extends State<_NotificationsPage> {
  void _markAllRead() {
    setState(() {
      for (final n in widget.notices) {
        n.unread = false;
      }
    });
    widget.onChanged();
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final bgColor =
        isDark ? const Color(0xFF0B0D10) : const Color(0xFFF8F9FA);
    final borderColor =
        isDark ? const Color(0xFF252A33) : const Color(0xFFE8EAED);
    final foreground =
        isDark ? const Color(0xFFE8EAED) : const Color(0xFF202124);
    final muted = isDark ? const Color(0xFF9AA0A6) : const Color(0xFF5F6368);
    final unreadCount = widget.notices.where((n) => n.unread).length;

    final appBarBg =
        isDark ? const Color(0xFF1A1816) : const Color(0xFFFFFDF8);
    final appBarBorder =
        isDark ? const Color(0xFF2E2A26) : const Color(0xFFDAD2C4);

    return Scaffold(
      backgroundColor: bgColor,
      appBar: AppBar(
        toolbarHeight: 72,
        backgroundColor: appBarBg,
        elevation: 2,
        shadowColor: Colors.black.withValues(alpha: 0.16),
        scrolledUnderElevation: 2,
        leading: IconButton(
          tooltip: 'Close notifications',
          onPressed: () => Navigator.of(context).pop(),
          icon: HairlineIcon(
            HairlineIcons.x,
            size: 22,
            color: foreground,
          ),
        ),
        title: Text(
          'Notifications',
          style: TextStyle(
            fontSize: 18,
            fontWeight: FontWeight.w700,
            color: foreground,
          ),
        ),
        actions: [
          if (unreadCount > 0)
            TextButton(
              onPressed: _markAllRead,
              child: const Text('Mark all read'),
            ),
        ],
        bottom: PreferredSize(
          preferredSize: const Size.fromHeight(1),
          child: Container(height: 1, color: appBarBorder),
        ),
      ),
      body: ListView.separated(
        padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
        itemCount: widget.notices.length,
        separatorBuilder: (_, _) => Divider(height: 24, color: borderColor),
        itemBuilder: (context, index) {
          final item = widget.notices[index];
          return InkWell(
            onTap: () {
              if (!item.unread) return;
              setState(() => item.unread = false);
              widget.onChanged();
            },
            child: _NoticeRow(
              foreground: foreground,
              muted: muted,
              title: item.title,
              time: item.time,
              unread: item.unread,
            ),
          );
        },
      ),
      bottomNavigationBar: AdService.adsEnabled
          ? const SafeArea(
              top: false,
              child: AdBannerWidget(slot: AdBannerSlot.notifications),
            )
          : null,
    );
  }
}

class _FrostedSquircle extends StatelessWidget {
  const _FrostedSquircle({
    required this.radius,
    required this.isDark,
    required this.child,
    this.onTap,
  });

  final double radius;
  final bool isDark;
  final Widget child;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final shape = ContinuousRectangleBorder(
      borderRadius: BorderRadius.circular(radius),
    );
    final fill = isDark
        ? Colors.white.withValues(alpha: 0.08)
        : Colors.white.withValues(alpha: 0.78);

    return DecoratedBox(
      decoration: ShapeDecoration(
        shape: shape,
        shadows: [
          BoxShadow(
            color: Colors.black.withValues(alpha: isDark ? 0.28 : 0.05),
            blurRadius: 16,
            offset: const Offset(0, 6),
          ),
        ],
      ),
      child: ClipPath(
        clipper: ShapeBorderClipper(shape: shape),
        child: BackdropFilter(
          filter: ImageFilter.blur(sigmaX: 18, sigmaY: 18),
          child: Material(
            color: fill,
            child: onTap != null
                ? InkWell(onTap: onTap, child: child)
                : child,
          ),
        ),
      ),
    );
  }
}

class _GlanceSquareCard extends StatelessWidget {
  const _GlanceSquareCard({
    required this.backgroundColor,
    required this.foregroundColor,
    required this.subtitleColor,
    required this.icon,
    required this.iconActive,
    required this.title,
    required this.subtitle,
    required this.onTap,
    this.borderColor,
    this.frosted = false,
  });

  final Color backgroundColor;
  final Color? borderColor;
  final bool frosted;
  final Color foregroundColor;
  final Color subtitleColor;
  final HairlineIconData icon;
  final bool iconActive;
  final String title;
  final String subtitle;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final content = Padding(
      padding: const EdgeInsets.all(12),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              HairlineIcon(
                icon,
                size: 26,
                color: foregroundColor,
                active: iconActive,
              ),
              HairlineIcon(
                HairlineIcons.chevronRight,
                size: 15,
                color: subtitleColor,
              ),
            ],
          ),
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                title,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: TextStyle(
                  fontSize: 13,
                  fontWeight: FontWeight.w700,
                  letterSpacing: -0.1,
                  color: foregroundColor,
                ),
              ),
              const SizedBox(height: 2),
              Text(
                subtitle,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: TextStyle(
                  fontSize: 11,
                  fontWeight: FontWeight.w500,
                  color: subtitleColor,
                ),
              ),
            ],
          ),
        ],
      ),
    );

    return SizedBox(
      height: 112,
      child: frosted
          ? _FrostedSquircle(
              radius: 36,
              isDark: isDark,
              onTap: onTap,
              child: content,
            )
          : Material(
              color: backgroundColor,
              shape: ContinuousRectangleBorder(
                borderRadius: BorderRadius.circular(36),
                side: borderColor != null
                    ? BorderSide(color: borderColor!)
                    : BorderSide.none,
              ),
              clipBehavior: Clip.antiAlias,
              child: InkWell(onTap: onTap, child: content),
            ),
    );
  }
}

class _NoticeRow extends StatelessWidget {
  const _NoticeRow({
    required this.foreground,
    required this.muted,
    required this.title,
    required this.time,
    this.unread = true,
  });

  final Color foreground;
  final Color muted;
  final String title;
  final String time;
  final bool unread;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          title,
          style: TextStyle(
            fontSize: 14.5,
            fontWeight: unread ? FontWeight.w600 : FontWeight.w400,
            color: foreground,
          ),
        ),
        const SizedBox(height: 4),
        Text(
          time,
          style: TextStyle(fontSize: 12.5, color: muted),
        ),
      ],
    );
  }
}
