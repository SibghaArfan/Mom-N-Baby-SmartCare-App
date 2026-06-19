import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:intl/intl.dart';

class BabyListScreen extends StatefulWidget {
  const BabyListScreen({super.key});

  @override
  State<BabyListScreen> createState() => _BabyListScreenState();
}

class _BabyListScreenState extends State<BabyListScreen> {
  final _formKey = GlobalKey<FormState>();

  final nameController = TextEditingController();
  final genderController = TextEditingController();
  final bloodGroupController = TextEditingController();

  DateTime selectedDOB = DateTime.now();

  bool isLoading = false;

  /// 📅 PICK DOB
  Future<void> pickDOB() async {
    DateTime? picked = await showDatePicker(
      context: context,
      initialDate: selectedDOB,
      firstDate: DateTime(1990),
      lastDate: DateTime(2100),
    );

    if (picked != null) {
      setState(() {
        selectedDOB = picked;
      });
    }
  }

  /// 💾 ADD BABY
  Future<void> addBaby() async {
    if (!_formKey.currentState!.validate()) return;

    setState(() => isLoading = true);

    try {
      await FirebaseFirestore.instance.collection('babies').add({
        'name': nameController.text.trim(),
        'gender': genderController.text.trim(),
        'bloodGroup': bloodGroupController.text.trim(),

        /// ✅ IMPORTANT FOR TIMELINE / GRAPH
        'dob': Timestamp.fromDate(selectedDOB),

        /// ✅ IMPORTANT FOR SORTING
        'createdAt': Timestamp.now(),
      });

      nameController.clear();
      genderController.clear();
      bloodGroupController.clear();
      selectedDOB = DateTime.now();

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("Baby Added Successfully")),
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
    nameController.dispose();
    genderController.dispose();
    bloodGroupController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text("Baby List"),
      ),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: Form(
          key: _formKey,
          child: Column(
            children: [
              /// NAME
              TextFormField(
                controller: nameController,
                decoration: const InputDecoration(
                  labelText: "Baby Name",
                  border: OutlineInputBorder(),
                ),
                validator: (value) {
                  if (value == null || value.trim().isEmpty) {
                    return "Enter baby name";
                  }
                  return null;
                },
              ),

              const SizedBox(height: 10),

              /// GENDER
              TextFormField(
                controller: genderController,
                decoration: const InputDecoration(
                  labelText: "Gender",
                  border: OutlineInputBorder(),
                ),
              ),

              const SizedBox(height: 10),

              /// BLOOD GROUP
              TextFormField(
                controller: bloodGroupController,
                decoration: const InputDecoration(
                  labelText: "Blood Group",
                  border: OutlineInputBorder(),
                ),
              ),

              const SizedBox(height: 10),

              /// DOB PICKER
              ListTile(
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12),
                  side: const BorderSide(),
                ),
                leading: const Icon(Icons.cake),
                title: const Text("Date of Birth"),
                subtitle: Text(
                  DateFormat('dd MMM yyyy').format(selectedDOB),
                ),
                trailing: IconButton(
                  icon: const Icon(Icons.edit),
                  onPressed: pickDOB,
                ),
              ),

              const SizedBox(height: 15),

              /// SAVE BUTTON
              SizedBox(
                width: double.infinity,
                height: 50,
                child: ElevatedButton(
                  onPressed: isLoading ? null : addBaby,
                  child: isLoading
                      ? const CircularProgressIndicator(color: Colors.white)
                      : const Text("Add Baby"),
                ),
              ),

              const SizedBox(height: 20),

              const Text(
                "Saved Babies",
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
                      .collection('babies')
                      .orderBy('createdAt', descending: true)
                      .snapshots(),
                  builder: (context, snapshot) {
                    if (!snapshot.hasData) {
                      return const Center(child: CircularProgressIndicator());
                    }

                    final docs = snapshot.data!.docs;

                    if (docs.isEmpty) {
                      return const Center(child: Text("No babies found"));
                    }

                    return ListView.builder(
                      itemCount: docs.length,
                      itemBuilder: (context, index) {
                        final data = docs[index];

                        final dob = data['dob'] != null
                            ? (data['dob'] as Timestamp).toDate()
                            : DateTime.now();

                        return Card(
                          child: ListTile(
                            leading: const Icon(
                              Icons.child_care,
                              color: Colors.pink,
                            ),
                            title: Text(data['name']),
                            subtitle: Text(
                              "${data['gender']} | DOB: ${DateFormat('dd MMM yyyy').format(dob)}",
                            ),
                            trailing: IconButton(
                              icon: const Icon(Icons.delete, color: Colors.red),
                              onPressed: () {
                                FirebaseFirestore.instance
                                    .collection('babies')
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
