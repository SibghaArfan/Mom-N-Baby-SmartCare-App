import 'package:flutter/material.dart';
import '../mother/glucose_screen.dart';
import '../mother/weight_screen.dart';
import '../mother/medical_history_screen.dart';
import '../mother/blood_pressure_screen.dart';

class MotherHealthScreen extends StatelessWidget {
  const MotherHealthScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text("Mother Health Tracker"),
      ),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          children: [
            // ✅ BLOOD PRESSURE (FIXED - ON TAP ADDED)
            _healthCard(
              title: "Blood Pressure",
              icon: Icons.monitor_heart,
              onTap: () {
                Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (_) => const BloodPressureScreen(),
                  ),
                );
              },
            ),

            const SizedBox(height: 15),

            // GLUCOSE
            _healthCard(
              title: "Glucose Level",
              icon: Icons.bloodtype,
              onTap: () {
                Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (_) => const GlucoseScreen(),
                  ),
                );
              },
            ),

            const SizedBox(height: 15),

            // WEIGHT
            _healthCard(
              title: "Weight",
              icon: Icons.scale,
              onTap: () {
                Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (_) => const WeightScreen(),
                  ),
                );
              },
            ),

            const SizedBox(height: 15),

            // MEDICAL HISTORY
            _healthCard(
              title: "Medical History",
              icon: Icons.medical_information,
              onTap: () {
                Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (_) => const MedicalHistoryScreen(),
                  ),
                );
              },
            ),
          ],
        ),
      ),
    );
  }

  Widget _healthCard({
    required String title,
    required IconData icon,
    VoidCallback? onTap,
  }) {
    return Card(
      child: ListTile(
        onTap: onTap,
        leading: Icon(
          icon,
          size: 30,
          color: Colors.pink,
        ),
        title: Text(
          title,
          style: const TextStyle(fontWeight: FontWeight.bold),
        ),
        trailing: const Icon(Icons.arrow_forward_ios),
      ),
    );
  }
}
