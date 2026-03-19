import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../services/real_inhaler_service.dart';
import '../models/session.dart';

class HistoryScreen extends StatelessWidget {
  const HistoryScreen({super.key});

  // Format the session nicely
  String _format(Session s) {
    final date = "${s.timestamp.day}/${s.timestamp.month}/${s.timestamp.year}";
    final time = "${s.timestamp.hour}:${s.timestamp.minute.toString().padLeft(2, '0')}";

    return "$date  $time\n"
        "PIFR: ${s.pifr.toStringAsFixed(1)} L/min   |   "
        "Score: ${s.techniqueScore}";
  }

  @override
  Widget build(BuildContext context) {
    // We ONLY use RealInhalerService (BLE removed)
    final mock = Provider.of<RealInhalerService>(context);

    final sessions = mock.sessions;

    return Scaffold(
      appBar: AppBar(
        title: const Text("History"),
        centerTitle: true,
      ),

      body: sessions.isEmpty
          ? const Center(
              child: Text(
                "No sessions recorded yet.",
                style: TextStyle(fontSize: 18, color: Colors.grey),
              ),
            )
          : ListView.builder(
              padding: const EdgeInsets.all(14),
              itemCount: sessions.length,
              itemBuilder: (context, i) {
                final s = sessions[i];

                return Card(
                  elevation: 3,
                  margin: const EdgeInsets.symmetric(vertical: 8),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(14),
                  ),
                  child: ListTile(
                    contentPadding: const EdgeInsets.all(16),
                    title: Text(
                      _format(s),
                      style: const TextStyle(
                        fontSize: 16,
                        height: 1.4,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
                );
              },
            ),
    );
  }
}
