package com.example.hostel_360

import android.content.BroadcastReceiver
import android.content.Context
import android.content.Intent
import android.content.IntentFilter
import android.os.Build
import android.view.WindowManager
import io.flutter.embedding.android.FlutterActivity
import io.flutter.embedding.engine.FlutterEngine
import io.flutter.plugin.common.MethodChannel

class MainActivity : FlutterActivity() {
  private val channelName = "hostel_360/screen_security"
  private val verifyAction = "com.example.hostel_360.VERIFY_QR"
  private val startCounterAction = "com.example.hostel_360.START_COUNTER"
  private val endCounterAction = "com.example.hostel_360.END_COUNTER"
  private val laundryScheduleAction = "com.example.hostel_360.SET_LAUNDRY_SCHEDULE"
  private val laundryAcceptAction = "com.example.hostel_360.ACCEPT_LAUNDRY_REQUEST"
  private val laundryWashAction = "com.example.hostel_360.SET_LAUNDRY_WASH_STATUS"
  private val leaveStatusAction = "com.example.hostel_360.SET_LEAVE_STATUS"
  private val attendanceStageAction = "com.example.hostel_360.SET_ATTENDANCE_STAGE"
  private val attendanceInOutAction = "com.example.hostel_360.RECORD_HOSTEL_IN_OUT"
  private var channel: MethodChannel? = null

  private val adminReceiver = object : BroadcastReceiver() {
    override fun onReceive(context: Context?, intent: Intent?) {
      when (intent?.action) {
        verifyAction -> {
          val netId = intent.getStringExtra("netId") ?: "tu0001"
          runOnUiThread {
            channel?.invokeMethod("onAdminVerified", netId)
          }
        }
        startCounterAction -> {
          val item = intent.getStringExtra("item")
          runOnUiThread {
            channel?.invokeMethod("onStartCounterSession", item)
          }
        }
        endCounterAction -> {
          runOnUiThread {
            channel?.invokeMethod("onEndCounterSession", null)
          }
        }
        laundryScheduleAction -> {
          val payload = mapOf(
            "status" to (intent.getStringExtra("status") ?: ""),
            "takeDay" to (intent.getStringExtra("takeDay") ?: ""),
            "takeDate" to (intent.getStringExtra("takeDate") ?: ""),
            "returnDay" to (intent.getStringExtra("returnDay") ?: ""),
            "returnDate" to (intent.getStringExtra("returnDate") ?: "")
          )
          runOnUiThread {
            channel?.invokeMethod("onLaundrySchedule", payload)
          }
        }
        laundryAcceptAction -> {
          runOnUiThread {
            channel?.invokeMethod("onAcceptLaundryRequest", null)
          }
        }
        laundryWashAction -> {
          val washStatus = intent.getStringExtra("washStatus") ?: ""
          runOnUiThread {
            channel?.invokeMethod("onLaundryWashStatus", washStatus)
          }
        }
        leaveStatusAction -> {
          val payload = mapOf(
            "status" to (intent.getStringExtra("status") ?: ""),
            "note" to (intent.getStringExtra("note") ?: "")
          )
          runOnUiThread {
            channel?.invokeMethod("onLeaveStatus", payload)
          }
        }
        attendanceStageAction -> {
          val stage = intent.getStringExtra("stage") ?: ""
          runOnUiThread {
            channel?.invokeMethod("onAttendanceStage", stage)
          }
        }
        attendanceInOutAction -> {
          val dir = intent.getStringExtra("direction") ?: "IN"
          runOnUiThread {
            channel?.invokeMethod("onHostelInOut", dir)
          }
        }
      }
    }
  }

  override fun configureFlutterEngine(flutterEngine: FlutterEngine) {
    super.configureFlutterEngine(flutterEngine)
    val mc = MethodChannel(flutterEngine.dartExecutor.binaryMessenger, channelName)
    channel = mc
    mc.setMethodCallHandler { call, result ->
      when (call.method) {
        "enableSecure" -> {
          window.addFlags(WindowManager.LayoutParams.FLAG_SECURE)
          result.success(null)
        }
        "disableSecure" -> {
          window.clearFlags(WindowManager.LayoutParams.FLAG_SECURE)
          result.success(null)
        }
        else -> result.notImplemented()
      }
    }

    val filter = IntentFilter().apply {
      addAction(verifyAction)
      addAction(startCounterAction)
      addAction(endCounterAction)
      addAction(laundryScheduleAction)
      addAction(laundryAcceptAction)
      addAction(laundryWashAction)
      addAction(leaveStatusAction)
      addAction(attendanceStageAction)
      addAction(attendanceInOutAction)
    }
    if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.TIRAMISU) {
      registerReceiver(adminReceiver, filter, Context.RECEIVER_EXPORTED)
    } else {
      @Suppress("DEPRECATION")
      registerReceiver(adminReceiver, filter)
    }
  }

  override fun onDestroy() {
    try {
      unregisterReceiver(adminReceiver)
    } catch (_: Exception) {}
    channel = null
    super.onDestroy()
  }
}
