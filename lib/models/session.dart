class Session {
  final DateTime timestamp;
  final double pifr; // Peak Inspiratory Flow Rate (L/min)
  final double volume; // Total inhaled volume (L)
  final int techniqueScore; // 0–100 score of inhalation technique

  Session({
    required this.timestamp,
    required this.pifr,
    required this.volume,
    required this.techniqueScore,
  });
}
