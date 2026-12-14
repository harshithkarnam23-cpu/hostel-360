import 'dart:async';

import 'package:hostel_360/services/ad_service.dart';
import 'package:hostel_360/services/leave_service.dart';
import 'package:hostel_360/widgets/empty_state.dart';
import 'package:hostel_360/widgets/hairline_stamp.dart';
import 'package:hostel_360/widgets/hairline_time_picker.dart';
import 'package:hostel_360/widgets/history_filter_bar.dart';
import 'package:hostel_360/widgets/service_scaffold.dart';
import 'package:material_ui/material_ui.dart';

/// Leave & Gate Pass service with `Pass`, `Apply`, and `History` tabs.
class LeavePage extends StatelessWidget {
  const LeavePage({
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
      title: 'Leave',
      netId: netId,
      onOpenProfile: onOpenProfile,
      tabIndexListenable: tabIndexListenable,
      bannerSlot: AdBannerSlot.leave,
      tabs: [
        ServiceTabItem(
          label: 'Pass',
          icon: Icons.badge_outlined,
          color: const Color(0xFF059669),
          body: _PassTab(netId: netId),
        ),
        const ServiceTabItem(
          label: 'Apply',
          icon: Icons.edit_calendar_outlined,
          color: Color(0xFF2563EB),
          body: _ApplyLeaveTab(),
        ),
        const ServiceTabItem(
          label: 'History',
          icon: Icons.history_rounded,
          color: Color(0xFFD97706),
          body: _LeaveHistoryTab(),
        ),
      ],
    );
  }
}

class _PassTab extends StatefulWidget {
  const _PassTab({required this.netId});

  final String netId;

  static String _formatTime(DateTime dt) {
    final local = dt.toLocal();
    final h12 = local.hour % 12 == 0 ? 12 : local.hour % 12;
    final min = local.minute.toString().padLeft(2, '0');
    final period = local.hour >= 12 ? 'PM' : 'AM';
    return '$h12:$min $period';
  }

  @override
  State<_PassTab> createState() => _PassTabState();
}

class _PassTabState extends State<_PassTab> {
  Timer? _expiryTimer;

  @override
  void initState() {
    super.initState();
    _expiryTimer = Timer.periodic(const Duration(seconds: 15), (_) {
      final pass = LeaveService.activePassNotifier.value;
      if (mounted && pass != null && pass.isExpired) {
        LeaveService.activePassNotifier.value = null;
      }
    });
  }

  @override
  void dispose() {
    _expiryTimer?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final borderColor =
        isDark ? const Color(0xFF27272A) : const Color(0xFFE4E4E7);
    final foreground =
        isDark ? const Color(0xFFFAFAFA) : const Color(0xFF09090B);
    final muted = isDark ? const Color(0xFFA1A1AA) : const Color(0xFF71717A);

    return ValueListenableBuilder<LeaveRequestState?>(
      valueListenable: LeaveService.pendingRequestNotifier,
      builder: (context, pending, _) {
        if (pending != null && pending.status == 'Pending') {
          return Padding(
            padding: const EdgeInsets.all(24),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  'Request In Review',
                  style: TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.w700,
                    color: Color(0xFFD97706),
                  ),
                ),
                const SizedBox(height: 10),
                Text(
                  '${pending.type} • ${pending.dates}',
                  style: TextStyle(
                    fontSize: 14.5,
                    fontWeight: FontWeight.w600,
                    color: foreground,
                  ),
                ),
                const SizedBox(height: 6),
                Text(
                  'Reason: ${pending.reason}',
                  style: TextStyle(fontSize: 13.5, color: muted),
                ),
                const SizedBox(height: 12),
                Text(
                  'Waiting for admin approval. Your gate pass will appear here only after it is accepted.',
                  style: TextStyle(fontSize: 13, color: muted),
                ),
              ],
            ),
          );
        }

        if (pending != null && pending.status == 'Returned') {
          return Padding(
            padding: const EdgeInsets.all(24),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  'Pass Returned — Action Needed',
                  style: TextStyle(
                    fontSize: 17,
                    fontWeight: FontWeight.w700,
                    color: Color(0xFFD97706),
                  ),
                ),
                const SizedBox(height: 10),
                Text(
                  pending.returnNote ??
                      'Please check your leave details and re-apply.',
                  style: TextStyle(
                    fontSize: 14.5,
                    height: 1.45,
                    color: foreground,
                  ),
                ),
                const SizedBox(height: 10),
                Text(
                  'Open the Apply tab to update and re-submit your request.',
                  style: TextStyle(fontSize: 13, color: muted),
                ),
              ],
            ),
          );
        }

        return ValueListenableBuilder<LeaveRequestState?>(
          valueListenable: LeaveService.activePassNotifier,
          builder: (context, pass, _) {
            if (pass == null || pass.isExpired) {
              return const HairlineEmptyState(
                kind: HairlineEmptyKind.pass,
                heading: 'No Pass Available',
                description:
                    'Approved gate passes appear here until their return time ends.',
              );
            }

            if (pass.status == 'Returned') {
              return Padding(
                padding: const EdgeInsets.all(24),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text(
                      'Pass Returned — Action Needed',
                      style: TextStyle(
                        fontSize: 17,
                        fontWeight: FontWeight.w700,
                        color: Color(0xFFD97706),
                      ),
                    ),
                    const SizedBox(height: 10),
                    Text(
                      pass.returnNote ??
                          'Please check your leave details and re-apply.',
                      style: TextStyle(
                        fontSize: 14.5,
                        height: 1.45,
                        color: foreground,
                      ),
                    ),
                    const SizedBox(height: 10),
                    Text(
                      'Open the Apply tab to update and re-submit your request.',
                      style: TextStyle(fontSize: 13, color: muted),
                    ),
                  ],
                ),
              );
            }

            return ListView(
              padding: const EdgeInsets.fromLTRB(20, 14, 20, 16),
              children: [
                Text(
                  'ACTIVE GATE PASS',
                  style: TextStyle(
                    fontSize: 11.5,
                    fontWeight: FontWeight.w600,
                    letterSpacing: 0.7,
                    color: muted,
                  ),
                ),
                const SizedBox(height: 6),
                Text(
                  '${pass.type} Pass',
                  style: TextStyle(
                    fontSize: 24,
                    fontWeight: FontWeight.w700,
                    letterSpacing: -0.5,
                    color: foreground,
                  ),
                ),
                const SizedBox(height: 22),
                Divider(height: 1, color: borderColor),
                _PassDetailRow(
                  label: 'Student Name',
                  value: 'Harshith Kumar',
                  foreground: foreground,
                  muted: muted,
                  borderColor: borderColor,
                ),
                _PassDetailRow(
                  label: 'NetID',
                  value: widget.netId.toLowerCase(),
                  foreground: foreground,
                  muted: muted,
                  borderColor: borderColor,
                ),
                _PassDetailRow(
                  label: 'Registration No.',
                  value: 'RA2211003010304',
                  foreground: foreground,
                  muted: muted,
                  borderColor: borderColor,
                ),
                _PassDetailRow(
                  label: 'Hostel & Room',
                  value: 'Paari Block • 304',
                  foreground: foreground,
                  muted: muted,
                  borderColor: borderColor,
                ),
                _PassDetailRow(
                  label: 'Out Time',
                  value: pass.fromTime,
                  foreground: foreground,
                  muted: muted,
                  borderColor: borderColor,
                ),
                _PassDetailRow(
                  label: 'In Time',
                  value: pass.toTime,
                  foreground: foreground,
                  muted: muted,
                  borderColor: borderColor,
                ),
                _PassDetailRow(
                  label: 'Reason',
                  value: pass.reason,
                  foreground: foreground,
                  muted: muted,
                  borderColor: borderColor,
                ),
                _PassDetailRow(
                  label: 'Verified At',
                  value: _PassTab._formatTime(pass.updatedAt),
                  foreground: foreground,
                  muted: muted,
                  borderColor: borderColor,
                ),
                const SizedBox(height: 10),
                Align(
                  alignment: Alignment.centerRight,
                  child: HairlineStamp(
                    label: 'Verified\nPass',
                    ringText:
                        'SRM HOSTELS • ${widget.netId.toLowerCase()} • ',
                    circular: true,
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

class _PassDetailRow extends StatelessWidget {
  const _PassDetailRow({
    required this.label,
    required this.value,
    required this.foreground,
    required this.muted,
    required this.borderColor,
  });

  final String label;
  final String value;
  final Color foreground;
  final Color muted;
  final Color borderColor;

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Padding(
          padding: const EdgeInsets.symmetric(vertical: 11),
          child: Row(
            children: [
              Expanded(
                flex: 4,
                child: Text(
                  label,
                  style: TextStyle(fontSize: 13.5, color: muted),
                ),
              ),
              Expanded(
                flex: 6,
                child: Text(
                  value,
                  textAlign: TextAlign.right,
                  style: TextStyle(
                    fontSize: 14.5,
                    fontWeight: FontWeight.w600,
                    color: foreground,
                  ),
                ),
              ),
            ],
          ),
        ),
        Divider(height: 1, color: borderColor),
      ],
    );
  }
}

class _ApplyLeaveTab extends StatefulWidget {
  const _ApplyLeaveTab();

  @override
  State<_ApplyLeaveTab> createState() => _ApplyLeaveTabState();
}

class _ApplyLeaveTabState extends State<_ApplyLeaveTab> {
  final TextEditingController _reasonController = TextEditingController();
  String _type = 'Day Outing';
  DateTime _fromDateTime = DateTime.now().add(const Duration(hours: 1));
  DateTime _toDateTime = DateTime.now().add(const Duration(hours: 5));
  String? _lastNotifiedReturnKey;

  @override
  void initState() {
    super.initState();
    LeaveService.pendingRequestNotifier.addListener(_onPendingChanged);
  }

  @override
  void dispose() {
    LeaveService.pendingRequestNotifier.removeListener(_onPendingChanged);
    _reasonController.dispose();
    super.dispose();
  }

  void _onPendingChanged() {
    final pending = LeaveService.pendingRequestNotifier.value;
    if (!mounted || pending == null || pending.status != 'Returned') return;
    final key =
        '${pending.updatedAt.millisecondsSinceEpoch}-${pending.returnNote}';
    if (_lastNotifiedReturnKey == key) return;
    _lastNotifiedReturnKey = key;
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          behavior: SnackBarBehavior.floating,
          backgroundColor: const Color(0xFFD97706),
          content: Text(
            'Leave returned: ${pending.returnNote ?? 'Please update & re-apply.'}',
          ),
        ),
      );
    });
  }

  String _formatDateTime(DateTime dt) {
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
    final local = dt.toLocal();
    final h12 = local.hour % 12 == 0 ? 12 : local.hour % 12;
    final min = local.minute.toString().padLeft(2, '0');
    final period = local.hour >= 12 ? 'PM' : 'AM';
    return '${months[local.month - 1]} ${local.day}, $h12:$min $period';
  }

  Future<void> _pickDateTime({required bool isFrom}) async {
    final initial = isFrom ? _fromDateTime : _toDateTime;
    final combined = await showHairlineDateTimePicker(
      context: context,
      title: isFrom ? 'Select Out Time' : 'Select In Time',
      initialDateTime: initial,
    );
    if (combined == null || !mounted) return;

    setState(() {
      if (isFrom) {
        _fromDateTime = combined;
        if (_toDateTime.isBefore(_fromDateTime)) {
          _toDateTime = _fromDateTime.add(const Duration(hours: 4));
        }
      } else {
        _toDateTime = combined.isBefore(_fromDateTime)
            ? _fromDateTime.add(const Duration(hours: 2))
            : combined;
      }
    });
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

    return ValueListenableBuilder<LeaveRequestState?>(
      valueListenable: LeaveService.pendingRequestNotifier,
      builder: (context, pending, _) {
        final isPendingReview = pending != null && pending.status == 'Pending';
        final isReturned = pending != null && pending.status == 'Returned';

        return ListView(
          padding: const EdgeInsets.fromLTRB(16, 16, 16, 100),
          children: [
            if (isPendingReview) ...[
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    '${pending.type} Request',
                    style: TextStyle(
                      fontSize: 15.5,
                      fontWeight: FontWeight.w700,
                      color: foreground,
                    ),
                  ),
                  const Text(
                    'In Review',
                    style: TextStyle(
                      fontSize: 13,
                      fontWeight: FontWeight.w600,
                      color: Color(0xFFD97706),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 6),
              Text(
                pending.dates,
                style: TextStyle(fontSize: 13.5, color: foreground),
              ),
              const SizedBox(height: 4),
              Text(
                'Reason: ${pending.reason}',
                style: TextStyle(fontSize: 13, color: muted),
              ),
              const SizedBox(height: 8),
              Text(
                'Waiting for warden approval. Once approved, it will move to Pass.',
                style: TextStyle(fontSize: 12.5, color: muted),
              ),
            ] else ...[
              if (isReturned) ...[
                Padding(
                  padding: const EdgeInsets.only(bottom: 14),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text(
                        'Returned — Action Needed',
                        style: TextStyle(
                          fontSize: 14,
                          fontWeight: FontWeight.w700,
                          color: Color(0xFFD97706),
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        pending.returnNote ??
                            'Please update your details and apply again.',
                        style: TextStyle(fontSize: 13.5, color: foreground),
                      ),
                      const SizedBox(height: 12),
                      Divider(height: 1, color: borderColor),
                    ],
                  ),
                ),
              ],
              DropdownButtonFormField<String>(
                initialValue: _type,
                decoration: InputDecoration(
                  labelText: 'Leave type',
                  border: const OutlineInputBorder(
                    borderRadius: BorderRadius.zero,
                  ),
                  enabledBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.zero,
                    borderSide: BorderSide(color: borderColor),
                  ),
                ),
                items: const [
                  DropdownMenuItem(
                    value: 'Day Outing',
                    child: Text('Day Outing'),
                  ),
                  DropdownMenuItem(
                    value: 'Home Visit',
                    child: Text('Home Visit'),
                  ),
                  DropdownMenuItem(value: 'Medical', child: Text('Medical')),
                ],
                onChanged: (v) {
                  if (v != null) setState(() => _type = v);
                },
              ),
              const SizedBox(height: 14),
              _DateTimeSelectorTile(
                label: 'Out Time',
                value: _formatDateTime(_fromDateTime),
                cardColor: cardColor,
                borderColor: borderColor,
                foreground: foreground,
                muted: muted,
                onTap: () => _pickDateTime(isFrom: true),
              ),
              const SizedBox(height: 10),
              _DateTimeSelectorTile(
                label: 'In Time',
                value: _formatDateTime(_toDateTime),
                cardColor: cardColor,
                borderColor: borderColor,
                foreground: foreground,
                muted: muted,
                onTap: () => _pickDateTime(isFrom: false),
              ),
              const SizedBox(height: 14),
              TextField(
                controller: _reasonController,
                maxLines: 3,
                decoration: InputDecoration(
                  hintText: 'Reason for leave',
                  hintStyle: TextStyle(color: muted),
                  border: const OutlineInputBorder(
                    borderRadius: BorderRadius.zero,
                  ),
                  enabledBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.zero,
                    borderSide: BorderSide(color: borderColor),
                  ),
                ),
              ),
              const SizedBox(height: 16),
              SizedBox(
                height: 46,
                child: FilledButton(
                  onPressed: () {
                    LeaveService.submitLeave(
                      type: _type,
                      fromTime: _formatDateTime(_fromDateTime),
                      toTime: _formatDateTime(_toDateTime),
                      reason: _reasonController.text,
                      expiresAt: _toDateTime,
                    );
                    ScaffoldMessenger.of(context).showSnackBar(
                      SnackBar(
                        behavior: SnackBarBehavior.floating,
                        content: Text('$_type request submitted for review.'),
                      ),
                    );
                    _reasonController.clear();
                  },
                  style: FilledButton.styleFrom(
                    backgroundColor: foreground,
                    foregroundColor:
                        isDark ? const Color(0xFF09090B) : Colors.white,
                    shape: const RoundedRectangleBorder(
                      borderRadius: BorderRadius.zero,
                    ),
                  ),
                  child: Text(
                    isReturned ? 'Re-submit Request' : 'Submit Request',
                  ),
                ),
              ),
            ],
          ],
        );
      },
    );
  }
}

class _DateTimeSelectorTile extends StatelessWidget {
  const _DateTimeSelectorTile({
    required this.label,
    required this.value,
    required this.cardColor,
    required this.borderColor,
    required this.foreground,
    required this.muted,
    required this.onTap,
  });

  final String label;
  final String value;
  final Color cardColor;
  final Color borderColor;
  final Color foreground;
  final Color muted;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: cardColor,
      borderRadius: BorderRadius.circular(999),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(999),
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 14),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(999),
            border: Border.all(color: borderColor),
          ),
          child: Row(
            children: [
              Text(
                label,
                style: TextStyle(
                  fontSize: 13.5,
                  fontWeight: FontWeight.w500,
                  color: muted,
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Text(
                  value,
                  textAlign: TextAlign.right,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    fontSize: 14.5,
                    fontWeight: FontWeight.w600,
                    color: foreground,
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _LeaveHistoryTab extends StatefulWidget {
  const _LeaveHistoryTab();

  @override
  State<_LeaveHistoryTab> createState() => _LeaveHistoryTabState();
}

class _LeaveHistoryTabState extends State<_LeaveHistoryTab> {
  HistoryFilterState _filter = const HistoryFilterState();

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final borderColor =
        isDark ? const Color(0xFF27272A) : const Color(0xFFE4E4E7);
    final foreground =
        isDark ? const Color(0xFFFAFAFA) : const Color(0xFF09090B);

    return ValueListenableBuilder<List<LeaveHistoryEntry>>(
      valueListenable: LeaveService.historyNotifier,
      builder: (context, items, _) {
        final filtered = items
            .where((item) => _filter.matchesDateTime(item.updatedAt))
            .toList();

        return Column(
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(18, 12, 18, 8),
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
                  ? HairlineEmptyState(
                      kind: HairlineEmptyKind.history,
                      heading: items.isEmpty
                          ? 'No Leave History Yet'
                          : 'No Matching Records',
                      description: items.isEmpty
                          ? 'Submitted leave and outing requests will appear here.'
                          : 'Try adjusting your search or timeline filter.',
                    )
                  : ListView.separated(
                      padding: const EdgeInsets.fromLTRB(18, 4, 18, 100),
                      itemCount: filtered.length,
                      separatorBuilder: (_, _) =>
                          Divider(height: 1, color: borderColor),
                      itemBuilder: (context, index) {
                        final item = filtered[index];
                        final statusColor = item.status == 'Rejected'
                            ? const Color(0xFFDC2626)
                            : item.status == 'Returned'
                                ? const Color(0xFFD97706)
                                : const Color(0xFF10B981);

                        return Padding(
                          padding: const EdgeInsets.symmetric(vertical: 14),
                          child: Row(
                            children: [
                              Expanded(
                                child: Text(
                                  '${item.type} • ${item.dates}',
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                  style: TextStyle(
                                    fontSize: 14,
                                    fontWeight: FontWeight.w500,
                                    color: foreground,
                                  ),
                                ),
                              ),
                              const SizedBox(width: 12),
                              Text(
                                item.updatedAt != null
                                    ? '${item.status} · ${_PassTab._formatTime(item.updatedAt!)}'
                                    : item.status,
                                style: TextStyle(
                                  fontSize: 12.5,
                                  fontWeight: FontWeight.w600,
                                  color: statusColor,
                                ),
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
    );
  }
}
