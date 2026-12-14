import 'package:flutter/foundation.dart';
import 'package:hostel_360/services/session_service.dart';

/// Shared mess meal schedule and live token counter status used by both
/// `HomePage` and `MessPage` so their indicators stay in sync.
abstract final class MessSchedule {
  static const mealTimings = [
    (
      name: 'Breakfast',
      time: '7:30 – 9:30 AM',
      startMin: 7 * 60 + 30,
      endMin: 9 * 60 + 30,
    ),
    (
      name: 'Lunch',
      time: '12:15 – 2:15 PM',
      startMin: 12 * 60 + 15,
      endMin: 14 * 60 + 15,
    ),
    (
      name: 'Snacks',
      time: '4:45 – 5:45 PM',
      startMin: 16 * 60 + 45,
      endMin: 17 * 60 + 45,
    ),
    (
      name: 'Dinner',
      time: '7:30 – 9:30 PM',
      startMin: 19 * 60 + 30,
      endMin: 21 * 60 + 30,
    ),
  ];

  /// Override to force the token counter active across all screens.
  static const bool forceCounterOn = true;

  /// Temporary override to keep the token counter turned off everywhere.
  static const bool forceCounterOff = false;

  /// Live admin-controlled token counter session state.
  static final ValueNotifier<bool> counterActiveNotifier =
      ValueNotifier<bool>(!forceCounterOff && forceCounterOn);

  /// Item name typed by the admin for the current token counter session.
  static final ValueNotifier<String?> activeTokenItemNotifier =
      ValueNotifier<String?>(null);

  /// Starts (or restarts) a token counter session for the meal:
  /// clears previous QR generation/verification state while keeping app login.
  static Future<void> startCounterSession({String? tokenItem}) async {
    await SessionService.clearMessQrSession();
    final trimmed = tokenItem?.trim();
    if (trimmed != null && trimmed.isNotEmpty) {
      activeTokenItemNotifier.value = trimmed;
    }
    counterActiveNotifier.value = true;
  }

  /// Ends the current token counter session (marks counter Inactive) and
  /// resets the meal QR state so nothing remains active when closed.
  static Future<void> endCounterSession() async {
    counterActiveNotifier.value = false;
    activeTokenItemNotifier.value = null;
    await SessionService.clearMessQrSession();
  }

  /// Returns `true` when the mess token counter session is currently active.
  static bool isTokenCounterActive([DateTime? now]) {
    if (!counterActiveNotifier.value) return false;
    if (forceCounterOff) return false;
    if (forceCounterOn) return true;
    final dt = now ?? DateTime.now();
    final m = dt.hour * 60 + dt.minute;
    return mealTimings.any((w) => m >= w.startMin && m <= w.endMin);
  }

  /// Returns the currently active meal index, or `1` (Lunch) if outside windows.
  static int activeMealIndex([DateTime? now]) {
    final dt = now ?? DateTime.now();
    final m = dt.hour * 60 + dt.minute;
    for (int i = 0; i < mealTimings.length; i++) {
      final w = mealTimings[i];
      if (m >= w.startMin && m <= w.endMin) return i;
    }
    return 1;
  }
}
