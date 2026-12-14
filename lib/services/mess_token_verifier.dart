import 'dart:convert';

/// Generates and verifies 30-second rotating Hostel 360 mess QR payloads.
///
/// Only the latest active QR code within its 30-second `[issuedAt, expiresAt]`
/// window is valid; any older or expired QR code is rejected.
abstract final class MessTokenVerifier {
  static const Duration tokenValidity = Duration(seconds: 30);
  static const String _secretSalt = 'H360_SRM_MESS_2026';

  static final Map<String, int> _latestEpochByKey = <String, int>{};

  static String buildSignedPayload({
    required String netId,
    required String name,
    required String regNo,
    required String hostel,
    required String room,
    required String mess,
    required String day,
    required String meal,
    required String time,
    required int epoch,
    DateTime? issuedAt,
  }) {
    final now = (issuedAt ?? DateTime.now()).toUtc();
    final expires = now.add(tokenValidity);
    final normalizedNetId = netId.toLowerCase();
    final key = '$normalizedNetId-$day-$meal';

    final prevLatest = _latestEpochByKey[key] ?? 0;
    if (epoch > prevLatest) {
      _latestEpochByKey[key] = epoch;
    }

    final issuedIso = now.toIso8601String();
    final expiresIso = expires.toIso8601String();
    final sig = _sign(
      netId: normalizedNetId,
      name: name,
      regNo: regNo,
      hostel: hostel,
      room: room,
      mess: mess,
      day: day,
      meal: meal,
      epoch: epoch,
      issuedAt: issuedIso,
      expiresAt: expiresIso,
    );

    return jsonEncode({
      'app': 'Hostel 360',
      'netId': normalizedNetId,
      'name': name,
      'regNo': regNo,
      'hostel': hostel,
      'room': room,
      'mess': mess,
      'day': day,
      'meal': meal,
      'time': time,
      'epoch': epoch,
      'validForSeconds': tokenValidity.inSeconds,
      'issuedAt': issuedIso,
      'expiresAt': expiresIso,
      'sig': sig,
    });
  }

  /// Verifies [rawJson] against signature, latest epoch, and 30s expiry.
  static ({bool valid, String reason}) verify(
    String rawJson, {
    DateTime? now,
    bool checkLatestEpoch = true,
  }) {
    try {
      final decoded = jsonDecode(rawJson);
      if (decoded is! Map<String, dynamic>) {
        return (valid: false, reason: 'Invalid payload');
      }

      final netId = decoded['netId'] as String?;
      final name = decoded['name'] as String?;
      final regNo = decoded['regNo'] as String?;
      final hostel = decoded['hostel'] as String?;
      final room = decoded['room'] as String?;
      final mess = decoded['mess'] as String?;
      final day = decoded['day'] as String?;
      final meal = decoded['meal'] as String?;
      final epoch = decoded['epoch'] as int?;
      final issuedStr = decoded['issuedAt'] as String?;
      final expiresStr = decoded['expiresAt'] as String?;
      final sig = decoded['sig'] as String?;

      if (netId == null ||
          name == null ||
          regNo == null ||
          hostel == null ||
          room == null ||
          mess == null ||
          day == null ||
          meal == null ||
          epoch == null ||
          issuedStr == null ||
          expiresStr == null ||
          sig == null) {
        return (valid: false, reason: 'Missing token fields');
      }

      final expectedSig = _sign(
        netId: netId,
        name: name,
        regNo: regNo,
        hostel: hostel,
        room: room,
        mess: mess,
        day: day,
        meal: meal,
        epoch: epoch,
        issuedAt: issuedStr,
        expiresAt: expiresStr,
      );
      if (sig != expectedSig) {
        return (valid: false, reason: 'Invalid signature');
      }

      final issuedAt = DateTime.parse(issuedStr).toUtc();
      final expiresAt = DateTime.parse(expiresStr).toUtc();
      final checkTime = (now ?? DateTime.now()).toUtc();

      if (checkTime.isBefore(issuedAt) || checkTime.isAfter(expiresAt)) {
        return (valid: false, reason: 'QR code expired (30s window elapsed)');
      }

      if (checkLatestEpoch) {
        final key = '$netId-$day-$meal';
        final latest = _latestEpochByKey[key];
        if (latest != null && epoch < latest) {
          return (valid: false, reason: 'Superseded by newer QR code');
        }
      }

      return (valid: true, reason: 'Valid');
    } catch (_) {
      return (valid: false, reason: 'Malformed QR payload');
    }
  }

  static void resetTrackingForTest() {
    _latestEpochByKey.clear();
  }

  static String _sign({
    required String netId,
    required String name,
    required String regNo,
    required String hostel,
    required String room,
    required String mess,
    required String day,
    required String meal,
    required int epoch,
    required String issuedAt,
    required String expiresAt,
  }) {
    final input =
        '$_secretSalt|$netId|$name|$regNo|$hostel|$room|$mess|$day|$meal|$epoch|$issuedAt|$expiresAt';
    int hash = 0x811c9dc5;
    for (final codeUnit in input.codeUnits) {
      hash ^= codeUnit;
      hash = (hash * 0x01000193) & 0xFFFFFFFF;
    }
    return hash.toRadixString(16).padLeft(8, '0');
  }
}
