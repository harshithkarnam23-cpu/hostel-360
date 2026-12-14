#!/usr/bin/env bash
set -euo pipefail

PKG="com.example.hostel_360"
VERIFY_ACTION="com.example.hostel_360.VERIFY_QR"
START_ACTION="com.example.hostel_360.START_COUNTER"
END_ACTION="com.example.hostel_360.END_COUNTER"
LAUNDRY_ACTION="com.example.hostel_360.SET_LAUNDRY_SCHEDULE"
LAUNDRY_ACCEPT_ACTION="com.example.hostel_360.ACCEPT_LAUNDRY_REQUEST"
LAUNDRY_WASH_ACTION="com.example.hostel_360.SET_LAUNDRY_WASH_STATUS"
LEAVE_STATUS_ACTION="com.example.hostel_360.SET_LEAVE_STATUS"
ATT_STAGE_ACTION="com.example.hostel_360.SET_ATTENDANCE_STAGE"
ATT_INOUT_ACTION="com.example.hostel_360.RECORD_HOSTEL_IN_OUT"

# Quote each arg for Android's remote sh so values with spaces stay intact.
send_bcast() {
  local cmd="am broadcast -p $PKG -f 0x10000000"
  for arg in "$@"; do
    cmd+=" $(printf '%q' "$arg")"
  done
  adb shell "$cmd" >/dev/null
}

while true; do
  echo ""
  echo "=== Hostel 360 Admin Portal ==="
  echo "1) Verify tu0001 QR"
  echo "2) Start / Restart token counter session"
  echo "3) End token counter session"
  echo "4) Set Laundry schedule (take & return day/date)"
  echo "5) Accept tu0001 laundry delivery request"
  echo "6) Update Laundry wash status (Picked Up / Completed Washing / Returned)"
  echo "7) Review Leave request (Approve / Reject / Return with problem note)"
  echo "8) Set Attendance stage (Not Started / Open / Present / Absent)"
  echo "9) Record Hostel IN / OUT log entry"
  echo "0) Exit"
  read -rp "Select [1-9/0]: " choice
  case "$choice" in
    1)
      send_bcast -a "$VERIFY_ACTION" --es netId tu0001
      echo "Verified tu0001 QR in real time."
      ;;
    2)
      item_name=""
      while [[ -z "${item_name// }" ]]; do
        read -rp "Enter item name for this token (e.g. Chicken Curry): " item_name
      done
      send_bcast -a "$START_ACTION" --es item "$item_name"
      echo "Token counter started for: $item_name"
      ;;
    3)
      send_bcast -a "$END_ACTION"
      echo "Token counter session ended (Inactive)."
      ;;
    4)
      read -rp "Service status (e.g. Scheduled / Active / Delayed): " l_status
      read -rp "Expected pickup day (e.g. Wednesday): " take_day
      read -rp "Expected pickup date (e.g. Dec 10): " take_date
      read -rp "Expected return day (e.g. Friday): " ret_day
      read -rp "Expected return date (e.g. Dec 12): " ret_date
      send_bcast -a "$LAUNDRY_ACTION" \
        --es status "$l_status" \
        --es takeDay "$take_day" \
        --es takeDate "$take_date" \
        --es returnDay "$ret_day" \
        --es returnDate "$ret_date"
      echo "Laundry schedule updated."
      ;;
    5)
      send_bcast -a "$LAUNDRY_ACCEPT_ACTION"
      echo "Laundry delivery request accepted (Pending Pickup)."
      ;;
    6)
      echo "  a) Pending Pickup"
      echo "  b) Picked Up"
      echo "  c) Completed Washing"
      echo "  d) Returned"
      read -rp "Choose wash status [a/b/c/d]: " w_choice
      case "$w_choice" in
        a) w_status="Pending Pickup" ;;
        b) w_status="Picked Up" ;;
        c) w_status="Completed Washing" ;;
        d) w_status="Returned" ;;
        *) w_status="$w_choice" ;;
      esac
      send_bcast -a "$LAUNDRY_WASH_ACTION" --es washStatus "$w_status"
      echo "Laundry wash status updated to: $w_status"
      ;;
    7)
      echo "  a) Approve (move to Pass)"
      echo "  b) Reject (remove & move to History)"
      echo "  c) Return for changes (notify student with problem)"
      read -rp "Choose action [a/b/c]: " lv_choice
      case "$lv_choice" in
        a)
          send_bcast -a "$LEAVE_STATUS_ACTION" --es status "Approved"
          echo "Leave approved and moved to Pass."
          ;;
        b)
          send_bcast -a "$LEAVE_STATUS_ACTION" --es status "Rejected"
          echo "Leave rejected and moved to History."
          ;;
        c)
          read -rp "Enter problem / what student must change: " lv_note
          send_bcast -a "$LEAVE_STATUS_ACTION" --es status "Returned" --es note "$lv_note"
          echo "Leave returned to student with note: $lv_note"
          ;;
        *)
          echo "Invalid choice."
          ;;
      esac
      ;;
    8)
      echo "  a) Not Started (Closed)"
      echo "  b) Open (No Response)"
      echo "  c) Present (Green)"
      echo "  d) Absent (Red)"
      read -rp "Choose attendance stage [a/b/c/d]: " a_choice
      case "$a_choice" in
        a) a_stage="Not Started" ;;
        b) a_stage="Open" ;;
        c) a_stage="Present" ;;
        d) a_stage="Absent" ;;
        *) a_stage="$a_choice" ;;
      esac
      send_bcast -a "$ATT_STAGE_ACTION" --es stage "$a_stage"
      echo "Attendance stage set to: $a_stage"
      ;;
    9)
      read -rp "Direction [IN/OUT]: " io_dir
      send_bcast -a "$ATT_INOUT_ACTION" --es direction "$io_dir"
      echo "Recorded hostel $io_dir event."
      ;;
    0)
      exit 0
      ;;
    *)
      echo "Invalid choice."
      ;;
  esac
done
