import 'dart:async';

import 'package:flutter/services.dart';
import 'package:hostel_360/services/attendance_service.dart';
import 'package:hostel_360/services/laundry_service.dart';
import 'package:hostel_360/services/leave_service.dart';
import 'package:hostel_360/services/mess_schedule.dart';

/// Controls per-page screenshot and screen-recording protection via Android
/// `WindowManager.LayoutParams.FLAG_SECURE`, and relays realtime admin QR
/// verification & token-counter session events from the native channel.
abstract final class ScreenSecurity {
  static const MethodChannel _channel =
      MethodChannel('hostel_360/screen_security');

  static final StreamController<String> _verifiedController =
      StreamController<String>.broadcast();
  static final StreamController<void> _resetController =
      StreamController<void>.broadcast();
  static bool _listenerInitialized = false;

  static Stream<String> get onAdminVerified => _verifiedController.stream;
  static Stream<void> get onResetQrSession => _resetController.stream;

  static void initListener() {
    if (_listenerInitialized) return;
    _listenerInitialized = true;
    try {
      _channel.setMethodCallHandler((call) async {
        switch (call.method) {
          case 'onAdminVerified':
            final netId =
                (call.arguments as String?)?.toLowerCase() ?? 'tu0001';
            _verifiedController.add(netId);
          case 'onStartCounterSession':
          case 'onResetQrSession':
            final item = call.arguments as String?;
            await MessSchedule.startCounterSession(tokenItem: item);
            _resetController.add(null);
          case 'onEndCounterSession':
            await MessSchedule.endCounterSession();
            _resetController.add(null);
          case 'onLaundrySchedule':
            final map = (call.arguments as Map?)?.cast<String, dynamic>();
            if (map != null) {
              LaundryService.updateSchedule(
                status: map['status'] as String?,
                takeDay: map['takeDay'] as String?,
                takeDate: map['takeDate'] as String?,
                returnDay: map['returnDay'] as String?,
                returnDate: map['returnDate'] as String?,
              );
            }
          case 'onAcceptLaundryRequest':
            LaundryService.acceptRequest();
          case 'onLaundryWashStatus':
            final washStatus = call.arguments as String?;
            if (washStatus != null) {
              LaundryService.updateWashStatus(washStatus);
            }
          case 'onLeaveStatus':
            if (call.arguments is Map) {
              final map = (call.arguments as Map).cast<String, dynamic>();
              final status = map['status'] as String?;
              final note = map['note'] as String?;
              if (status != null && status.isNotEmpty) {
                LeaveService.adminUpdateStatus(status, note: note);
              }
            } else if (call.arguments is String) {
              final leaveStatus = call.arguments as String;
              if (leaveStatus.isNotEmpty) {
                LeaveService.adminUpdateStatus(leaveStatus);
              }
            }
          case 'onAttendanceStage':
            final stage = call.arguments as String?;
            if (stage != null && stage.isNotEmpty) {
              AttendanceService.setStage(stage);
            }
          case 'onHostelInOut':
            final dir = call.arguments as String?;
            if (dir != null && dir.isNotEmpty) {
              AttendanceService.recordInOut(dir);
            }
        }
      });
    } catch (_) {}
  }

  static Future<void> enable() async {
    try {
      await _channel.invokeMethod<void>('enableSecure');
    } on MissingPluginException {
      // Ignored on platforms/tests without native channel registration.
    } catch (_) {}
  }

  static Future<void> disable() async {
    try {
      await _channel.invokeMethod<void>('disableSecure');
    } on MissingPluginException {
      // Ignored on platforms/tests without native channel registration.
    } catch (_) {}
  }
}
