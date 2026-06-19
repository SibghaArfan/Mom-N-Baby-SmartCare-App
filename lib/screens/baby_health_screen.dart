import 'package:flutter/material.dart';

import '../baby/baby_list_screen.dart';
import '../baby/vaccination_screen.dart';
import '../baby/milestone_screen.dart';
import '../baby/allergy_screen.dart';
import '../baby/baby_weight_screen.dart';
import '../baby/baby_medical_history_screen.dart';

class BabyHealthScreen extends StatelessWidget {
  const BabyHealthScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text("Baby Health Tracker"),
      ),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: ListView(
          children: [
            _buildCard(
              context,
              title: "Baby List",
              icon: Icons.child_care,
              screen: const BabyListScreen(),
            ),
            _buildCard(
              context,
              title: "Vaccination Records",
              icon: Icons.vaccines,
              screen: const VaccinationScreen(),
            ),
            _buildCard(
              context,
              title: "Milestone Tracker",
              icon: Icons.star,
              screen: const MilestoneScreen(),
            ),
            _buildCard(
              context,
              title: "Allergy Information",
              icon: Icons.warning_amber,
              screen: const AllergyScreen(),
            ),
            _buildCard(
              context,
              title: "Baby Weight",
              icon: Icons.monitor_weight,
              screen: const BabyWeightScreen(),
            ),
            _buildCard(
              context,
              title: "Medical History",
              icon: Icons.medical_information,
              screen: const BabyMedicalHistoryScreen(),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildCard(
    BuildContext context, {
    required String title,
    required IconData icon,
    required Widget screen,
  }) {
    return Card(
      margin: const EdgeInsets.only(bottom: 12),
      child: ListTile(
        leading: CircleAvatar(
          backgroundColor: Colors.pink.shade100,
          child: Icon(
            icon,
            color: Colors.pink,
          ),
        ),
        title: Text(
          title,
          style: const TextStyle(
            fontWeight: FontWeight.bold,
          ),
        ),
        trailing: const Icon(Icons.arrow_forward_ios),
        onTap: () {
          Navigator.push(
            context,
            MaterialPageRoute(
              builder: (_) => screen,
            ),
          );
        },
      ),
    );
  }
}
