import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

class MilestoneScreen extends StatefulWidget {
  const MilestoneScreen({super.key});

  @override
  State<MilestoneScreen> createState() => _MilestoneScreenState();
}

class _MilestoneScreenState extends State<MilestoneScreen> {
  final _formKey = GlobalKey<FormState>();

  final milestoneController = TextEditingController();
  DateTime selectedDate = DateTime.now();

  bool isLoading = false;

  /// 📅 DATE PICKER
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

  /// 💾 SAVE MILESTONE
  Future<void> addMilestone() async {
    if (!_formKey.currentState!.validate()) return;

    setState(() => isLoading = true);

    try {
      await FirebaseFirestore.instance.collection('milestones').add({
        'title': milestoneController.text.trim(),

        /// ✅ IMPORTANT: proper date format for sorting & graphs
        'milestoneDate': Timestamp.fromDate(selectedDate),

        /// ✅ IMPORTANT for timeline
        'createdAt': Timestamp.now(),
      });

      milestoneController.clear();
      selectedDate = DateTime.now();

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("Milestone Saved")),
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
    milestoneController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text("Milestone Tracker"),
      ),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: Form(
          key: _formKey,
          child: Column(
            children: [
              /// INPUT BOX
              TextFormField(
                controller: milestoneController,
                decoration: const InputDecoration(
                  labelText: "Milestone (e.g. First Smile)",
                  border: OutlineInputBorder(),
                ),
                validator: (value) {
                  if (value == null || value.trim().isEmpty) {
                    return "Enter milestone";
                  }
                  return null;
                },
              ),

              const SizedBox(height: 10),

              /// DATE PICKER UI
              ListTile(
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12),
                  side: const BorderSide(),
                ),
                leading: const Icon(Icons.calendar_month),
                title: const Text("Select Date"),
                subtitle: Text(
                  "${selectedDate.day}/${selectedDate.month}/${selectedDate.year}",
                ),
                trailing: IconButton(
                  icon: const Icon(Icons.edit),
                  onPressed: pickDate,
                ),
              ),

              const SizedBox(height: 15),

              /// SAVE BUTTON
              SizedBox(
                width: double.infinity,
                height: 50,
                child: ElevatedButton(
                  onPressed: isLoading ? null : addMilestone,
                  child: isLoading
                      ? const CircularProgressIndicator(color: Colors.white)
                      : const Text("Save Milestone"),
                ),
              ),

              const SizedBox(height: 20),

              const Text(
                "Milestone Records",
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
                      .collection('milestones')
                      .orderBy('createdAt', descending: true)
                      .snapshots(),
                  builder: (context, snapshot) {
                    if (!snapshot.hasData) {
                      return const Center(
                        child: CircularProgressIndicator(),
                      );
                    }

                    final docs = snapshot.data!.docs;

                    if (docs.isEmpty) {
                      return const Center(
                        child: Text("No milestones found"),
                      );
                    }

                    return ListView.builder(
                      itemCount: docs.length,
                      itemBuilder: (context, index) {
                        final data = docs[index];

                        return Card(
                          child: ListTile(
                            leading: const Icon(
                              Icons.star,
                              color: Colors.pink,
                            ),
                            title: Text(data['title']),
                            subtitle: Text(
                              data['milestoneDate'] != null
                                  ? "Date: ${data['milestoneDate'].toDate().toString().split(' ')[0]}"
                                  : "",
                            ),
                            trailing: IconButton(
                              icon: const Icon(Icons.delete, color: Colors.red),
                              onPressed: () {
                                FirebaseFirestore.instance
                                    .collection('milestones')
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
