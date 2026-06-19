import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

class BloodPressureScreen extends StatefulWidget {
  const BloodPressureScreen({super.key});

  @override
  State<BloodPressureScreen> createState() => _BloodPressureScreenState();
}

class _BloodPressureScreenState extends State<BloodPressureScreen> {
  final _formKey = GlobalKey<FormState>();

  final TextEditingController systolicController = TextEditingController();
  final TextEditingController diastolicController = TextEditingController();

  bool isLoading = false;

  Future<void> saveBloodPressure() async {
    if (!_formKey.currentState!.validate()) return;

    setState(() {
      isLoading = true;
    });

    try {
      await FirebaseFirestore.instance.collection('blood_pressure').add({
        /// ✅ FIXED: proper numeric data
        'systolic': double.parse(systolicController.text.trim()),
        'diastolic': double.parse(diastolicController.text.trim()),

        /// ✅ IMPORTANT: for sorting + graphs
        'createdAt': Timestamp.now(),
      });

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Blood Pressure Saved Successfully'),
        ),
      );

      systolicController.clear();
      diastolicController.clear();
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Error: $e')),
      );
    }

    setState(() {
      isLoading = false;
    });
  }

  @override
  void dispose() {
    systolicController.dispose();
    diastolicController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text("Blood Pressure"),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Form(
          key: _formKey,
          child: Column(
            children: [
              const Card(
                child: Padding(
                  padding: EdgeInsets.all(12),
                  child: Column(
                    children: [
                      Text(
                        "Blood Pressure Tracker",
                        style: TextStyle(
                          fontSize: 18,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      SizedBox(height: 8),
                      Text(
                        "Normal range: 120/80 mmHg",
                        textAlign: TextAlign.center,
                      ),
                    ],
                  ),
                ),
              ),

              const SizedBox(height: 20),

              /// SYSTOLIC
              TextFormField(
                controller: systolicController,
                keyboardType: TextInputType.number,
                decoration: const InputDecoration(
                  labelText: "Systolic (Upper)",
                  border: OutlineInputBorder(),
                  hintText: "120",
                ),
                validator: (value) {
                  if (value == null || value.trim().isEmpty) {
                    return "Enter systolic value";
                  }
                  if (double.tryParse(value.trim()) == null) {
                    return "Enter valid number";
                  }
                  return null;
                },
              ),

              const SizedBox(height: 15),

              /// DIASTOLIC
              TextFormField(
                controller: diastolicController,
                keyboardType: TextInputType.number,
                decoration: const InputDecoration(
                  labelText: "Diastolic (Lower)",
                  border: OutlineInputBorder(),
                  hintText: "80",
                ),
                validator: (value) {
                  if (value == null || value.trim().isEmpty) {
                    return "Enter diastolic value";
                  }
                  if (double.tryParse(value.trim()) == null) {
                    return "Enter valid number";
                  }
                  return null;
                },
              ),

              const SizedBox(height: 25),

              /// SAVE BUTTON
              SizedBox(
                width: double.infinity,
                height: 55,
                child: ElevatedButton(
                  onPressed: isLoading ? null : saveBloodPressure,
                  child: isLoading
                      ? const CircularProgressIndicator()
                      : const Text("Save Record"),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
