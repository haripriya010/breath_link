// lib/services/real_inhaler_service.dart
// BLE service with clean connection handling, local notifications & RSSI monitoring.

import 'dart:async';
import 'dart:math';
import 'package:flutter/foundation.dart';
import '../models/session.dart';
import 'package:flutter_blue_plus/flutter_blue_plus.dart';
import 'dart:convert';
import 'package:permission_handler/permission_handler.dart';
import 'notification_service.dart';

class RealInhalerService extends ChangeNotifier {
  // ── Live variables ──────────────────────────────────────────────────────────
  double pifr = 0.0;
  double volume = 0.0;
  int techniqueScore = 0;
  String feedback = "Waiting for inhalation...";
  List<double> waveform = [];
  int rssi = 0; // dBm — updated by RSSI monitor

  // ── BLE state ────────────────────────────────────────────────────────────────
  BluetoothDevice? device;
  BluetoothCharacteristic? characteristic;
  bool connected = false;

  static const Guid _serviceUuid =
      Guid("12345678-1234-1234-1234-123456789abc");
  static const Guid _characteristicUuid =
      Guid("abcd1234-5678-1234-5678-abcdef123456");

  // ── Session history ──────────────────────────────────────────────────────────
  final List<Session> sessions = [];

  // ── Internal timers / subscriptions ─────────────────────────────────────────
  Timer? _rssiTimer;
  StreamSubscription<BluetoothConnectionState>? _connectionSub;
  StreamSubscription<List<int>>? _valueSub;
  bool _farAlertSent = false;    // rate-limit RSSI warnings
  bool _critAlertSent = false;

  final Random _rng = Random();

  // ---------------------------------------------------------------------------
  // CONNECT
  // ---------------------------------------------------------------------------
  Future<void> connectToDevice() async {
    // Request permissions
    await Permission.bluetoothScan.request();
    await Permission.bluetoothConnect.request();
    await Permission.location.request();

    debugPrint('[BLE] Starting scan for "BreathLink"...');
    await FlutterBluePlus.startScan(timeout: const Duration(seconds: 10));

    FlutterBluePlus.scanResults.listen((results) async {
      for (ScanResult r in results) {
        if (r.device.platformName == "BreathLink" ||
            r.device.name == "BreathLink") {
          device = r.device;
          await FlutterBluePlus.stopScan();

          try {
            await device!.connect(autoConnect: false);
          } catch (e) {
            debugPrint('[BLE] Connect error: $e');
            return;
          }

          // ── Single clean connection state listener ──────────────────────────
          _connectionSub?.cancel();
          _connectionSub =
              device!.connectionState.listen((state) async {
            if (state == BluetoothConnectionState.connected) {
              connected = true;
              feedback = "Device connected ✅";
              _resetRssiAlerts();
              _startRssiMonitoring();
              notifyListeners();
            } else if (state == BluetoothConnectionState.disconnected) {
              connected = false;
              feedback = "You forgot your inhaler ⚠️";
              _stopRssiMonitoring();
              // Fire the local notification
              await NotificationService.instance.showDisconnectAlert();
              notifyListeners();
            }
          });

          // ── Discover services & subscribe to characteristic ─────────────────
          await _discoverCharacteristic();
          break;
        }
      }
    });
  }

  // ---------------------------------------------------------------------------
  // DISCOVER CHARACTERISTIC
  // ---------------------------------------------------------------------------
  Future<void> _discoverCharacteristic() async {
    if (device == null) return;
    final services = await device!.discoverServices();

    for (var service in services) {
      if (service.uuid == _serviceUuid) {
        for (var c in service.characteristics) {
          if (c.uuid == _characteristicUuid) {
            characteristic = c;
            await c.setNotifyValue(true);

            _valueSub?.cancel();
            _valueSub = c.onValueReceived.listen((value) {
              final data = utf8.decode(value);
              final parts = data.split(",");

              pifr = double.tryParse(parts[0]) ?? 0;
              volume += (pifr / 60.0) * 0.05;
              _appendWaveformSample(pifr);
              _computeTechnique();
              notifyListeners();
            });

            connected = true;
            notifyListeners();
            debugPrint('[BLE] Subscribed to characteristic.');
            return;
          }
        }
      }
    }
    debugPrint('[BLE] Characteristic not found.');
  }

  // ---------------------------------------------------------------------------
  // DISCONNECT
  // ---------------------------------------------------------------------------
  Future<void> disconnect() async {
    _stopRssiMonitoring();
    _connectionSub?.cancel();
    _valueSub?.cancel();
    await device?.disconnect();
    connected = false;
    feedback = "Disconnected";
    notifyListeners();
  }

  // ---------------------------------------------------------------------------
  // RSSI MONITORING  (polls every 5 s while connected)
  // ---------------------------------------------------------------------------
  void _startRssiMonitoring() {
    _rssiTimer?.cancel();
    _rssiTimer = Timer.periodic(const Duration(seconds: 5), (_) async {
      if (device == null || !connected) return;
      try {
        rssi = await device!.readRssi();
        debugPrint('[BLE] RSSI = $rssi dBm');
        notifyListeners();

        if (rssi < -85 && !_critAlertSent) {
          _critAlertSent = true;
          await NotificationService.instance.showCriticalRssiAlert();
        } else if (rssi < -75 && !_farAlertSent) {
          _farAlertSent = true;
          await NotificationService.instance.showFarAwayAlert();
        } else if (rssi >= -75) {
          // Back in range — reset so we can alert again if they wander
          _resetRssiAlerts();
        }
      } catch (e) {
        debugPrint('[BLE] RSSI read error: $e');
      }
    });
  }

  void _stopRssiMonitoring() {
    _rssiTimer?.cancel();
    _rssiTimer = null;
    rssi = 0;
  }

  void _resetRssiAlerts() {
    _farAlertSent = false;
    _critAlertSent = false;
  }

  // ---------------------------------------------------------------------------
  // WAVEFORM
  // ---------------------------------------------------------------------------
  void _appendWaveformSample(double v) {
    if (waveform.length > 120) waveform.removeAt(0);
    waveform.add(v);
  }

  // ---------------------------------------------------------------------------
  // TECHNIQUE ANALYSIS
  // ---------------------------------------------------------------------------
  void _computeTechnique() {
    int score = 100;

    if (pifr < 30) {
      score -= 30;
      feedback = "Too slow — inhale stronger 💨";
    } else if (pifr > 100) {
      score -= 30;
      feedback = "Too fast — slow down ⚠️";
    } else if (pifr > 80) {
      score -= 10;
      feedback = "Slightly fast — ease up a little";
    } else if (pifr < 60) {
      score -= 10;
      feedback = "Slightly weak — breathe a bit harder";
    } else {
      feedback = "Great inhalation! 🎯";
    }

    if (volume > 3.0) {
      score -= 10;
      feedback = "Volume too high — stop sooner";
    }

    score -= _rng.nextInt(3); // small natural variance
    techniqueScore = score.clamp(0, 100);
  }

  // ---------------------------------------------------------------------------
  // SAVE SESSION
  // ---------------------------------------------------------------------------
  void saveSession() {
    sessions.insert(
      0,
      Session(
        timestamp: DateTime.now(),
        pifr: pifr,
        volume: volume,
        techniqueScore: techniqueScore,
      ),
    );
    notifyListeners();
  }

  // ---------------------------------------------------------------------------
  // DISPOSE
  // ---------------------------------------------------------------------------
  @override
  void dispose() {
    _stopRssiMonitoring();
    _connectionSub?.cancel();
    _valueSub?.cancel();
    super.dispose();
  }
}
