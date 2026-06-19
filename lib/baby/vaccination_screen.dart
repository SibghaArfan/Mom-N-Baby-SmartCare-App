import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:intl/intl.dart';

class VaccinationScreen extends StatefulWidget {
  const VaccinationScreen({super.key});

  @override
  State<VaccinationScreen> createState() => _VaccinationScreenState();
}

class _VaccinationScreenState extends State<VaccinationScreen> {
  final _formKey = GlobalKey<FormState>();

  final vaccineController = TextEditingController();

  DateTime selectedDate = DateTime.now();

  String status = "Pending";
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

  /// 💾 SAVE VACCINE
  Future<void> addVaccine() async {
    if (!_formKey.currentState!.validate()) return;

    setState(() => isLoading = true);

    try {
      await FirebaseFirestore.instance.collection('vaccinations').add({
        'vaccineName': vaccineController.text.trim(),

        /// ✅ GRAPH + SORT READY
        'vaccinationDate': Timestamp.fromDate(selectedDate),

        'status': status,

        /// ✅ IMPORTANT FOR TIMELINE
        'createdAt': Timestamp.now(),
      });

      vaccineController.clear();
      selectedDate = DateTime.now();

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("Vaccination Saved")),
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
    vaccineController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text("Vaccination Record"),
      ),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: Form(
          key: _formKey,
          child: Column(
            children: [
              /// VACCINE NAME
              TextFormField(
                controller: vaccineController,
                decoration: const InputDecoration(
                  labelText: "Vaccine Name",
                  border: OutlineInputBorder(),
                ),
                validator: (value) {
                  if (value == null || value.trim().isEmpty) {
                    return "Enter vaccine name";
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
                title: const Text("Vaccination Date"),
                subtitle: Text(
                  DateFormat('dd MMM yyyy').format(selectedDate),
                ),
                trailing: IconButton(
                  icon: const Icon(Icons.edit),
                  onPressed: pickDate,
                ),
              ),

              const SizedBox(height: 10),

              /// STATUS DROPDOWN
              DropdownButtonFormField<String>(
                value: status,
                items: const [
                  DropdownMenuItem(
                    value: "Pending",
                    child: Text("Pending"),
                  ),
                  DropdownMenuItem(
                    value: "Completed",
                    child: Text("Completed"),
                  ),
                ],
                onChanged: (value) {
                  setState(() {
                    status = value!;
                  });
                },
                decoration: const InputDecoration(
                  border: OutlineInputBorder(),
                ),
              ),

              const SizedBox(height: 15),

              /// SAVE BUTTON
              SizedBox(
                width: double.infinity,
                height: 50,
                child: ElevatedButton(
                  onPressed: isLoading ? null : addVaccine,
                  child: isLoading
                      ? const CircularProgressIndicator(color: Colors.white)
                      : const Text("Save Vaccination"),
                ),
              ),

              const SizedBox(height: 20),

              const Text(
                "Vaccination Records",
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
                      .collection('vaccinations')
                      .orderBy('createdAt', descending: true)
                      .snapshots(),
                  builder: (context, snapshot) {
                    if (!snapshot.hasData) {
                      return const Center(child: CircularProgressIndicator());
                    }

                    final docs = snapshot.data!.docs;

                    if (docs.isEmpty) {
                      return const Center(
                          child: Text("No vaccination records"));
                    }

                    return ListView.builder(
                      itemCount: docs.length,
                      itemBuilder: (context, index) {
                        final data = docs[index];

                        final vDate = data['vaccinationDate'] != null
                            ? (data['vaccinationDate'] as Timestamp).toDate()
                            : DateTime.now();

                        return Card(
                          child: ListTile(
                            leading: const Icon(
                              Icons.vaccines,
                              color: Colors.pink,
                            ),
                            title: Text(data['vaccineName']),
                            subtitle: Text(
                              "Date: ${DateFormat('dd MMM yyyy').format(vDate)}\nStatus: ${data['status']}",
                            ),
                            isThreeLine: true,
                            trailing: IconButton(
                              icon: const Icon(Icons.delete, color: Colors.red),
                              onPressed: () {
                                FirebaseFirestore.instance
                                    .collection('vaccinations')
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
