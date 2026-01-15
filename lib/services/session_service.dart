import 'package:firebase_database/firebase_database.dart';

class SessionService {
  SessionService._();
  static final instance = SessionService._();

  final _db = FirebaseDatabase.instance.ref();

  /// ✅ Tạo sessionId giống ESP: S{station}_{port}_{uid}_{millis}
  String _makeSessionId({
    required int stationId,
    required String portKey,
    required String userId,
  }) {
    final ts = DateTime.now().millisecondsSinceEpoch;
    return "S${stationId}_${portKey}_${userId}_$ts";
  }

  /// ✅ START phiên sạc (phục vụ UI / demo app)
  /// Lưu vào:
  /// - /sessions/{sid}
  /// - /stations/{stationId}/ports/{portKey}/status
  Future<String> startSession({
    required int stationId,
    required String portKey, // "A" | "B"
    required String userId,
    required String userName,
  }) async {
    final sid = _makeSessionId(
      stationId: stationId,
      portKey: portKey,
      userId: userId,
    );

    final now = ServerValue.timestamp;

    await _db.update({
      'sessions/$sid/stationId': stationId,
      'sessions/$sid/port': portKey, // giữ schema giống ESP (port)
      'sessions/$sid/userId': userId,
      'sessions/$sid/userName': userName,
      'sessions/$sid/startTs': now,
      'sessions/$sid/stopTs': 0,
      'sessions/$sid/energyKwh': 0.0,
      'sessions/$sid/costVnd': 0,
      'sessions/$sid/updatedTs': now,
      'sessions/$sid/reason': '',

      // status của port
      'stations/$stationId/ports/$portKey/status/isCharging': true,
      'stations/$stationId/ports/$portKey/status/sessionId': sid,
      'stations/$stationId/ports/$portKey/status/userId': userId,
      'stations/$stationId/ports/$portKey/status/startTs': now,
      'stations/$stationId/ports/$portKey/status/stopTs': 0,
      'stations/$stationId/ports/$portKey/status/fault': '',
      'stations/$stationId/ports/$portKey/status/ts': now,
    });

    return sid;
  }

  /// ✅ STOP phiên sạc
  /// Quan trọng: status vẫn giữ sessionId/userId để app đọc ra popup tính tiền.
  Future<void> stopSession({
    required int stationId,
    required String portKey,
    required String sessionId,
    required double energyKwh,
    required int costVnd,
    String reason = "stop_by_app",
  }) async {
    final now = ServerValue.timestamp;

    await _db.update({
      // update session
      'sessions/$sessionId/stopTs': now,
      'sessions/$sessionId/energyKwh': energyKwh,
      'sessions/$sessionId/costVnd': costVnd,
      'sessions/$sessionId/updatedTs': now,
      'sessions/$sessionId/reason': reason,

      // update port status
      'stations/$stationId/ports/$portKey/status/isCharging': false,
      'stations/$stationId/ports/$portKey/status/sessionId': sessionId,
      'stations/$stationId/ports/$portKey/status/stopTs': now,
      'stations/$stationId/ports/$portKey/status/ts': now,
    });
  }

  /// ✅ Lấy session để popup tính tiền
  Future<Map<String, dynamic>?> getSession(String sessionId) async {
    final snap = await _db.child('sessions/$sessionId').get();
    final v = snap.value;
    if (v is Map) {
      return v.cast<dynamic, dynamic>().map((k, v) => MapEntry('$k', v));
    }
    return null;
  }
}
