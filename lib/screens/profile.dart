import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../services/real_inhaler_service.dart';

class ProfileScreen extends StatelessWidget {
  const ProfileScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final service = Provider.of<RealInhalerService>(context);

    return Scaffold(
      appBar: AppBar(
        title: const Text("Profile"),
        centerTitle: true,
      ),
      body: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [

            const Text(
              "Device Status",
              style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
            ),

            const SizedBox(height: 20),

            Row(
              children: [
                Icon(
                  Icons.circle,
                  size: 14,
                  color: service.connected ? Colors.green : Colors.red,
                ),
                const SizedBox(width: 10),
                Text(
                  service.connected ? "Connected" : "Disconnected",
                  style: const TextStyle(fontSize: 18),
                ),
              ],
            ),

            const SizedBox(height: 30),

            ElevatedButton(
              onPressed: () async {
                if (service.connected) {
                  await service.disconnect();
                } else {
                  await service.connectToDevice();
                }
              },
              child: Text(service.connected ? "Disconnect Device" : "Connect Device"),
            ),

            const SizedBox(height: 30),

            const Text(
              "Technique Score",
              style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
            ),

            const SizedBox(height: 10),

            Text(
              "${service.techniqueScore}/100",
              style: const TextStyle(fontSize: 18),
            ),

            const SizedBox(height: 10),

            Text(
              "Feedback: ${service.feedback}",
              style: const TextStyle(fontSize: 18),
            ),
          ],
        ),
      ),
    );
  }
}