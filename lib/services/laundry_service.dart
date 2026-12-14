import 'package:flutter/foundation.dart';

class LaundryScheduleState {
  const LaundryScheduleState({
    required this.hostelBlock,
    required this.status,
    required this.takeDay,
    required this.takeDate,
    required this.returnDay,
    required this.returnDate,
    required this.daysToReturn,
    required this.washStatus,
    this.stageTimestamps = const <String, DateTime>{},
  });

  final String hostelBlock;
  final String status;
  final String takeDay;
  final String takeDate;
  final String returnDay;
  final String returnDate;
  final int daysToReturn;
  final String washStatus;
  final Map<String, DateTime> stageTimestamps;
}

class LaundryHistoryEntry {
  const LaundryHistoryEntry({
    required this.bagNumber,
    required this.hostelBlock,
    required this.takeDay,
    required this.takeDate,
    required this.returnDay,
    required this.returnDate,
    required this.returnedAt,
    required this.shirts,
    required this.pants,
    required this.tshirts,
    required this.bedsheets,
    required this.others,
  });

  final String bagNumber;
  final String hostelBlock;
  final String takeDay;
  final String takeDate;
  final String returnDay;
  final String returnDate;
  final DateTime returnedAt;
  final int shirts;
  final int pants;
  final int tshirts;
  final int bedsheets;
  final int others;

  int get total => shirts + pants + tshirts + bedsheets + others;
}

class LaundryRequestState {
  const LaundryRequestState({
    this.ignored = false,
    this.submitted = false,
    this.accepted = false,
    this.shirts = 0,
    this.pants = 0,
    this.tshirts = 0,
    this.bedsheets = 0,
    this.others = 0,
  });

  final bool ignored;
  final bool submitted;
  final bool accepted;
  final int shirts;
  final int pants;
  final int tshirts;
  final int bedsheets;
  final int others;

  int get total => shirts + pants + tshirts + bedsheets + others;
}

abstract final class LaundryService {
  static const List<String> washStages = [
    'Pending Pickup',
    'Picked Up',
    'Completed Washing',
    'Returned',
  ];

  static final ValueNotifier<LaundryScheduleState> scheduleNotifier =
      ValueNotifier<LaundryScheduleState>(
    const LaundryScheduleState(
      hostelBlock: 'Paari Block',
      status: 'Scheduled',
      takeDay: 'Wednesday',
      takeDate: 'Dec 10',
      returnDay: 'Friday',
      returnDate: 'Dec 12',
      daysToReturn: 2,
      washStatus: 'Pending Pickup',
    ),
  );

  static final ValueNotifier<LaundryRequestState> requestNotifier =
      ValueNotifier<LaundryRequestState>(const LaundryRequestState());

  static final ValueNotifier<List<LaundryHistoryEntry>> historyNotifier =
      ValueNotifier<List<LaundryHistoryEntry>>(<LaundryHistoryEntry>[]);

  static bool _archivedCurrentWash = false;

  static void updateSchedule({
    String? status,
    String? takeDay,
    String? takeDate,
    String? returnDay,
    String? returnDate,
    int? daysToReturn,
  }) {
    final prev = scheduleNotifier.value;
    scheduleNotifier.value = LaundryScheduleState(
      hostelBlock: prev.hostelBlock,
      status: (status != null && status.trim().isNotEmpty)
          ? status.trim()
          : prev.status,
      takeDay: (takeDay != null && takeDay.trim().isNotEmpty)
          ? takeDay.trim()
          : prev.takeDay,
      takeDate: (takeDate != null && takeDate.trim().isNotEmpty)
          ? takeDate.trim()
          : prev.takeDate,
      returnDay: (returnDay != null && returnDay.trim().isNotEmpty)
          ? returnDay.trim()
          : prev.returnDay,
      returnDate: (returnDate != null && returnDate.trim().isNotEmpty)
          ? returnDate.trim()
          : prev.returnDate,
      daysToReturn: daysToReturn ?? prev.daysToReturn,
      washStatus: prev.washStatus,
      stageTimestamps: prev.stageTimestamps,
    );
  }

  static String canonicalStage(String raw) {
    final norm = raw.trim().toLowerCase();
    for (final s in washStages) {
      if (s.toLowerCase() == norm) return s;
    }
    if (norm.contains('return')) return 'Returned';
    if (norm.contains('complet') || norm.contains('wash')) {
      return 'Completed Washing';
    }
    if (norm.contains('picked')) return 'Picked Up';
    if (norm.contains('pend')) return 'Pending Pickup';
    return raw.trim();
  }

  static void updateWashStatus(String washStatus) {
    final trimmed = washStatus.trim();
    if (trimmed.isEmpty) return;
    final canonical = canonicalStage(trimmed);
    final prev = scheduleNotifier.value;
    final nextTimestamps = Map<String, DateTime>.from(prev.stageTimestamps);
    final now = DateTime.now();
    if (washStages.contains(canonical)) {
      nextTimestamps[canonical] = now;
    }
    scheduleNotifier.value = LaundryScheduleState(
      hostelBlock: prev.hostelBlock,
      status: prev.status,
      takeDay: prev.takeDay,
      takeDate: prev.takeDate,
      returnDay: prev.returnDay,
      returnDate: prev.returnDate,
      daysToReturn: prev.daysToReturn,
      washStatus: canonical,
      stageTimestamps: nextTimestamps,
    );
    final req = requestNotifier.value;
    if (req.submitted &&
        !req.accepted &&
        trimmed.toLowerCase() != 'waiting for approval') {
      requestNotifier.value = LaundryRequestState(
        ignored: false,
        submitted: true,
        accepted: true,
        shirts: req.shirts,
        pants: req.pants,
        tshirts: req.tshirts,
        bedsheets: req.bedsheets,
        others: req.others,
      );
    }
    if (canonical == 'Returned' && req.submitted && !_archivedCurrentWash) {
      _archivedCurrentWash = true;
      historyNotifier.value = [
        LaundryHistoryEntry(
          bagNumber: 'LB-204',
          hostelBlock: prev.hostelBlock,
          takeDay: prev.takeDay,
          takeDate: prev.takeDate,
          returnDay: prev.returnDay,
          returnDate: prev.returnDate,
          returnedAt: now,
          shirts: req.shirts,
          pants: req.pants,
          tshirts: req.tshirts,
          bedsheets: req.bedsheets,
          others: req.others,
        ),
        ...historyNotifier.value,
      ];
      resetRequest();
    }
  }

  static void setIgnored(bool ignored) {
    requestNotifier.value = LaundryRequestState(
      ignored: ignored,
      submitted: false,
    );
  }

  static void submitRequest({
    required int shirts,
    required int pants,
    required int tshirts,
    required int bedsheets,
    required int others,
  }) {
    _archivedCurrentWash = false;
    requestNotifier.value = LaundryRequestState(
      ignored: false,
      submitted: true,
      accepted: false,
      shirts: shirts,
      pants: pants,
      tshirts: tshirts,
      bedsheets: bedsheets,
      others: others,
    );
    updateWashStatus('Waiting for Approval');
  }

  static void acceptRequest() {
    final prev = requestNotifier.value;
    if (!prev.submitted) return;
    requestNotifier.value = LaundryRequestState(
      ignored: false,
      submitted: true,
      accepted: true,
      shirts: prev.shirts,
      pants: prev.pants,
      tshirts: prev.tshirts,
      bedsheets: prev.bedsheets,
      others: prev.others,
    );
    updateWashStatus('Pending Pickup');
  }

  static void resetRequest() {
    _archivedCurrentWash = false;
    requestNotifier.value = const LaundryRequestState();
    final prev = scheduleNotifier.value;
    scheduleNotifier.value = LaundryScheduleState(
      hostelBlock: prev.hostelBlock,
      status: prev.status,
      takeDay: prev.takeDay,
      takeDate: prev.takeDate,
      returnDay: prev.returnDay,
      returnDate: prev.returnDate,
      daysToReturn: prev.daysToReturn,
      washStatus: 'Pending Pickup',
      stageTimestamps: const <String, DateTime>{},
    );
  }
}
