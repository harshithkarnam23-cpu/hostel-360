import 'package:hostel_360/services/ad_service.dart';
import 'package:hostel_360/services/attendance_service.dart';
import 'package:hostel_360/widgets/empty_state.dart';
import 'package:hostel_360/widgets/history_filter_bar.dart';
import 'package:hostel_360/widgets/service_scaffold.dart';
import 'package:hostel_360/widgets/streak_chain.dart';
import 'package:material_ui/material_ui.dart';

/// Attendance service with `Today` (4-stage status + today's IN/OUT log) and `Log` tabs.
class AttendancePage extends StatelessWidget {
  const AttendancePage({
    super.key,
    required this.netId,
    this.onOpenProfile,
    this.tabIndexListenable,
  });

  final String netId;
  final VoidCallback? onOpenProfile;
  final ValueNotifier<int>? tabIndexListenable;

  @override
  Widget build(BuildContext context) {
    return ServiceScaffold(
      title: 'Attendance',
      netId: netId,
      onOpenProfile: onOpenProfile,
      tabIndexListenable: tabIndexListenable,
      bannerSlot: AdBannerSlot.attendance,
      tabs: const [
        ServiceTabItem(
          label: 'Today',
          icon: Icons.fact_check_outlined,
          color: Color(0xFF059669),
          body: _TodayAttendanceTab(),
        ),
        ServiceTabItem(
          label: 'Log',
          icon: Icons.calendar_month_outlined,
          color: Color(0xFF7C3AED),
          body: _AttendanceLogTab(),
        ),
      ],
    );
  }
}

class _TodayAttendanceTab extends StatelessWidget {
  const _TodayAttendanceTab();

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final cardColor = isDark ? const Color(0xFF141414) : Colors.white;
    final borderColor =
        isDark ? const Color(0xFF27272A) : const Color(0xFFE4E4E7);
    final foreground =
        isDark ? const Color(0xFFFAFAFA) : const Color(0xFF09090B);
    final muted = isDark ? const Color(0xFFA1A1AA) : const Color(0xFF71717A);

    return ValueListenableBuilder<AttendanceState>(
      valueListenable: AttendanceService.stateNotifier,
      builder: (context, att, _) {
        final Color boxBg;
        final Color titleColor;
        final Color subColor;
        final IconData icon;
        final String title;
        final BoxBorder? boxBorder;

        switch (att.stage) {
          case AttendanceStage.notStarted:
            boxBg =
                isDark ? const Color(0xFF27272A) : const Color(0xFFE4E4E7);
            titleColor = foreground;
            subColor = muted;
            icon = Icons.lock_outline_rounded;
            title = 'Not Started';
            boxBorder = Border.all(color: borderColor);
          case AttendanceStage.openPending:
            boxBg = cardColor;
            titleColor = foreground;
            subColor = muted;
            icon = Icons.schedule_rounded;
            title = 'Open • No Response';
            boxBorder = Border.all(color: borderColor);
          case AttendanceStage.present:
            boxBg = const Color(0xFF16A34A);
            titleColor = Colors.white;
            subColor = Colors.white;
            icon = Icons.check_rounded;
            title = 'Present in Hostel';
            boxBorder = null;
          case AttendanceStage.absent:
            boxBg = const Color(0xFFDC2626);
            titleColor = Colors.white;
            subColor = Colors.white;
            icon = Icons.close_rounded;
            title = 'Absent';
            boxBorder = null;
        }

        return ValueListenableBuilder<List<InOutLogEntry>>(
          valueListenable: AttendanceService.todayInOutNotifier,
          builder: (context, inOutLogs, _) {
            return ListView(
              padding: const EdgeInsets.fromLTRB(16, 16, 16, 100),
              children: [
                // Today's Status Box (sharp edges, full solid color)
                Container(
                  padding: const EdgeInsets.all(20),
                  decoration: BoxDecoration(
                    color: boxBg,
                    border: boxBorder,
                  ),
                  child: Row(
                    children: [
                      Icon(icon, size: 28, color: titleColor),
                      const SizedBox(width: 14),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              title,
                              style: TextStyle(
                                fontSize: 16.5,
                                fontWeight: FontWeight.w700,
                                color: titleColor,
                              ),
                            ),
                            const SizedBox(height: 2),
                            Text(
                              att.subtitle,
                              style: TextStyle(
                                fontSize: 12.5,
                                color: subColor,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),

                const SizedBox(height: 22),

                // Today's Hostel IN / OUT Log (no box, no curved edges)
                Text(
                  'TODAY’S HOSTEL IN / OUT',
                  style: TextStyle(
                    fontSize: 11.5,
                    fontWeight: FontWeight.w600,
                    letterSpacing: 0.7,
                    color: muted,
                  ),
                ),
                const SizedBox(height: 10),
                Divider(height: 1, color: borderColor),
                for (final entry in inOutLogs) ...[
                  Padding(
                    padding: const EdgeInsets.symmetric(vertical: 12),
                    child: Row(
                      children: [
                        SizedBox(
                          width: 38,
                          child: Text(
                            entry.direction,
                            style: TextStyle(
                              fontSize: 12.5,
                              fontWeight: FontWeight.w700,
                              color: entry.direction == 'IN'
                                  ? const Color(0xFF16A34A)
                                  : const Color(0xFFD97706),
                            ),
                          ),
                        ),
                        const SizedBox(width: 10),
                        Expanded(
                          child: Text(
                            entry.label,
                            style: TextStyle(
                              fontSize: 14,
                              fontWeight: FontWeight.w500,
                              color: foreground,
                            ),
                          ),
                        ),
                        Text(
                          entry.time,
                          style: TextStyle(
                            fontSize: 13,
                            fontWeight: FontWeight.w500,
                            color: muted,
                          ),
                        ),
                      ],
                    ),
                  ),
                  Divider(height: 1, color: borderColor),
                ],
              ],
            );
          },
        );
      },
    );
  }
}

class _AttendanceLogTab extends StatefulWidget {
  const _AttendanceLogTab();

  @override
  State<_AttendanceLogTab> createState() => _AttendanceLogTabState();
}

class _AttendanceLogTabState extends State<_AttendanceLogTab> {
  HistoryFilterState _filter = const HistoryFilterState();

  static const List<String> _weekdayLetters = [
    'M',
    'T',
    'W',
    'T',
    'F',
    'S',
    'S',
  ];

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final borderColor =
        isDark ? const Color(0xFF27272A) : const Color(0xFFE4E4E7);
    final foreground =
        isDark ? const Color(0xFFFAFAFA) : const Color(0xFF09090B);
    final muted = isDark ? const Color(0xFFA1A1AA) : const Color(0xFF71717A);

    return ValueListenableBuilder<AttendanceState>(
      valueListenable: AttendanceService.stateNotifier,
      builder: (context, att, _) {
        final todayStatus = switch (att.stage) {
          AttendanceStage.present => StreakDayStatus.todayDone,
          AttendanceStage.absent => StreakDayStatus.todayMissed,
          AttendanceStage.notStarted ||
          AttendanceStage.openPending =>
            StreakDayStatus.todayOpen,
        };
        final todayIndex = DateTime.now().weekday - 1;
        final chainDays = [
          for (int i = 0; i < 7; i++)
            (
              letter: _weekdayLetters[(todayIndex + i) % 7],
              status: i == 0 ? todayStatus : StreakDayStatus.blank,
            ),
        ];
        final streakCount = att.stage == AttendanceStage.present ? 1 : 0;

        return ValueListenableBuilder<List<AttendanceLogEntry>>(
          valueListenable: AttendanceService.historyNotifier,
          builder: (context, allLogs, _) {
            final filteredLogs = allLogs
                .where((item) => _filter.matchesDateTime(item.timestamp))
                .toList();

            return ListView(
              padding: const EdgeInsets.fromLTRB(18, 16, 18, 100),
              children: [
                HairlineStreakChain(
                  days: chainDays,
                  streakCount: streakCount,
                  nextMilestone: 14,
                ),
                const SizedBox(height: 20),
                HistoryFilterBar(
                  state: _filter,
                  onChanged: (next) => setState(() => _filter = next),
                ),
                const SizedBox(height: 14),
                Divider(height: 1, color: borderColor),
                if (filteredLogs.isEmpty)
                  const Padding(
                    padding: EdgeInsets.symmetric(vertical: 16),
                    child: HairlineEmptyState(
                      kind: HairlineEmptyKind.history,
                      heading: 'No Matching Records',
                      description:
                          'Try adjusting your search or timeline filter.',
                    ),
                  )
                else
                  for (final item in filteredLogs) ...[
                    Padding(
                      padding: const EdgeInsets.symmetric(vertical: 14),
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                item.dateLabel,
                                style: TextStyle(
                                  fontSize: 14,
                                  fontWeight: FontWeight.w600,
                                  color: foreground,
                                ),
                              ),
                              const SizedBox(height: 2),
                              Text(
                                item.detail,
                                style: TextStyle(fontSize: 12.5, color: muted),
                              ),
                            ],
                          ),
                          Text(
                            item.status,
                            style: TextStyle(
                              fontSize: 12.5,
                              fontWeight: FontWeight.w600,
                              color: item.status == 'Present'
                                  ? const Color(0xFF16A34A)
                                  : item.status == 'Absent'
                                      ? const Color(0xFFDC2626)
                                      : const Color(0xFFD97706),
                            ),
                          ),
                        ],
                      ),
                    ),
                    Divider(height: 1, color: borderColor),
                  ],
              ],
            );
          },
        );
      },
    );
  }
}
