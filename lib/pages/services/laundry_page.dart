import 'package:hostel_360/services/ad_service.dart';
import 'package:hostel_360/services/laundry_service.dart';
import 'package:hostel_360/services/screen_security.dart';
import 'package:hostel_360/widgets/ad_banner_widget.dart';
import 'package:hostel_360/widgets/empty_state.dart';
import 'package:hostel_360/widgets/history_filter_bar.dart';
import 'package:hostel_360/widgets/service_scaffold.dart';
import 'package:material_ui/material_ui.dart';

/// Laundry service page with **Service** (hostel block, admin pickup/return
/// schedule, bag number, weekly opt-in/ignore & clothes breakdown) and **My Wash**.
class LaundryPage extends StatelessWidget {
  const LaundryPage({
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
      title: 'Laundry',
      netId: netId,
      onOpenProfile: onOpenProfile,
      tabIndexListenable: tabIndexListenable,
      bannerSlot: AdBannerSlot.laundry,
      tabs: const [
        ServiceTabItem(
          label: 'Service',
          icon: Icons.local_laundry_service_outlined,
          color: Color(0xFF0284C7),
          body: _LaundryServiceTab(),
        ),
        ServiceTabItem(
          label: 'My Wash',
          icon: Icons.schedule_rounded,
          color: Color(0xFF7C3AED),
          body: _MyWashTab(),
        ),
      ],
    );
  }
}

class _LaundryServiceTab extends StatefulWidget {
  const _LaundryServiceTab();

  @override
  State<_LaundryServiceTab> createState() => _LaundryServiceTabState();
}

class _LaundryServiceTabState extends State<_LaundryServiceTab> {
  static const String _bagNumber = 'LB-204';

  bool _giveThisWeek = true;
  int _shirts = 0;
  int _pants = 0;
  int _tshirts = 0;
  int _bedsheets = 0;
  int _others = 0;

  bool _wasSubmitted = false;

  @override
  void initState() {
    super.initState();
    ScreenSecurity.initListener();
    _wasSubmitted = LaundryService.requestNotifier.value.submitted;
    LaundryService.requestNotifier.addListener(_onRequestChanged);
  }

  @override
  void dispose() {
    LaundryService.requestNotifier.removeListener(_onRequestChanged);
    super.dispose();
  }

  void _onRequestChanged() {
    final isSubmitted = LaundryService.requestNotifier.value.submitted;
    if (_wasSubmitted && !isSubmitted && mounted) {
      setState(() {
        _giveThisWeek = true;
        _shirts = 0;
        _pants = 0;
        _tshirts = 0;
        _bedsheets = 0;
        _others = 0;
      });
    }
    _wasSubmitted = isSubmitted;
  }

  int get _total => _shirts + _pants + _tshirts + _bedsheets + _others;

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final cardColor = isDark ? const Color(0xFF141414) : Colors.white;
    final borderColor =
        isDark ? const Color(0xFF27272A) : const Color(0xFFE4E4E7);
    final foreground =
        isDark ? const Color(0xFFFAFAFA) : const Color(0xFF09090B);
    final muted = isDark ? const Color(0xFFA1A1AA) : const Color(0xFF71717A);
    final surfaceInset =
        isDark ? const Color(0xFF1C1C1E) : const Color(0xFFF4F4F5);

    return ValueListenableBuilder<LaundryScheduleState>(
      valueListenable: LaundryService.scheduleNotifier,
      builder: (context, schedule, _) {
        return ValueListenableBuilder<LaundryRequestState>(
          valueListenable: LaundryService.requestNotifier,
          builder: (context, req, _) {
            return ListView(
              padding: const EdgeInsets.fromLTRB(16, 4, 16, 28),
              children: [
                // Hostel Block, Admin Schedule & Bag Number (no-curved-edge box)
                Container(
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    color: cardColor,
                    border: Border.all(color: borderColor),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          Expanded(
                            child: Text(
                              schedule.hostelBlock,
                              style: TextStyle(
                                fontSize: 17,
                                fontWeight: FontWeight.w700,
                                color: foreground,
                              ),
                            ),
                          ),
                          Text(
                            schedule.status,
                            style: const TextStyle(
                              fontSize: 13,
                              fontWeight: FontWeight.w600,
                              color: Color(0xFF0284C7),
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 12),
                      Divider(height: 1, color: borderColor),
                      const SizedBox(height: 12),
                      _InfoRow(
                        label: 'Bag Number',
                        value: _bagNumber,
                        foreground: foreground,
                        muted: muted,
                        highlight: true,
                      ),
                      const SizedBox(height: 10),
                      _InfoRow(
                        label: 'Expected Pickup',
                        value: '${schedule.takeDay}, ${schedule.takeDate}',
                        foreground: foreground,
                        muted: muted,
                      ),
                      const SizedBox(height: 10),
                      _InfoRow(
                        label: 'Expected Return',
                        value: '${schedule.returnDay}, ${schedule.returnDate}',
                        foreground: foreground,
                        muted: muted,
                      ),
                    ],
                  ),
                ),

                const SizedBox(height: 20),

                // Weekly Laundry Request (clean, no outer card box)
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 2),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'This Week’s Request',
                        style: TextStyle(
                          fontSize: 15.5,
                          fontWeight: FontWeight.w700,
                          color: foreground,
                        ),
                      ),
                      const SizedBox(height: 12),
                      Row(
                        children: [
                          Expanded(
                            child: _ChoicePill(
                              label: 'Give This Week',
                              selected: _giveThisWeek && !req.ignored,
                              foreground: foreground,
                              muted: muted,
                              borderColor: borderColor,
                              surfaceInset: surfaceInset,
                              onTap: () {
                                setState(() => _giveThisWeek = true);
                                if (req.ignored) {
                                  LaundryService.resetRequest();
                                }
                              },
                            ),
                          ),
                          const SizedBox(width: 8),
                          Expanded(
                            child: _ChoicePill(
                              label: 'Ignore',
                              selected: !_giveThisWeek || req.ignored,
                              foreground: foreground,
                              muted: muted,
                              borderColor: borderColor,
                              surfaceInset: surfaceInset,
                              onTap: req.submitted
                                  ? null
                                  : () {
                                      setState(() => _giveThisWeek = false);
                                      LaundryService.setIgnored(true);
                                    },
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 14),
                      if (!_giveThisWeek || req.ignored)
                        Container(
                          width: double.infinity,
                          padding: const EdgeInsets.all(14),
                          decoration: BoxDecoration(
                            color: surfaceInset,
                            borderRadius: BorderRadius.circular(12),
                          ),
                          child: Text(
                            'Ignored for this week. Tap "Give This Week" anytime before pickup.',
                            style: TextStyle(fontSize: 13, color: muted),
                          ),
                        )
                      else if (req.submitted)
                        Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              req.accepted
                                  ? 'Request Accepted (${schedule.washStatus})'
                                  : 'Waiting for Admin Approval',
                              style: TextStyle(
                                fontSize: 15,
                                fontWeight: FontWeight.w700,
                                color: req.accepted
                                    ? const Color(0xFF16A34A)
                                    : const Color(0xFFD97706),
                              ),
                            ),
                            const SizedBox(height: 4),
                            Text(
                              '${req.total} clothes • Bag $_bagNumber • Pickup ${schedule.takeDay}, ${schedule.takeDate}',
                              style: TextStyle(
                                fontSize: 13.5,
                                color: foreground,
                              ),
                            ),
                            const SizedBox(height: 8),
                            Text(
                              req.accepted
                                  ? 'Bag is ready for pickup. Track live wash status in My Wash.'
                                  : 'Note: Clothes count is locked. Laundry admin must accept before pickup.',
                              style: TextStyle(
                                fontSize: 12.5,
                                color: muted,
                              ),
                            ),
                          ],
                        )
                      else ...[
                        _ClothStepperRow(
                          label: 'Shirts',
                          count: _shirts,
                          foreground: foreground,
                          muted: muted,
                          surfaceInset: surfaceInset,
                          onChanged: (v) => setState(() => _shirts = v),
                        ),
                        _ClothStepperRow(
                          label: 'Pants',
                          count: _pants,
                          foreground: foreground,
                          muted: muted,
                          surfaceInset: surfaceInset,
                          onChanged: (v) => setState(() => _pants = v),
                        ),
                        _ClothStepperRow(
                          label: 'T-Shirts',
                          count: _tshirts,
                          foreground: foreground,
                          muted: muted,
                          surfaceInset: surfaceInset,
                          onChanged: (v) => setState(() => _tshirts = v),
                        ),
                        _ClothStepperRow(
                          label: 'Bedsheets & Towels',
                          count: _bedsheets,
                          foreground: foreground,
                          muted: muted,
                          surfaceInset: surfaceInset,
                          onChanged: (v) => setState(() => _bedsheets = v),
                        ),
                        _ClothStepperRow(
                          label: 'Others',
                          count: _others,
                          foreground: foreground,
                          muted: muted,
                          surfaceInset: surfaceInset,
                          onChanged: (v) => setState(() => _others = v),
                        ),
                        const SizedBox(height: 8),
                        Divider(height: 1, color: borderColor),
                        const SizedBox(height: 12),
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Text(
                              'Total Clothes',
                              style: TextStyle(
                                fontSize: 14.5,
                                fontWeight: FontWeight.w700,
                                color: foreground,
                              ),
                            ),
                            Text(
                              '$_total',
                              style: TextStyle(
                                fontSize: 16,
                                fontWeight: FontWeight.w700,
                                color: foreground,
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 14),
                        SizedBox(
                          width: double.infinity,
                          height: 46,
                          child: FilledButton(
                            onPressed: _total > 0
                                ? () => LaundryService.submitRequest(
                                      shirts: _shirts,
                                      pants: _pants,
                                      tshirts: _tshirts,
                                      bedsheets: _bedsheets,
                                      others: _others,
                                    )
                                : null,
                            style: FilledButton.styleFrom(
                              backgroundColor: const Color(0xFF0284C7),
                              foregroundColor: Colors.white,
                              shape: const RoundedRectangleBorder(
                                borderRadius: BorderRadius.zero,
                              ),
                            ),
                            child: const Text(
                              'Submit Request',
                              style: TextStyle(
                                fontSize: 14.5,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                          ),
                        ),
                        const SizedBox(height: 10),
                        Text(
                          'Note: Once submitted, the number of clothes cannot be edited.',
                          style: TextStyle(
                            fontSize: 12.5,
                            color: muted,
                          ),
                        ),
                      ],
                    ],
                  ),
                ),
              ],
            );
          },
        );
      },
    );
  }
}

class _MyWashTab extends StatelessWidget {
  const _MyWashTab();

  void _openHistoryPage(BuildContext context) {
    Navigator.of(context).push<void>(
      PageRouteBuilder<void>(
        transitionDuration: const Duration(milliseconds: 220),
        reverseTransitionDuration: const Duration(milliseconds: 200),
        pageBuilder: (_, _, _) => const _LaundryHistoryPage(),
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
    final cardColor = isDark ? const Color(0xFF141414) : Colors.white;
    final borderColor =
        isDark ? const Color(0xFF27272A) : const Color(0xFFE4E4E7);
    final foreground =
        isDark ? const Color(0xFFFAFAFA) : const Color(0xFF09090B);
    final muted = isDark ? const Color(0xFFA1A1AA) : const Color(0xFF71717A);

    return Scaffold(
      backgroundColor: Colors.transparent,
      floatingActionButtonLocation: FloatingActionButtonLocation.endFloat,
      floatingActionButton: Padding(
        padding: const EdgeInsets.only(bottom: 6, right: 4),
        child: Material(
          color: const Color(0xFF0284C7),
          elevation: 0,
          borderRadius: BorderRadius.circular(22),
          child: InkWell(
            onTap: () => _openHistoryPage(context),
            borderRadius: BorderRadius.circular(22),
            child: const SizedBox(
              width: 84,
              height: 84,
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(
                    Icons.history_rounded,
                    size: 38,
                    color: Colors.white,
                  ),
                  SizedBox(height: 3),
                  Text(
                    'History',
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
      body: ValueListenableBuilder<LaundryScheduleState>(
        valueListenable: LaundryService.scheduleNotifier,
        builder: (context, schedule, _) {
          return ValueListenableBuilder<LaundryRequestState>(
            valueListenable: LaundryService.requestNotifier,
            builder: (context, req, _) {
              if (!req.submitted) {
                return const HairlineEmptyState(
                  kind: HairlineEmptyKind.washer,
                  heading: 'Active & Past Washes',
                  description:
                      'Submit a weekly laundry request in the Service tab to track it here.',
                );
              }

              final norm = schedule.washStatus.trim().toLowerCase();
              int currentStageIdx = LaundryService.washStages.indexWhere(
                (s) => s.toLowerCase() == norm,
              );
              if (currentStageIdx < 0) {
                if (norm.contains('return')) {
                  currentStageIdx = 3;
                } else if (norm.contains('complet') || norm.contains('wash')) {
                  currentStageIdx = 2;
                } else if (norm.contains('picked')) {
                  currentStageIdx = 1;
                } else {
                  currentStageIdx = 0;
                }
              }
              final activeStage = LaundryService.washStages[currentStageIdx];

              return ListView(
                padding: const EdgeInsets.fromLTRB(18, 8, 18, 110),
                children: [
                  // Present Active Delivery Status (clean, no outer box)
                  Row(
                    children: [
                      Expanded(
                        child: Text(
                          'Bag LB-204',
                          style: TextStyle(
                            fontSize: 16,
                            fontWeight: FontWeight.w700,
                            color: foreground,
                          ),
                        ),
                      ),
                      Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          _LivePulseDot(
                            color: req.accepted
                                ? const Color(0xFF16A34A)
                                : const Color(0xFFD97706),
                          ),
                          const SizedBox(width: 7),
                          AnimatedSwitcher(
                            duration: const Duration(milliseconds: 220),
                            child: Text(
                              req.accepted
                                  ? activeStage
                                  : 'Waiting for Approval',
                              key: ValueKey('${req.accepted}-$activeStage'),
                              style: TextStyle(
                                fontSize: 13.5,
                                fontWeight: FontWeight.w600,
                                color: req.accepted
                                    ? const Color(0xFF16A34A)
                                    : const Color(0xFFD97706),
                              ),
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                  const SizedBox(height: 6),
                  Text(
                    '${schedule.daysToReturn} days to return • Expected ${schedule.returnDay}, ${schedule.returnDate}',
                    style: TextStyle(fontSize: 13, color: muted),
                  ),
                  if (req.accepted) ...[
                    const SizedBox(height: 16),
                    for (int i = 0;
                        i < LaundryService.washStages.length;
                        i++) ...[
                      _WashStageRow(
                        label: LaundryService.washStages[i],
                        timestamp: schedule
                            .stageTimestamps[LaundryService.washStages[i]],
                        completed: i <= currentStageIdx,
                        isCurrent: i == currentStageIdx,
                        isLast: i == LaundryService.washStages.length - 1,
                        foreground: foreground,
                        muted: muted,
                      ),
                    ],
                  ] else ...[
                    const SizedBox(height: 10),
                    Text(
                      'Waiting for laundry admin to accept your request before bag pickup.',
                      style: TextStyle(fontSize: 13, color: muted),
                    ),
                  ],

                  const SizedBox(height: 18),
                  Divider(height: 1, color: borderColor),
                  const SizedBox(height: 16),

                  // Clothes Given Box (sharp edges)
                  Container(
                    padding: const EdgeInsets.all(16),
                    decoration: BoxDecoration(
                      color: cardColor,
                      border: Border.all(color: borderColor),
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            Expanded(
                              child: Text(
                                'Clothes Given',
                                style: TextStyle(
                                  fontSize: 15.5,
                                  fontWeight: FontWeight.w700,
                                  color: foreground,
                                ),
                              ),
                            ),
                            Text(
                              '${req.total} total',
                              style: TextStyle(
                                fontSize: 13.5,
                                fontWeight: FontWeight.w600,
                                color: foreground,
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 12),
                        Divider(height: 1, color: borderColor),
                        const SizedBox(height: 12),
                        _InfoRow(
                          label: 'Shirts',
                          value: '${req.shirts}',
                          foreground: foreground,
                          muted: muted,
                        ),
                        const SizedBox(height: 6),
                        _InfoRow(
                          label: 'Pants',
                          value: '${req.pants}',
                          foreground: foreground,
                          muted: muted,
                        ),
                        const SizedBox(height: 6),
                        _InfoRow(
                          label: 'T-Shirts',
                          value: '${req.tshirts}',
                          foreground: foreground,
                          muted: muted,
                        ),
                        const SizedBox(height: 6),
                        _InfoRow(
                          label: 'Bedsheets & Towels',
                          value: '${req.bedsheets}',
                          foreground: foreground,
                          muted: muted,
                        ),
                        const SizedBox(height: 6),
                        _InfoRow(
                          label: 'Others',
                          value: '${req.others}',
                          foreground: foreground,
                          muted: muted,
                        ),
                      ],
                    ),
                  ),
                ],
              );
            },
          );
        },
      ),
    );
  }
}

class _LaundryHistoryPage extends StatefulWidget {
  const _LaundryHistoryPage();

  @override
  State<_LaundryHistoryPage> createState() => _LaundryHistoryPageState();
}

class _LaundryHistoryPageState extends State<_LaundryHistoryPage> {
  HistoryFilterState _filter = const HistoryFilterState();

  static String _formatTime(DateTime dt) {
    final local = dt.toLocal();
    final h12 = local.hour % 12 == 0 ? 12 : local.hour % 12;
    final min = local.minute.toString().padLeft(2, '0');
    final period = local.hour >= 12 ? 'PM' : 'AM';
    return '$h12:$min $period';
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final bgColor =
        isDark ? const Color(0xFF09090B) : const Color(0xFFFAFAFA);
    final cardColor = isDark ? const Color(0xFF141414) : Colors.white;
    final borderColor =
        isDark ? const Color(0xFF27272A) : const Color(0xFFE4E4E7);
    final foreground =
        isDark ? const Color(0xFFFAFAFA) : const Color(0xFF09090B);
    final muted = isDark ? const Color(0xFFA1A1AA) : const Color(0xFF71717A);

    return Scaffold(
      backgroundColor: bgColor,
      appBar: AppBar(
        toolbarHeight: 64,
        backgroundColor: bgColor,
        elevation: 0,
        scrolledUnderElevation: 0,
        leading: IconButton(
          tooltip: 'Close history',
          onPressed: () => Navigator.of(context).pop(),
          icon: Icon(Icons.close_rounded, size: 22, color: foreground),
        ),
        title: Text(
          'Laundry History',
          style: TextStyle(
            fontSize: 18,
            fontWeight: FontWeight.w700,
            color: foreground,
          ),
        ),
        bottom: PreferredSize(
          preferredSize: const Size.fromHeight(1),
          child: Container(height: 1, color: borderColor),
        ),
      ),
      body: ValueListenableBuilder<List<LaundryHistoryEntry>>(
        valueListenable: LaundryService.historyNotifier,
        builder: (context, history, _) {
          if (history.isEmpty) {
            return const HairlineEmptyState(
              kind: HairlineEmptyKind.washer,
              heading: 'No Completed Washes Yet',
              description:
                  'Completed laundry deliveries appear here automatically once returned.',
            );
          }

          final filtered = history
              .where((entry) => _filter.matchesDateTime(entry.returnedAt))
              .toList();

          return Column(
            children: [
              Padding(
                padding: const EdgeInsets.fromLTRB(16, 14, 16, 6),
                child: Align(
                  alignment: Alignment.centerLeft,
                  child: HistoryFilterBar(
                    state: _filter,
                    onChanged: (next) => setState(() => _filter = next),
                  ),
                ),
              ),
              Expanded(
                child: filtered.isEmpty
                    ? const HairlineEmptyState(
                        kind: HairlineEmptyKind.history,
                        heading: 'No Matching Washes',
                        description:
                            'Try adjusting your search or timeline filter.',
                      )
                    : ListView.separated(
                        padding: const EdgeInsets.all(16),
                        itemCount: filtered.length,
                        separatorBuilder: (_, _) => const SizedBox(height: 12),
                        itemBuilder: (context, index) {
                          final entry = filtered[index];
              return Container(
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: cardColor,
                  border: Border.all(color: borderColor),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Expanded(
                          child: Text(
                            '${entry.takeDay}, ${entry.takeDate} → ${entry.returnDay}, ${entry.returnDate}',
                            style: TextStyle(
                              fontSize: 14.5,
                              fontWeight: FontWeight.w700,
                              color: foreground,
                            ),
                          ),
                        ),
                        Text(
                          'Returned ${_formatTime(entry.returnedAt)}',
                          style: const TextStyle(
                            fontSize: 12.5,
                            fontWeight: FontWeight.w600,
                            color: Color(0xFF16A34A),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 4),
                    Text(
                      '${entry.hostelBlock} • Bag ${entry.bagNumber} • ${entry.total} clothes',
                      style: TextStyle(fontSize: 13, color: muted),
                    ),
                    const SizedBox(height: 12),
                    Divider(height: 1, color: borderColor),
                    const SizedBox(height: 10),
                    _InfoRow(
                      label: 'Shirts',
                      value: '${entry.shirts}',
                      foreground: foreground,
                      muted: muted,
                    ),
                    const SizedBox(height: 5),
                    _InfoRow(
                      label: 'Pants',
                      value: '${entry.pants}',
                      foreground: foreground,
                      muted: muted,
                    ),
                    const SizedBox(height: 5),
                    _InfoRow(
                      label: 'T-Shirts',
                      value: '${entry.tshirts}',
                      foreground: foreground,
                      muted: muted,
                    ),
                    const SizedBox(height: 5),
                    _InfoRow(
                      label: 'Bedsheets & Towels',
                      value: '${entry.bedsheets}',
                      foreground: foreground,
                      muted: muted,
                    ),
                    const SizedBox(height: 5),
                    _InfoRow(
                      label: 'Others',
                      value: '${entry.others}',
                      foreground: foreground,
                      muted: muted,
                    ),
                  ],
                ),
                        );
                      },
                    ),
              ),
            ],
          );
        },
      ),
      bottomNavigationBar: AdService.adsEnabled
          ? const SafeArea(
              top: false,
              child: AdBannerWidget(slot: AdBannerSlot.laundryHistory),
            )
          : null,
    );
  }
}

class _InfoRow extends StatelessWidget {
  const _InfoRow({
    required this.label,
    required this.value,
    required this.foreground,
    required this.muted,
    this.highlight = false,
  });

  final String label;
  final String value;
  final Color foreground;
  final Color muted;
  final bool highlight;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Expanded(
          child: Text(
            label,
            style: TextStyle(fontSize: 13.5, color: muted),
          ),
        ),
        Text(
          value,
          style: TextStyle(
            fontSize: 13.5,
            fontWeight: highlight ? FontWeight.w700 : FontWeight.w600,
            color: foreground,
          ),
        ),
      ],
    );
  }
}

class _ChoicePill extends StatelessWidget {
  const _ChoicePill({
    required this.label,
    required this.selected,
    required this.foreground,
    required this.muted,
    required this.borderColor,
    required this.surfaceInset,
    required this.onTap,
  });

  final String label;
  final bool selected;
  final Color foreground;
  final Color muted;
  final Color borderColor;
  final Color surfaceInset;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: selected ? foreground : surfaceInset,
      borderRadius: BorderRadius.circular(999),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(999),
        child: Container(
          height: 40,
          alignment: Alignment.center,
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(999),
            border: Border.all(
              color: selected ? foreground : borderColor,
            ),
          ),
          child: Text(
            label,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: TextStyle(
              fontSize: 13,
              fontWeight: FontWeight.w600,
              color: selected
                  ? (Theme.of(context).brightness == Brightness.dark
                      ? const Color(0xFF09090B)
                      : Colors.white)
                  : muted,
            ),
          ),
        ),
      ),
    );
  }
}

class _ClothStepperRow extends StatelessWidget {
  const _ClothStepperRow({
    required this.label,
    required this.count,
    required this.foreground,
    required this.muted,
    required this.surfaceInset,
    required this.onChanged,
  });

  final String label;
  final int count;
  final Color foreground;
  final Color muted;
  final Color surfaceInset;
  final ValueChanged<int> onChanged;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 5),
      child: Row(
        children: [
          Expanded(
            child: Text(
              label,
              style: TextStyle(
                fontSize: 14,
                fontWeight: FontWeight.w500,
                color: foreground,
              ),
            ),
          ),
          _StepBtn(
            icon: Icons.remove,
            surfaceInset: surfaceInset,
            color: count > 0 ? foreground : muted,
            onTap: count > 0 ? () => onChanged(count - 1) : null,
          ),
          SizedBox(
            width: 34,
            child: Text(
              '$count',
              textAlign: TextAlign.center,
              style: TextStyle(
                fontSize: 14.5,
                fontWeight: FontWeight.w600,
                color: foreground,
              ),
            ),
          ),
          _StepBtn(
            icon: Icons.add,
            surfaceInset: surfaceInset,
            color: foreground,
            onTap: () => onChanged(count + 1),
          ),
        ],
      ),
    );
  }
}

class _StepBtn extends StatelessWidget {
  const _StepBtn({
    required this.icon,
    required this.surfaceInset,
    required this.color,
    this.onTap,
  });

  final IconData icon;
  final Color surfaceInset;
  final Color color;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: surfaceInset,
      shape: const CircleBorder(),
      child: InkWell(
        onTap: onTap,
        customBorder: const CircleBorder(),
        child: SizedBox(
          width: 32,
          height: 32,
          child: Icon(icon, size: 16, color: color),
        ),
      ),
    );
  }
}

class _LivePulseDot extends StatefulWidget {
  const _LivePulseDot({required this.color, this.size = 8});

  final Color color;
  final double size;

  @override
  State<_LivePulseDot> createState() => _LivePulseDotState();
}

class _LivePulseDotState extends State<_LivePulseDot>
    with SingleTickerProviderStateMixin {
  late final AnimationController _ctrl;

  @override
  void initState() {
    super.initState();
    _ctrl = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1200),
    )..repeat(reverse: true);
  }

  @override
  void dispose() {
    _ctrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: _ctrl,
      builder: (context, _) {
        final glowAlpha = 0.20 + _ctrl.value * 0.35;
        return Container(
          width: widget.size,
          height: widget.size,
          decoration: BoxDecoration(
            color: widget.color,
            shape: BoxShape.circle,
            boxShadow: [
              BoxShadow(
                color: widget.color.withValues(alpha: glowAlpha),
                blurRadius: 6 + _ctrl.value * 4,
                spreadRadius: 1 + _ctrl.value * 1.5,
              ),
            ],
          ),
        );
      },
    );
  }
}

class _WashStageRow extends StatelessWidget {
  const _WashStageRow({
    required this.label,
    required this.timestamp,
    required this.completed,
    required this.isCurrent,
    required this.isLast,
    required this.foreground,
    required this.muted,
  });

  final String label;
  final DateTime? timestamp;
  final bool completed;
  final bool isCurrent;
  final bool isLast;
  final Color foreground;
  final Color muted;

  static String _formatTime(DateTime dt) {
    final local = dt.toLocal();
    final h12 = local.hour % 12 == 0 ? 12 : local.hour % 12;
    final min = local.minute.toString().padLeft(2, '0');
    final period = local.hour >= 12 ? 'PM' : 'AM';
    return '$h12:$min $period';
  }

  @override
  Widget build(BuildContext context) {
    const activeColor = Color(0xFF16A34A);
    final dotColor = completed ? activeColor : muted.withValues(alpha: 0.35);

    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Column(
          children: [
            AnimatedContainer(
              duration: const Duration(milliseconds: 260),
              width: 16,
              height: 16,
              margin: const EdgeInsets.only(top: 1),
              decoration: BoxDecoration(
                color: completed ? activeColor : Colors.transparent,
                shape: BoxShape.circle,
                border: Border.all(color: dotColor, width: 1.8),
                boxShadow: isCurrent
                    ? [
                        BoxShadow(
                          color: activeColor.withValues(alpha: 0.38),
                          blurRadius: 8,
                          spreadRadius: 1.5,
                        ),
                      ]
                    : null,
              ),
              alignment: Alignment.center,
              child: isCurrent
                  ? const _LivePulseDot(color: Colors.white, size: 6)
                  : completed
                      ? const Icon(Icons.check, size: 10, color: Colors.white)
                      : null,
            ),
            if (!isLast)
              AnimatedContainer(
                duration: const Duration(milliseconds: 260),
                width: 1.8,
                height: 20,
                color: (completed && !isCurrent)
                    ? activeColor
                    : muted.withValues(alpha: 0.25),
              ),
          ],
        ),
        const SizedBox(width: 12),
        Expanded(
          child: Padding(
            padding: EdgeInsets.only(bottom: isLast ? 0 : 12),
            child: Row(
              children: [
                Expanded(
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Flexible(
                        child: Text(
                          label,
                          overflow: TextOverflow.ellipsis,
                          style: TextStyle(
                            fontSize: 13.5,
                            fontWeight:
                                isCurrent ? FontWeight.w700 : FontWeight.w500,
                            color: completed ? foreground : muted,
                          ),
                        ),
                      ),
                      if (isCurrent) ...[
                        const SizedBox(width: 8),
                        const Text(
                          '• Live',
                          style: TextStyle(
                            fontSize: 11.5,
                            fontWeight: FontWeight.w600,
                            color: activeColor,
                          ),
                        ),
                      ],
                    ],
                  ),
                ),
                if (timestamp != null) ...[
                  const SizedBox(width: 8),
                  Text(
                    _formatTime(timestamp!),
                    style: TextStyle(
                      fontSize: 12,
                      fontWeight: FontWeight.w500,
                      color: muted,
                    ),
                  ),
                ],
              ],
            ),
          ),
        ),
      ],
    );
  }
}
