import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

class BabyMedicalHistoryScreen extends StatefulWidget {
  const BabyMedicalHistoryScreen({super.key});

  @override
  State<BabyMedicalHistoryScreen> createState() =>
      _BabyMedicalHistoryScreenState();
}

class _BabyMedicalHistoryScreenState extends State<BabyMedicalHistoryScreen> {
  final _formKey = GlobalKey<FormState>();

  final diseaseController = TextEditingController();
  final treatmentController = TextEditingController();
  final notesController = TextEditingController();

  bool isLoading = false;

  /// 💾 SAVE RECORD
  Future<void> saveRecord() async {
    if (!_formKey.currentState!.validate()) return;

    setState(() => isLoading = true);

    try {
      await FirebaseFirestore.instance.collection('baby_medical_history').add({
        'disease': diseaseController.text.trim(),
        'treatment': treatmentController.text.trim(),
        'notes': notesController.text.trim(),

        /// ✅ IMPORTANT FOR SORTING + GRAPH + TIMELINE
        'createdAt': Timestamp.now(),
      });

      diseaseController.clear();
      treatmentController.clear();
      notesController.clear();

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("Record Saved")),
      );
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text("Error: $e")),
      );
    }

    setState(() => isLoading = false);
  }

  @override
  void dispose() {
    diseaseController.dispose();
    treatmentController.dispose();
    notesController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text("Baby Medical History"),
      ),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: Form(
          key: _formKey,
          child: Column(
            children: [
              /// INPUT SECTION
              TextFormField(
                controller: diseaseController,
                decoration: const InputDecoration(
                  labelText: "Disease Name",
                  border: OutlineInputBorder(),
                ),
                validator: (value) {
                  if (value == null || value.trim().isEmpty) {
                    return "Enter disease name";
                  }
                  return null;
                },
              ),

              const SizedBox(height: 10),

              TextFormField(
                controller: treatmentController,
                decoration: const InputDecoration(
                  labelText: "Treatment / Medicine",
                  border: OutlineInputBorder(),
                ),
              ),

              const SizedBox(height: 10),

              TextFormField(
                controller: notesController,
                maxLines: 3,
                decoration: const InputDecoration(
                  labelText: "Doctor Notes",
                  border: OutlineInputBorder(),
                ),
              ),

              const SizedBox(height: 15),

              /// SAVE BUTTON
              SizedBox(
                width: double.infinity,
                height: 50,
                child: ElevatedButton(
                  onPressed: isLoading ? null : saveRecord,
                  child: isLoading
                      ? const CircularProgressIndicator(color: Colors.white)
                      : const Text("Save Record"),
                ),
              ),

              const SizedBox(height: 20),

              const Text(
                "Medical History Records",
                style: TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                ),
              ),

              const SizedBox(height: 10),

              /// LIST
              Expanded(
                child: StreamBuilder(
                  stream: FirebaseFirestore.instance
                      .collection('baby_medical_history')
                      .orderBy('createdAt', descending: true)
                      .snapshots(),
                  builder: (context, snapshot) {
                    if (!snapshot.hasData) {
                      return const Center(child: CircularProgressIndicator());
                    }

                    final docs = snapshot.data!.docs;

                    if (docs.isEmpty) {
                      return const Center(child: Text("No records found"));
                    }

                    return ListView.builder(
                      itemCount: docs.length,
                      itemBuilder: (context, index) {
                        final data = docs[index];

                        return Card(
                          child: ListTile(
                            leading: const Icon(
                              Icons.healing,
                              color: Colors.pink,
                            ),
                            title: Text(data['disease']),
                            subtitle: Text(
                              "Treatment: ${data['treatment']}\nNotes: ${data['notes']}",
                            ),
                            isThreeLine: true,
                            trailing: IconButton(
                              icon: const Icon(Icons.delete, color: Colors.red),
                              onPressed: () {
                                FirebaseFirestore.instance
                                    .collection('baby_medical_history')
                                    .doc(data.id)
                                    .delete();
                              },
                            ),
                          ),
                        );
                      },
                    );
                  },
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
