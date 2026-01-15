import 'package:firebase_database/firebase_database.dart';

class CommandService {
  CommandService._();
  static final instance = CommandService._();

  final _db = FirebaseDatabase.instance.ref();

  Future<void> requestStop({
    required int stationId,
    required String portKey, // "A" | "B"
    required String sessionId,
  }) async {
    final cmdRef = _db.child('stations/$stationId/ports/$portKey/cmd');

    await cmdRef.set({
      'action': 'stop',
      'sessionId': sessionId,
      'by': 'app',
      'ts': ServerValue.timestamp,
    });
  }
}
