import 'package:flutter/foundation.dart';

enum AttendanceStage {
  notStarted,
  openPending,
  present,
  absent,
}

class InOutLogEntry {
  const InOutLogEntry({
    required this.direction, // 'IN' | 'OUT'
    required this.label,
    required this.time,
  });

  final String direction;
  final String label;
  final String time;
}

class AttendanceLogEntry {
  const AttendanceLogEntry({
    required this.dateLabel,
    required this.detail,
    required this.status,
    required this.timestamp,
  });

  final String dateLabel;
  final String detail;
  final String status;
  final DateTime timestamp;
}

class AttendanceState {
  const AttendanceState({
    required this.stage,
    required this.subtitle,
  });

  final AttendanceStage stage;
  final String subtitle;
}

abstract final class AttendanceService {
  static final ValueNotifier<AttendanceState> stateNotifier =
      ValueNotifier<AttendanceState>(
    const AttendanceState(
      stage: AttendanceStage.present,
      subtitle: 'Biometric check-in recorded at 9:12 PM',
    ),
  );

  static final ValueNotifier<List<InOutLogEntry>> todayInOutNotifier =
      ValueNotifier<List<InOutLogEntry>>(const [
    InOutLogEntry(
      direction: 'IN',
      label: 'Entered Hostel',
      time: '8:55 PM',
    ),
    InOutLogEntry(
      direction: 'OUT',
      label: 'Left Hostel',
      time: '4:30 PM',
    ),
    InOutLogEntry(
      direction: 'IN',
      label: 'Entered Hostel',
      time: '1:15 PM',
    ),
    InOutLogEntry(
      direction: 'OUT',
      label: 'Left Hostel',
      time: '8:45 AM',
    ),
  ]);

  static final ValueNotifier<List<AttendanceLogEntry>> historyNotifier =
      ValueNotifier<List<AttendanceLogEntry>>([
    AttendanceLogEntry(
      dateLabel: 'Today',
      detail: '9:12 PM • Biometric',
      status: 'Present',
      timestamp: DateTime.now(),
    ),
    AttendanceLogEntry(
      dateLabel: 'Yesterday',
      detail: '8:58 PM • Biometric',
      status: 'Present',
      timestamp: DateTime.now().subtract(const Duration(days: 1)),
    ),
    AttendanceLogEntry(
      dateLabel: 'Dec 5',
      detail: '9:04 PM • Biometric',
      status: 'Present',
      timestamp: DateTime(2026, 12, 5, 21, 4),
    ),
    AttendanceLogEntry(
      dateLabel: 'Dec 4',
      detail: 'Approved Day Outing',
      status: 'On Leave',
      timestamp: DateTime(2026, 12, 4, 15, 0),
    ),
  ]);

  static String _nowTime() {
    final local = DateTime.now().toLocal();
    final h12 = local.hour % 12 == 0 ? 12 : local.hour % 12;
    final min = local.minute.toString().padLeft(2, '0');
    final period = local.hour >= 12 ? 'PM' : 'AM';
    return '$h12:$min $period';
  }

  static void setStage(String rawStage) {
    final norm = rawStage.trim().toLowerCase();
    final time = _nowTime();
    if (norm.contains('not') || norm.contains('clos')) {
      stateNotifier.value = const AttendanceState(
        stage: AttendanceStage.notStarted,
        subtitle: 'Service has not started',
      );
    } else if (norm.contains('open') ||
        norm.contains('start') ||
        norm.contains('pend')) {
      stateNotifier.value = const AttendanceState(
        stage: AttendanceStage.openPending,
        subtitle: 'Service open • No response yet',
      );
    } else if (norm.contains('abs')) {
      stateNotifier.value = AttendanceState(
        stage: AttendanceStage.absent,
        subtitle: 'Marked absent at $time',
      );
    } else if (norm.contains('pres')) {
      stateNotifier.value = AttendanceState(
        stage: AttendanceStage.present,
        subtitle: 'Biometric check-in recorded at $time',
      );
    }
  }

  static void recordInOut(String direction) {
    final dir = direction.trim().toUpperCase() == 'OUT' ? 'OUT' : 'IN';
    final entry = InOutLogEntry(
      direction: dir,
      label: dir == 'IN' ? 'Entered Hostel' : 'Left Hostel',
      time: _nowTime(),
    );
    todayInOutNotifier.value = [entry, ...todayInOutNotifier.value];
  }
}
