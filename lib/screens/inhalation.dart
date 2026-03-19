import 'dart:math';                         // 🔥 REQUIRED for max()
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../services/real_inhaler_service.dart';

class InhalationScreen extends StatelessWidget {
  const InhalationScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Consumer<RealInhalerService>(
      builder: (context, service, _) {
        return Scaffold(
          backgroundColor: const Color(0xFFF4F9F9),
          appBar: AppBar(
            backgroundColor: Colors.teal.shade50,
            elevation: 0,
            title: const Text("Live Inhalation"),
          ),

          body: SingleChildScrollView(
            padding: const EdgeInsets.all(18),
            child: Column(
              children: [

                // --------------------
                // PIFR CARD
                // --------------------
                Container(
                  padding: const EdgeInsets.all(18),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(18),
                    boxShadow: const [
                      BoxShadow(
                        color: Colors.black12,
                        blurRadius: 8,
                        offset: Offset(0, 4),
                      )
                    ],
                  ),
                  child: Column(
                    children: [
                      Text(
                        "${service.pifr.toStringAsFixed(1)} L/min",
                        style: const TextStyle(
                          fontSize: 32,
                          fontWeight: FontWeight.bold,
                          color: Colors.teal,
                        ),
                      ),
                      const SizedBox(height: 4),
                      const Text("Peak Inspiratory Flow"),
                    ],
                  ),
                ),

                const SizedBox(height: 25),

                // --------------------
                // GRAPH
                // --------------------
                Container(
                  padding: const EdgeInsets.all(12),
                  height: 220,
                  width: double.infinity,
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(18),
                    boxShadow: const [
                      BoxShadow(
                        color: Colors.black12,
                        blurRadius: 8,
                        offset: Offset(0, 4),
                      )
                    ],
                  ),
                  child: CustomPaint(
                    painter: _WavePainter(service.waveform),
                  ),
                ),

                const SizedBox(height: 25),

                // --------------------
                // TECHNIQUE SCORE
                // --------------------
                Container(
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    color: Colors.teal.shade50,
                    borderRadius: BorderRadius.circular(14),
                  ),
                  child: Column(
                    children: [
                      Text(
                        "${service.techniqueScore}/100",
                        style: const TextStyle(
                          fontSize: 28,
                          fontWeight: FontWeight.bold,
                          color: Colors.teal,
                        ),
                      ),
                      const SizedBox(height: 6),
                      const Text("Technique Score"),
                    ],
                  ),
                ),

                const SizedBox(height: 18),

                // --------------------
                // FEEDBACK
                // --------------------
                Container(
                  padding: const EdgeInsets.symmetric(
                      vertical: 14, horizontal: 18),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(14),
                    border: Border.all(color: Colors.teal.shade200),
                  ),
                  child: Text(
                    service.feedback,
                    textAlign: TextAlign.center,
                    style: const TextStyle(
                      fontSize: 17,
                      fontWeight: FontWeight.w600,
                      color: Colors.teal,
                    ),
                  ),
                ),

                const SizedBox(height: 25),

                // --------------------
                // SAVE SESSION BUTTON
                // --------------------
                ElevatedButton(
                  onPressed: () => service.saveSession(),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.teal,
                    padding: const EdgeInsets.symmetric(
                        horizontal: 50, vertical: 16),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(14),
                    ),
                  ),
                  child: const Text(
                    "Save Session",
                    style: TextStyle(fontSize: 18, color: Colors.white),
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }
}

// ===============================
// WAVE PAINTER
// ===============================
class _WavePainter extends CustomPainter {
  final List<double> values;
  _WavePainter(this.values);

  @override
  void paint(Canvas canvas, Size size) {
    if (values.isEmpty) {
      canvas.drawLine(
        Offset(0, size.height / 2),
        Offset(size.width, size.height / 2),
        Paint()
          ..color = Colors.grey.withOpacity(0.2)
          ..strokeWidth = 1,
      );
      return;
    }

    final paint = Paint()
      ..color = Colors.teal
      ..strokeWidth = 3
      ..style = PaintingStyle.stroke;

    final path = Path();

    double dx = values.length > 1
        ? size.width / (values.length - 1)
        : size.width;

    double maxVal = values.reduce(max);
    if (maxVal == 0) maxVal = 1;

    path.moveTo(0, size.height - (values[0] / maxVal) * size.height);

    for (int i = 1; i < values.length; i++) {
      double x = i * dx;
      double y = size.height - (values[i] / maxVal) * size.height;
      path.lineTo(x, y);
    }

    canvas.drawPath(path, paint);
  }

  @override
  bool shouldRepaint(covariant _WavePainter oldDelegate) => true;
}

