import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:intl/intl.dart';

class MedicalHistoryScreen extends StatefulWidget {
  const MedicalHistoryScreen({super.key});

  @override
  State<MedicalHistoryScreen> createState() => _MedicalHistoryScreenState();
}

class _MedicalHistoryScreenState extends State<MedicalHistoryScreen> {
  final _formKey = GlobalKey<FormState>();

  final diseaseController = TextEditingController();
  final medicineController = TextEditingController();
  final notesController = TextEditingController();

  DateTime selectedDate = DateTime.now();

  bool isLoading = false;

  Future<void> selectDate() async {
    DateTime? picked = await showDatePicker(
      context: context,
      initialDate: selectedDate,
      firstDate: DateTime(2020),
      lastDate: DateTime(2100),
    );

    if (picked != null) {
      setState(() {
        selectedDate = picked;
      });
    }
  }

  Future<void> saveMedicalHistory() async {
    if (!_formKey.currentState!.validate()) return;

    setState(() {
      isLoading = true;
    });

    try {
      await FirebaseFirestore.instance.collection('medical_history').add({
        'diseaseName': diseaseController.text.trim(),
        'medicines': medicineController.text.trim(),
        'doctorNotes': notesController.text.trim(),
        'visitDate': Timestamp.fromDate(selectedDate),

        /// ✅ IMPORTANT FIX
        'createdAt': Timestamp.now(),
      });

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text("Medical History Saved"),
        ),
      );

      diseaseController.clear();
      medicineController.clear();
      notesController.clear();

      setState(() {
        selectedDate = DateTime.now();
      });
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text("Error: $e"),
        ),
      );
    }

    setState(() {
      isLoading = false;
    });
  }

  @override
  void dispose() {
    diseaseController.dispose();
    medicineController.dispose();
    notesController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text("Medical History"),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Form(
          key: _formKey,
          child: Column(
            children: [
              Card(
                child: Padding(
                  padding: const EdgeInsets.all(12),
                  child: Column(
                    children: const [
                      Text(
                        "Medical Record",
                        style: TextStyle(
                          fontSize: 18,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      SizedBox(height: 8),
                      Text(
                        "Store disease history, medicines and doctor's notes.",
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 20),
              TextFormField(
                controller: diseaseController,
                decoration: const InputDecoration(
                  labelText: "Disease Name",
                  border: OutlineInputBorder(),
                ),
                validator: (value) {
                  if (value == null || value.isEmpty) {
                    return "Enter disease name";
                  }
                  return null;
                },
              ),
              const SizedBox(height: 15),
              TextFormField(
                controller: medicineController,
                decoration: const InputDecoration(
                  labelText: "Medicines",
                  border: OutlineInputBorder(),
                ),
              ),
              const SizedBox(height: 15),
              TextFormField(
                controller: notesController,
                maxLines: 4,
                decoration: const InputDecoration(
                  labelText: "Doctor Notes",
                  border: OutlineInputBorder(),
                ),
              ),
              const SizedBox(height: 20),
              ListTile(
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12),
                  side: const BorderSide(),
                ),
                leading: const Icon(Icons.calendar_month),
                title: const Text("Visit Date"),
                subtitle: Text(
                  DateFormat("dd MMM yyyy").format(selectedDate),
                ),
                trailing: IconButton(
                  icon: const Icon(Icons.edit),
                  onPressed: selectDate,
                ),
              ),
              const SizedBox(height: 25),
              SizedBox(
                width: double.infinity,
                height: 55,
                child: ElevatedButton(
                  onPressed: isLoading ? null : saveMedicalHistory,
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
