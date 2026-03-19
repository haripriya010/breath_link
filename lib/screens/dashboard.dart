import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../services/real_inhaler_service.dart';


class DashboardScreen extends StatelessWidget {
  const DashboardScreen({super.key});

  // -----------------------------
  // Reusable Information Card
  // -----------------------------
  Widget infoCard({
    required String title,
    required String value,
    required IconData icon,
    required Color color,
  }) {
    return Container(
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
      padding: const EdgeInsets.all(18),
      child: Row(
        children: [
          CircleAvatar(
            backgroundColor: color,
            radius: 26,
            child: Icon(icon, color: Colors.white, size: 28),
          ),
          const SizedBox(width: 16),
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                title,
                style: const TextStyle(
                  fontSize: 15,
                  fontWeight: FontWeight.w600,
                  color: Colors.grey,
                ),
              ),
              const SizedBox(height: 4),
              Text(
                value,
                style: const TextStyle(
                  fontSize: 22,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ],
          )
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final service = Provider.of<RealInhalerService>(context);

    return Scaffold(
      backgroundColor: const Color(0xFFF1F8F6),

      body: SingleChildScrollView(
        child: Column(
          children: [
            // ------------------------------------------------
            // TOP HEADER
            // ------------------------------------------------
            Container(
              width: double.infinity,
              padding: const EdgeInsets.only(
                top: 70,
                left: 20,
                right: 20,
                bottom: 30,
              ),
              decoration: const BoxDecoration(
                gradient: LinearGradient(
                  colors: [Color(0xFF2AB7CA), Color(0xFF3CD3AD)],
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                ),
                borderRadius: BorderRadius.only(
                  bottomLeft: Radius.circular(36),
                  bottomRight: Radius.circular(36),
                ),
              ),

              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    "BreathLink",
                    style: TextStyle(
                      color: Colors.white,
                      fontSize: 34,
                      fontWeight: FontWeight.bold,
                    ),
                  ),

                  const SizedBox(height: 10),

                  Row(
                    children: [
                      Icon(
                        Icons.circle,
                        size: 14,
                        color: service.connected
                            ? Colors.greenAccent
                            : Colors.redAccent,
                      ),
                      const SizedBox(width: 8),
                      Text(
                        service.connected
                            ? "Device Connected"
                            : "Device Disconnected",
                        style: const TextStyle(color: Colors.white, fontSize: 18),
                      ),
                      const Spacer(),

                      // CONNECT / DISCONNECT BUTTON
                      ElevatedButton(
                        onPressed: () async {
  if (service.connected) {
    await service.disconnect();
  } else {
    await service.connectToDevice();
  }
},
                        style: ElevatedButton.styleFrom(
                          backgroundColor: Colors.white,
                          foregroundColor: Colors.teal,
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(20),
                          ),
                        ),
                        child: Text(
                          service.connected ? "Disconnect" : "Connect",
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),

            const SizedBox(height: 30),

            // ------------------------------------------------
            // INFORMATION CARDS
            // ------------------------------------------------
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 20),
              child: Column(
                children: [
                  infoCard(
                    title: "Peak Flow (PIFR)",
                    value: "${service.pifr.toStringAsFixed(1)} L/min",
                    icon: Icons.air,
                    color: Colors.teal,
                  ),
                  const SizedBox(height: 16),

                  infoCard(
                    title: "Technique Score",
                    value: "${service.techniqueScore}/100",
                    icon: Icons.score,
                    color: Colors.orange,
                  ),
                  const SizedBox(height: 16),

                  infoCard(
                    title: "Air Quality (Demo)",
                    value: "AQI 42 • Good",
                    icon: Icons.cloud,
                    color: Colors.green,
                  ),
                ],
              ),
            ),

            const SizedBox(height: 40),

            // ------------------------------------------------
            // SIMULATE INHALATION BUTTON
            // ------------------------------------------------
            ElevatedButton(
  onPressed: () {
    service.saveSession();

    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text("Session saved!"),
      ),
    );
  },
  style: ElevatedButton.styleFrom(
    backgroundColor: Colors.teal,
    minimumSize: const Size(260, 55),
    shape: RoundedRectangleBorder(
      borderRadius: BorderRadius.circular(18),
    ),
  ),
  child: const Text(
    "Save Session",
    style: TextStyle(fontSize: 18, color: Colors.white),
  ),
),


            const SizedBox(height: 40),
          ],
        ),
      ),
    );
  }
}

