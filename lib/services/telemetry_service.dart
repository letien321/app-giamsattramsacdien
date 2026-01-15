import 'package:firebase_database/firebase_database.dart';
import 'package:flutter/foundation.dart';

import '../models/port_status.dart';
import '../models/pzem_reading.dart';
import '../models/station_env.dart'; // ✅ THÊM DÒNG NÀY

class TelemetryService {
  TelemetryService._();
  static final instance = TelemetryService._();

  final _db = FirebaseDatabase.instance.ref();

  // ✅ THÊM HÀM NÀY
  Stream<StationEnv> stationEnvStream(int stationId) {
    final ref = _db.child('stations/$stationId/env');
    debugPrint('🔍 Dart: observe env path=${ref.path}');
    return ref.onValue.map((ev) {
      final v = ev.snapshot.value;
      if (v is Map) return StationEnv.fromMap(v.cast<dynamic, dynamic>());
      return StationEnv.empty();
    });
  }

  Stream<PortStatus> portStatusStream(int stationId, String portKey) {
    final ref = _db.child('stations/$stationId/ports/$portKey/status');
    debugPrint('🔍 Dart: observe status path=${ref.path}');
    return ref.onValue.map((ev) {
      final v = ev.snapshot.value;
      if (v is Map) return PortStatus.fromMap(v.cast<dynamic, dynamic>());
      return PortStatus.empty();
    });
  }

  Stream<PzemReading> portPzemStream(int stationId, String portKey) {
    final ref = _db.child('stations/$stationId/ports/$portKey/pzem');
    debugPrint('🔍 Dart: observe pzem path=${ref.path}');
    return ref.onValue.map((ev) {
      final v = ev.snapshot.value;
      if (v is Map) return PzemReading.fromMap(v.cast<dynamic, dynamic>());
      return PzemReading.empty();
    });
  }
}
