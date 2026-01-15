import 'package:firebase_database/firebase_database.dart';

class SessionWatchService {
  SessionWatchService._();
  static final instance = SessionWatchService._();

  DatabaseReference _refSession(String sessionId) =>
      FirebaseDatabase.instance.ref('sessions/$sessionId');

  Stream<DatabaseEvent> watchSession(String sessionId) {
    return _refSession(sessionId).onValue;
  }
}
