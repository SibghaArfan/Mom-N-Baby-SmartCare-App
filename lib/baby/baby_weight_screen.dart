import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:intl/intl.dart';

class BabyWeightScreen extends StatefulWidget {
  const BabyWeightScreen({super.key});

  @override
  State<BabyWeightScreen> createState() => _BabyWeightScreenState();
}

class _BabyWeightScreenState extends State<BabyWeightScreen> {
  final _formKey = GlobalKey<FormState>();

  final weightController = TextEditingController();

  DateTime selectedDate = DateTime.now();

  bool isLoading = false;

  /// 📅 PICK DATE
  Future<void> pickDate() async {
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

  /// 💾 SAVE WEIGHT
  Future<void> saveWeight() async {
    if (!_formKey.currentState!.validate()) return;

    setState(() => isLoading = true);

    try {
      await FirebaseFirestore.instance.collection('baby_weight').add({
        /// ✅ SAFE NUMBER
        'weight': double.parse(weightController.text.trim()),

        /// ✅ FOR GRAPH + SORTING
        'createdAt': Timestamp.now(),

        /// (optional display date)
        'date': Timestamp.fromDate(selectedDate),
      });

      weightController.clear();
      selectedDate = DateTime.now();

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("Baby Weight Saved")),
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
    weightController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text("Baby Weight Tracker"),
      ),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: Form(
          key: _formKey,
          child: Column(
            children: [
              /// INPUT CARD
              Card(
                child: Padding(
                  padding: const EdgeInsets.all(12),
                  child: Column(
                    children: [
                      const Text(
                        "Track Baby Weight",
                        style: TextStyle(
                          fontSize: 18,
                          fontWeight: FontWeight.bold,
                        ),
                      ),

                      const SizedBox(height: 10),

                      /// WEIGHT INPUT
                      TextFormField(
                        controller: weightController,
                        keyboardType: const TextInputType.numberWithOptions(
                            decimal: true),
                        decoration: const InputDecoration(
                          labelText: "Weight (kg)",
                          hintText: "e.g. 4.5",
                          border: OutlineInputBorder(),
                        ),
                        validator: (value) {
                          if (value == null || value.trim().isEmpty) {
                            return "Enter weight";
                          }
                          if (double.tryParse(value.trim()) == null) {
                            return "Enter valid number";
                          }
                          return null;
                        },
                      ),

                      const SizedBox(height: 10),

                      /// DATE PICKER
                      ListTile(
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(12),
                          side: const BorderSide(),
                        ),
                        leading: const Icon(Icons.calendar_month),
                        title: const Text("Select Date"),
                        subtitle: Text(
                          DateFormat('dd MMM yyyy').format(selectedDate),
                        ),
                        trailing: IconButton(
                          icon: const Icon(Icons.edit),
                          onPressed: pickDate,
                        ),
                      ),

                      const SizedBox(height: 10),

                      /// SAVE BUTTON
                      SizedBox(
                        width: double.infinity,
                        height: 50,
                        child: ElevatedButton(
                          onPressed: isLoading ? null : saveWeight,
                          child: isLoading
                              ? const CircularProgressIndicator(
                                  color: Colors.white)
                              : const Text("Save Weight"),
                        ),
                      ),
                    ],
                  ),
                ),
              ),

              const SizedBox(height: 20),

              const Text(
                "Weight History",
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
                      .collection('baby_weight')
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

                        final date = data['date'] != null
                            ? (data['date'] as Timestamp).toDate()
                            : DateTime.now();

                        return Card(
                          child: ListTile(
                            leading: const Icon(
                              Icons.monitor_weight,
                              color: Colors.pink,
                            ),
                            title: Text("${data['weight']} kg"),
                            subtitle: Text(
                              DateFormat('dd MMM yyyy').format(date),
                            ),
                            trailing: IconButton(
                              icon: const Icon(Icons.delete, color: Colors.red),
                              onPressed: () {
                                FirebaseFirestore.instance
                                    .collection('baby_weight')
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
