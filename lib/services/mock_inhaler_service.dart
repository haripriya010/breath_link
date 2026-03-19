import 'dart:async';
import 'dart:math';
import 'package:flutter/foundation.dart';
import '../models/session.dart';

class RealInhalerService extends ChangeNotifier {
  bool connected = false;

  double pifr = 0.0;         // Peak inspiratory flow
  double volume = 0.0;       // Liters
  int techniqueScore = 0;
  String feedback = "Not connected";

  List<double> waveform = [];
  final Random _rng = Random();

  final List<Session> sessions = [];

  Timer? _timer;

  // ---------------------------------------
  // CONNECT (Mock — generates random data)
  // ---------------------------------------
  void connect() {
    connected = true;
    feedback = "Connected (Mock Mode)";
    notifyListeners();

    _timer?.cancel();
    double t = 0;

    _timer = Timer.periodic(const Duration(milliseconds: 150), (_) {
      t += 0.15;

      // Fake smooth breathing waveform
      final inhale = sin(t).clamp(0, 1);
      pifr = 40 + inhale * 40 + _rng.nextDouble();
      volume += (pifr / 60) * 0.05;

      if (volume > 4) volume = 0;

      waveform.add(pifr);
      if (waveform.length > 120) waveform.removeAt(0);

      _calculateTechnique();
      notifyListeners();

      if (t > 3.14) t = 0;
    });
  }

  // ---------------------------------------
  // DISCONNECT
  // ---------------------------------------
  void disconnect() {
    connected = false;
    feedback = "Disconnected";
    pifr = 0;
    techniqueScore = 0;
    volume = 0;
    waveform.clear();

    _timer?.cancel();
    notifyListeners();
  }

  // ---------------------------------------
  // CALCULATE TECHNIQUE SCORE
  // ---------------------------------------
  void _calculateTechnique() {
    int score = 100;

    if (pifr < 30) {
      score -= 20;
      feedback = "Inhale stronger";
    } else if (pifr > 100) {
      score -= 20;
      feedback = "Too fast — slow down";
    } else {
      feedback = "Good inhalation!";
    }

    techniqueScore = score.clamp(0, 100);
  }

  // ---------------------------------------
  // Simulate save session
  // ---------------------------------------
  void simulateInhalation() {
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

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }
}
