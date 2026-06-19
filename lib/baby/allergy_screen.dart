import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

class AllergyScreen extends StatefulWidget {
  const AllergyScreen({super.key});

  @override
  State<AllergyScreen> createState() => _AllergyScreenState();
}

class _AllergyScreenState extends State<AllergyScreen> {
  final _formKey = GlobalKey<FormState>();

  final allergyController = TextEditingController();
  final reactionController = TextEditingController();
  final adviceController = TextEditingController();

  bool isLoading = false;

  /// 💾 ADD ALLERGY
  Future<void> addAllergy() async {
    if (!_formKey.currentState!.validate()) return;

    setState(() => isLoading = true);

    try {
      await FirebaseFirestore.instance.collection('allergies').add({
        'allergyName': allergyController.text.trim(),
        'reaction': reactionController.text.trim(),
        'advice': adviceController.text.trim(),

        /// ✅ IMPORTANT FOR SORTING + RECORDS SCREEN
        'createdAt': Timestamp.now(),
      });

      allergyController.clear();
      reactionController.clear();
      adviceController.clear();

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("Allergy Saved")),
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
    allergyController.dispose();
    reactionController.dispose();
    adviceController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text("Allergy Information"),
      ),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: Form(
          key: _formKey,
          child: Column(
            children: [
              /// ALLERGY NAME
              TextFormField(
                controller: allergyController,
                decoration: const InputDecoration(
                  labelText: "Allergy Name",
                  border: OutlineInputBorder(),
                ),
                validator: (value) {
                  if (value == null || value.trim().isEmpty) {
                    return "Enter allergy name";
                  }
                  return null;
                },
              ),

              const SizedBox(height: 10),

              /// REACTION
              TextFormField(
                controller: reactionController,
                decoration: const InputDecoration(
                  labelText: "Reaction",
                  border: OutlineInputBorder(),
                ),
              ),

              const SizedBox(height: 10),

              /// ADVICE
              TextFormField(
                controller: adviceController,
                decoration: const InputDecoration(
                  labelText: "Doctor Advice",
                  border: OutlineInputBorder(),
                ),
              ),

              const SizedBox(height: 15),

              /// SAVE BUTTON
              SizedBox(
                width: double.infinity,
                height: 50,
                child: ElevatedButton(
                  onPressed: isLoading ? null : addAllergy,
                  child: isLoading
                      ? const CircularProgressIndicator(color: Colors.white)
                      : const Text("Save Allergy"),
                ),
              ),

              const SizedBox(height: 20),

              const Text(
                "Allergy Records",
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
                      .collection('allergies')
                      .orderBy('createdAt', descending: true)
                      .snapshots(),
                  builder: (context, snapshot) {
                    if (!snapshot.hasData) {
                      return const Center(child: CircularProgressIndicator());
                    }

                    final docs = snapshot.data!.docs;

                    if (docs.isEmpty) {
                      return const Center(child: Text("No allergy records"));
                    }

                    return ListView.builder(
                      itemCount: docs.length,
                      itemBuilder: (context, index) {
                        final data = docs[index];

                        return Card(
                          child: ListTile(
                            leading: const Icon(
                              Icons.warning,
                              color: Colors.pink,
                            ),
                            title: Text(data['allergyName']),
                            subtitle: Text(
                              "Reaction: ${data['reaction']}\nAdvice: ${data['advice']}",
                            ),
                            isThreeLine: true,
                            trailing: IconButton(
                              icon: const Icon(Icons.delete, color: Colors.red),
                              onPressed: () {
                                FirebaseFirestore.instance
                                    .collection('allergies')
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
