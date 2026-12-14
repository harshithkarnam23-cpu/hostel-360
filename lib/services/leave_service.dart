import 'package:flutter/foundation.dart';

class LeaveRequestState {
  const LeaveRequestState({
    required this.type,
    required this.fromTime,
    required this.toTime,
    required this.dates,
    required this.reason,
    required this.status,
    required this.updatedAt,
    this.expiresAt,
    this.returnNote,
  });

  final String type;
  final String fromTime;
  final String toTime;
  final String dates;
  final String reason;
  final String status; // 'Pending' | 'Approved' | 'Returned'
  final DateTime updatedAt;
  final DateTime? expiresAt;
  final String? returnNote;

  bool get isExpired =>
      status == 'Approved' &&
      expiresAt != null &&
      DateTime.now().isAfter(expiresAt!);
}

class LeaveHistoryEntry {
  const LeaveHistoryEntry({
    required this.type,
    required this.dates,
    required this.status,
    this.reason = '',
    this.updatedAt,
  });

  final String type;
  final String dates;
  final String status;
  final String reason;
  final DateTime? updatedAt;
}

abstract final class LeaveService {
  static DateTime _endOfToday() {
    final now = DateTime.now();
    return DateTime(now.year, now.month, now.day, 23, 59, 59);
  }

  /// Currently active (Approved or Returned-for-review) pass shown in Pass tab.
  /// `null` when no pass is available or latest request was Rejected.
  static final ValueNotifier<LeaveRequestState?> activePassNotifier =
      ValueNotifier<LeaveRequestState?>(
    LeaveRequestState(
      type: 'Day Outing',
      fromTime: 'Today, 4:00 PM',
      toTime: 'Today, 8:30 PM',
      dates: 'Today, 4:00 PM – 8:30 PM',
      reason: 'Local outing',
      status: 'Approved',
      updatedAt: DateTime.now(),
      expiresAt: _endOfToday(),
    ),
  );

  /// Pending / Returned-for-changes request in Review (never moves to Pass as Approved until admin accepts).
  static final ValueNotifier<LeaveRequestState?> pendingRequestNotifier =
      ValueNotifier<LeaveRequestState?>(null);

  static final ValueNotifier<List<LeaveHistoryEntry>> historyNotifier =
      ValueNotifier<List<LeaveHistoryEntry>>([
    LeaveHistoryEntry(
      type: 'Home Visit',
      dates: 'Nov 28 – Nov 30',
      status: 'Approved',
      updatedAt: DateTime(2026, 11, 28, 10, 30),
    ),
    LeaveHistoryEntry(
      type: 'Day Outing',
      dates: 'Nov 19, 4:00 PM',
      status: 'Returned',
      updatedAt: DateTime(2026, 11, 19, 16, 0),
    ),
  ]);

  static void submitLeave({
    required String type,
    required String fromTime,
    required String toTime,
    required String reason,
    DateTime? expiresAt,
  }) {
    final cleanFrom =
        fromTime.trim().isEmpty ? 'Today, 4:00 PM' : fromTime.trim();
    final cleanTo = toTime.trim().isEmpty ? 'Today, 8:30 PM' : toTime.trim();
    pendingRequestNotifier.value = LeaveRequestState(
      type: type,
      fromTime: cleanFrom,
      toTime: cleanTo,
      dates: '$cleanFrom – $cleanTo',
      reason: reason.trim().isEmpty ? 'Personal' : reason.trim(),
      status: 'Pending',
      updatedAt: DateTime.now(),
      expiresAt: expiresAt,
    );
  }

  static void adminUpdateStatus(String rawStatus, {String? note}) {
    final norm = rawStatus.trim().toLowerCase();
    final pending = pendingRequestNotifier.value;
    final now = DateTime.now();

    if (norm.contains('approv')) {
      if (pending != null) {
        final approved = LeaveRequestState(
          type: pending.type,
          fromTime: pending.fromTime,
          toTime: pending.toTime,
          dates: pending.dates,
          reason: pending.reason,
          status: 'Approved',
          updatedAt: now,
          expiresAt: pending.expiresAt,
        );
        activePassNotifier.value = approved;
        historyNotifier.value = [
          LeaveHistoryEntry(
            type: pending.type,
            dates: pending.dates,
            status: 'Approved',
            reason: pending.reason,
            updatedAt: now,
          ),
          ...historyNotifier.value,
        ];
        pendingRequestNotifier.value = null;
      }
      return;
    }

    if (norm.contains('reject')) {
      activePassNotifier.value = null;
      if (pending != null) {
        historyNotifier.value = [
          LeaveHistoryEntry(
            type: pending.type,
            dates: pending.dates,
            status: 'Rejected',
            reason: pending.reason,
            updatedAt: now,
          ),
          ...historyNotifier.value,
        ];
        pendingRequestNotifier.value = null;
      }
      return;
    }

    if (norm.contains('return')) {
      if (pending != null) {
        final cleanNote = (note != null && note.trim().isNotEmpty)
            ? note.trim()
            : 'Please update your dates or reason and re-submit.';
        final returnedState = LeaveRequestState(
          type: pending.type,
          fromTime: pending.fromTime,
          toTime: pending.toTime,
          dates: pending.dates,
          reason: pending.reason,
          status: 'Returned',
          updatedAt: now,
          expiresAt: pending.expiresAt,
          returnNote: cleanNote,
        );
        pendingRequestNotifier.value = returnedState;
        activePassNotifier.value = returnedState;
      }
    }
  }
}
