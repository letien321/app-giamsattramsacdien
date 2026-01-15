import 'dart:async';
import 'package:flutter/material.dart';
import 'services/session_service.dart';

// Firebase
import 'package:firebase_core/firebase_core.dart';
import 'firebase_options.dart';
import 'package:firebase_auth/firebase_auth.dart';

import 'models/charging_data.dart';

import 'screens/login_screen.dart';
import 'screens/home_screen.dart';
import 'screens/charging_screen.dart';
import 'screens/history_screen.dart';
import 'screens/account_screen.dart';
import 'screens/station_detail_screen.dart';

import 'widgets/customer_tab_bar.dart';
import 'services/wallet_service.dart';

import 'services/command_service.dart';

// ✅ thêm watch status để bắt RFID stop
import 'services/telemetry_service.dart';
import 'models/port_status.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  await Firebase.initializeApp(
    options: DefaultFirebaseOptions.currentPlatform,
  );

  await FirebaseAuth.instance.signInAnonymously();
  print("AUTH UID = ${FirebaseAuth.instance.currentUser?.uid}");

  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'Doan2 Energy Meter',
      theme: ThemeData(useMaterial3: true),
      home: const AppRoot(),
    );
  }
}

class AppRoot extends StatefulWidget {
  const AppRoot({super.key});

  @override
  State<AppRoot> createState() => _AppRootState();
}

class _AppRootState extends State<AppRoot> {
  bool isLoggedIn = false;
  String activeTab = "home";
  bool isCharging = false;

  // ✅ lưu UID đăng nhập
  String currentUserId = "123123";

  int? viewingStationId;
  final int electricityPrice = 4500;
  Timer? _timer;

  ChargingData chargingData = ChargingData.initial();

  // ===================== GLOBAL WATCH (RFID STOP POPUP) =====================
  final List<StreamSubscription<PortStatus>> _statusSubs = [];
  final Map<String, bool> _prevCharging = {};            // key = "station-port"
  final Map<String, String?> _lastSidWhenCharging = {};  // key = "station-port"
  final Set<String> _shownSessions = {};                 // chặn show lại
  bool _showingPaymentDialog = false;
  final Set<String> _shownStopMarkers = {}; // "$sid@$stopTs"
  // ✅ suppress popup theo cổng (khi app chủ động stop)
  final Map<String, int> _suppressKeyUntilMs = {}; // key="station-port" -> epoch ms

  String _normSid(String? s) {
    final t = (s ?? "").trim();
    return t.isEmpty ? "" : t;
  }
  @override
  void initState() {
    super.initState();
    _startGlobalStatusWatch();
  }

  @override
  void dispose() {
    _timer?.cancel();
    for (final s in _statusSubs) {
      s.cancel();
    }
    super.dispose();
  }

  void _startGlobalStatusWatch() {
    // ✅ bạn có 2 trạm, mỗi trạm A/B
    const stations = [1, 2];
    const ports = ["A", "B"];

    for (final stId in stations) {
      for (final portKey in ports) {
        final sub = TelemetryService.instance
            .portStatusStream(stId, portKey)
            .listen((st) => _handlePortStatus(stId, portKey, st));
        _statusSubs.add(sub);
      }
    }
  }

  void _handlePortStatus(int stationId, String portKey, PortStatus st) {
    final key = "$stationId-$portKey";

    final nowCharging = st.isCharging;
    final nowSid = _normSid(st.sessionId);
    final nowMs = DateTime.now().millisecondsSinceEpoch;

    // đang sạc -> nhớ sessionId
    if (nowCharging) {
      _prevCharging[key] = true;
      if (nowSid.isNotEmpty) _lastSidWhenCharging[key] = nowSid;
      return;
    }

    // ✅ nếu app vừa bấm stop thì suppress watcher trong vài giây
    final supUntil = _suppressKeyUntilMs[key] ?? 0;
    if (nowMs < supUntil) {
      _prevCharging[key] = false;
      return;
    }

    // vừa dừng: true -> false
    // vừa dừng: true -> false
    final wasCharging = _prevCharging[key] ?? false;
    if (wasCharging && !nowCharging) {
      final stopTs = st.stopTs ?? 0;

      final sid = _normSid(
        nowSid.isNotEmpty ? nowSid : _lastSidWhenCharging[key],
      );

      if (sid.isEmpty) {
        _prevCharging[key] = false;
        return;
      }

      // đợi tới khi stopTs > 0 mới tính là stop thật
      if (stopTs <= 0) return;

      final marker = "$sid@$stopTs";

      // ✅ CHẶN CỨNG: 1 sessionId chỉ popup 1 lần, dù stopTs có đổi
      if (_shownSessions.contains(sid)) {
        _prevCharging[key] = false;
        return;
      }

      // (tuỳ chọn) vẫn giữ marker để chống spam do stopTs lặp
      if (_shownStopMarkers.contains(marker)) {
        _prevCharging[key] = false;
        return;
      }

      // ✅ đánh dấu NGAY để tránh race (event tới dồn dập)
      _shownSessions.add(sid);
      _shownStopMarkers.add(marker);
      _prevCharging[key] = false;

      // nếu đang mở dialog thì thôi (vì session đã được đánh dấu rồi)
      if (_showingPaymentDialog) return;

      _showingPaymentDialog = true;
      WidgetsBinding.instance.addPostFrameCallback((_) async {
        try {
          await _showPaymentDialog(
            sessionId: sid,
            fallbackUserId:
            (st.userId ?? "").trim().isEmpty ? null : st.userId!.trim(),
          );
        } finally {
          _showingPaymentDialog = false;
        }
      });
    }
  }

  Future<void> _showPaymentDialog({
    required String sessionId,
    String? fallbackUserId,
  }) async {
    // stop xong cost/energy đôi khi cập nhật trễ -> retry
    Map<String, dynamic>? sess;
    for (int t = 0; t < 6; t++) {
      sess = await SessionService.instance.getSession(sessionId);
      final cost = _toInt(sess?['costVnd']);
      final energy = _toDouble(sess?['energyKwh']);
      if (cost > 0 || energy > 0) break;
      await Future.delayed(const Duration(milliseconds: 350));
    }

    if (!mounted) return;

    final cost = _toInt(sess?['costVnd']);
    final energy = _toDouble(sess?['energyKwh']);
    final reason = (sess?['reason'] ?? '').toString();

    final sessUserIdRaw = (sess?['userId'] ?? '').toString().trim(); // UID RFID để HIỂN THỊ
    final payUserId = "123123"; // ✅ LUÔN TRỪ VÍ CỦA UID ĐĂNG NHẬP

    await showDialog(
      context: context,
      barrierDismissible: false,
      builder: (ctx) {
        bool paying = false;

        return StatefulBuilder(
          builder: (ctx, setD) => AlertDialog(
            title: const Text("Kết thúc phiên sạc"),
            content: Text(
              "Phiên: $sessionId\n"
                  "UID ví bị trừ: $payUserId\n"
                  "UID RFID (tham khảo): ${sessUserIdRaw.isEmpty ? (fallbackUserId ?? "--") : sessUserIdRaw}\n"
                  "Điện năng: ${energy.toStringAsFixed(3)} kWh\n"
                  "Tổng tiền: $cost đ"
                  "${reason.isNotEmpty ? "\nLý do: $reason" : ""}",
            ),
            actions: [
              TextButton(
                onPressed: paying ? null : () => Navigator.pop(ctx),
                child: const Text("Đóng"),
              ),
              ElevatedButton(
                onPressed: paying
                    ? null
                    : () async {
                  setD(() => paying = true);
                  final ok = await _paySessionAndToast(
                    userId: payUserId,
                    sessionId: sessionId,
                    cost: cost,
                  );
                  if (ctx.mounted) {
                    setD(() => paying = false);
                    if (ok) Navigator.pop(ctx); // ✅ chỉ đóng khi OK
                  }
                },
                child: Text(paying ? "Đang thanh toán..." : "Thanh toán"),
              ),
            ],
          ),
        );
      },
    );
  }

  Future<bool> _paySessionAndToast({
    required String userId,
    required String sessionId,
    required int cost,
  }) async {
    try {
      await WalletService.instance.paySession(
        userId: userId,
        sessionId: sessionId,
        cost: cost,
      );
      if (!mounted) return false;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("Đã thanh toán!")),
      );
      return true;
    } catch (e) {
      if (!mounted) return false;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text("$e")),
      );
      return false;
    }
  }

  int _toInt(dynamic v) => (v is num) ? v.toInt() : int.tryParse('$v') ?? 0;
  double _toDouble(dynamic v) => (v is num) ? v.toDouble() : double.tryParse('$v') ?? 0.0;

  // ===================== APP UI (giữ logic cũ) =====================

  void _openStation(int stationId) {
    setState(() => viewingStationId = stationId);
  }

  void _closeStation() {
    setState(() => viewingStationId = null);
  }

  Future<void> _startChargingAt(int stationId, String portKey) async {
    if (isCharging) return;

    // demo userId (sau này bạn thay bằng auth)
    final userId = currentUserId;
    const userName = "Nguyễn Văn A";

    final sessionId = await SessionService.instance.startSession(
      stationId: stationId,
      portKey: portKey,
      userId: userId,
      userName: userName,
    );

    setState(() {
      isCharging = true;
      activeTab = "charging";
      chargingData = chargingData.copyWith(
        stationId: stationId,
        portKey: portKey,
        startTime: DateTime.now(),
        duration: Duration.zero,
        batteryPercent: 10,
        energyKwh: 0.0,
        currentCostVnd: 0,
        powerW: 0,
        estimatedTimeLeft: "-- phút",
        sessionId: sessionId,
      );
    });

    _timer?.cancel();
    _timer = Timer.periodic(const Duration(seconds: 3), (_) {
      if (!mounted) return;
      setState(() {
        final nextPercent = (chargingData.batteryPercent + 1).clamp(0, 100);
        final nextEnergy = chargingData.energyKwh + 0.1;
        final nextCost = (nextEnergy * electricityPrice).round();
        final nextDuration = DateTime.now().difference(chargingData.startTime);
        final est = nextPercent >= 100 ? "0 phút" : "${(100 - nextPercent)} phút";

        chargingData = chargingData.copyWith(
          batteryPercent: nextPercent,
          energyKwh: nextEnergy,
          currentCostVnd: nextCost,
          duration: nextDuration,
          estimatedTimeLeft: est,
        );
      });
    });
  }

  Future<void> _stopCharging() async {
    _timer?.cancel();

    // lấy sid ưu tiên từ portStatus watcher (đúng sid của ESP)
    final key = "${chargingData.stationId}-${chargingData.portKey}";
    final sid = _normSid(_lastSidWhenCharging[key] ?? chargingData.sessionId);

    if (sid.isEmpty) return;

    // ✅ CHỈ gửi lệnh DỪNG xuống trạm (ESP sẽ tự ghi stopTs/energy/cost/status)
    try {
      await CommandService.instance.requestStop(
        stationId: chargingData.stationId,
        portKey: chargingData.portKey,
        sessionId: sid,
      );
    } catch (_) {}

    if (!mounted) return;
    setState(() {
      isCharging = false;
      activeTab = "home";
      chargingData = ChargingData.initial();
    });
  }

  void _logout() {
    _timer?.cancel();
    setState(() {
      isLoggedIn = false;
      isCharging = false;
      activeTab = "home";
      viewingStationId = null;
      chargingData = ChargingData.initial();
      currentUserId = "guest1";
    });
  }

  @override
  Widget build(BuildContext context) {
    if (!isLoggedIn) {
      return LoginScreen(
        onLogin: (uid) {
          setState(() {
            isLoggedIn = true;
            currentUserId = uid; // ✅ lưu UID đăng nhập
          });
        },
      );
    }

    if (viewingStationId != null) {
      return Scaffold(
        body: StationDetailScreen(
          stationId: viewingStationId!,
          onBack: _closeStation,
        ),
        bottomNavigationBar: CustomerTabBar(
          activeTab: activeTab,
          onTabChange: (t) => setState(() => activeTab = t),
          isCharging: isCharging,
        ),
      );
    }

    Widget content;
    switch (activeTab) {
      case "home":
        content = HomeScreen(
          isCharging: isCharging,
          chargingData: isCharging ? chargingData : null,
          onOpenStation: _openStation,
        );
        break;
      case "charging":
        content = ChargingScreen(
          chargingData: chargingData,
          onStopCharging: _stopCharging,
        );
        break;
      case "history":
        content = const HistoryScreen();
        break;
      case "account":
      // ✅ dùng UID đăng nhập
        content = AccountScreen(onLogout: _logout, userId: currentUserId);
        break;
      default:
        content = const SizedBox.shrink();
    }

    return Scaffold(
      body: content,
      bottomNavigationBar: CustomerTabBar(
        activeTab: activeTab,
        onTabChange: (t) => setState(() => activeTab = t),
        isCharging: isCharging,
      ),
    );
  }
}
